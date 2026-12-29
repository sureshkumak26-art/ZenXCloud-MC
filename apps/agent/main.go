package main

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"log"
	"net/http"
	"os"
	"runtime"
	"strconv"
	"strings"
	"time"

	"syscall"
)

type metrics struct {
	CPUThreads int    `json:"cpuThreads"`
	MemoryBytes string `json:"memoryBytes"`
	DiskBytes string `json:"diskBytes"`
}
type enrollResponse struct {
	AgentToken string `json:"agentToken"`
}
type enrollPayload struct {
	Token string `json:"token"`
	FQDN string `json:"fqdn"`
	PublicAddress string `json:"publicAddress"`
	AgentPort int `json:"agentPort"`
	CPUThreads int `json:"cpuThreads"`
	MemoryBytes string `json:"memoryBytes"`
}

func env(key string) string { return strings.TrimSpace(os.Getenv(key)) }
func readMemory() string {
	data, err := os.ReadFile("/proc/meminfo"); if err != nil { return "0" }
	for _, line := range strings.Split(string(data), "\n") {
		if strings.HasPrefix(line, "MemTotal:") {
			fields := strings.Fields(line); if len(fields) >= 2 { kb, _ := strconv.ParseUint(fields[1], 10, 64); return strconv.FormatUint(kb*1024, 10) }
		}
	}
	return "0"
}
func readDisk() string {
	var stat syscall.Statfs_t
	if err := syscall.Statfs("/", &stat); err != nil { return "0" }
	return strconv.FormatUint(stat.Blocks*uint64(stat.Bsize), 10)
}
func currentMetrics() metrics { return metrics{CPUThreads: runtime.NumCPU(), MemoryBytes: readMemory(), DiskBytes: readDisk()} }
func removeEnrollmentToken() {
	const path = "/etc/zenxcloud/agent.env"
	data, err := os.ReadFile(path)
	if err != nil { return }
	lines := strings.Split(string(data), "\n")
	kept := make([]string, 0, len(lines))
	for _, line := range lines {
		if !strings.HasPrefix(line, "NODE_ENROLLMENT_TOKEN=") { kept = append(kept, line) }
	}
	tmp := path + ".tmp"
	if err := os.WriteFile(tmp, []byte(strings.Join(kept, "\n")), 0600); err != nil { log.Printf("could not clear consumed enrollment token: %v", err); return }
	if err := os.Rename(tmp, path); err != nil { log.Printf("could not replace agent environment file: %v", err) }
}

func postJSON(client *http.Client, url, token string, body any, out any) error {
	raw, err := json.Marshal(body); if err != nil { return err }
	req, err := http.NewRequest(http.MethodPost, url, bytes.NewReader(raw)); if err != nil { return err }
	req.Header.Set("Content-Type", "application/json")
	if token != "" { req.Header.Set("Authorization", "Bearer "+token) }
	resp, err := client.Do(req); if err != nil { return err }; defer resp.Body.Close()
	if resp.StatusCode < 200 || resp.StatusCode >= 300 { return fmt.Errorf("panel returned HTTP %d", resp.StatusCode) }
	if out != nil { return json.NewDecoder(resp.Body).Decode(out) }
	return nil
}

func main() {
	panel := strings.TrimRight(env("PANEL_URL"), "/")
	if panel == "" || !strings.HasPrefix(panel, "https://") { log.Fatal("PANEL_URL must be an HTTPS URL") }
	client := &http.Client{Timeout: 10 * time.Second}
	tokenPath := "/etc/zenxcloud/agent-token"
	tokenBytes, _ := os.ReadFile(tokenPath)
	agentToken := strings.TrimSpace(string(tokenBytes))
	if agentToken == "" {
		enrollment := env("NODE_ENROLLMENT_TOKEN")
		if enrollment == "" { log.Fatal("No saved agent token or NODE_ENROLLMENT_TOKEN configured") }
		fqdn := env("NODE_FQDN"); if fqdn == "" { fqdn, _ = os.Hostname() }
		address := env("NODE_PUBLIC_ADDRESS")
		if address == "" { log.Fatal("NODE_PUBLIC_ADDRESS is required for first enrollment") }
		m := currentMetrics()
		payload := enrollPayload{Token: enrollment, FQDN: fqdn, PublicAddress: address, AgentPort: 8443, CPUThreads: m.CPUThreads, MemoryBytes: m.MemoryBytes}
		var result enrollResponse
		if err := postJSON(client, panel+"/api/nodes/enroll", "", payload, &result); err != nil { log.Fatalf("enrollment failed: %v", err) }
		if result.AgentToken == "" { log.Fatal("panel response did not contain agentToken") }
		if err := os.MkdirAll("/etc/zenxcloud", 0700); err != nil { log.Fatal(err) }
		if err := os.WriteFile(tokenPath, []byte(result.AgentToken+"\n"), 0600); err != nil { log.Fatal(err) }
		agentToken = result.AgentToken
		removeEnrollmentToken()
		log.Println("Node enrolled successfully; one-time enrollment token consumed.")
	}
	if agentToken == "" { log.Fatal(errors.New("empty agent token")) }
	ticker := time.NewTicker(30 * time.Second); defer ticker.Stop()
	send := func() {
		if err := postJSON(client, panel+"/api/nodes/heartbeat", agentToken, currentMetrics(), nil); err != nil { log.Printf("heartbeat failed: %v", err) } else { log.Println("heartbeat accepted") }
	}
	send()
	for range ticker.C { send() }
}
