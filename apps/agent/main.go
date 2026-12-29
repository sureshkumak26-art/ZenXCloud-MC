package main

import (
	"encoding/json"
	"log"
	"net/http"
	"os"
	"time"
)

type health struct {
	Service string `json:"service"`
	Status string `json:"status"`
	Time string `json:"time"`
}

func main() {
	addr := os.Getenv("AGENT_LISTEN_ADDR")
	if addr == "" { addr = "127.0.0.1:8443" }
	mux := http.NewServeMux()
	mux.HandleFunc("GET /health", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		_ = json.NewEncoder(w).Encode(health{Service:"zenxcloud-node-agent", Status:"ok", Time:time.Now().UTC().Format(time.RFC3339)})
	})
	// No Docker socket, shell execution, or public control endpoint is exposed in this bootstrap.
	server := &http.Server{Addr:addr, Handler:mux, ReadHeaderTimeout:5*time.Second}
	log.Printf("ZenXCloud node agent health listener on %s", addr)
	log.Fatal(server.ListenAndServe())
}