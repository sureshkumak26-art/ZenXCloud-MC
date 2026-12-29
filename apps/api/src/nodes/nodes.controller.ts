import { Body, Controller, Get, Headers, HttpCode, Post, UnauthorizedException } from "@nestjs/common";
import { timingSafeEqual } from "node:crypto";
import { NodesService } from "./nodes.service";

function adminAuthorized(value?: string) {
  const expected = process.env.ADMIN_API_KEY;
  if (!expected || !value) return false;
  const a = Buffer.from(value); const b = Buffer.from(expected);
  return a.length === b.length && timingSafeEqual(a, b);
}

@Controller("nodes")
export class NodesController {
  constructor(private readonly nodes: NodesService) {}

  @Get("health")
  health() { return { service: "zenxcloud-api", status: "ok", timestamp: new Date().toISOString() }; }

  @Post("enrollment-tokens")
  async issue(@Headers("x-admin-api-key") key: string, @Body() body: { nodeName?: string }) {
    if (!adminAuthorized(key)) throw new UnauthorizedException("Admin API key required.");
    const nodeName = body?.nodeName?.trim();
    if (!nodeName || nodeName.length > 80) throw new UnauthorizedException("Provide a nodeName (1-80 characters).");
    return this.nodes.issueEnrollment(nodeName);
  }

  @Post("enroll")
  @HttpCode(201)
  enroll(@Body() body: { token?: string; fqdn?: string; publicAddress?: string; agentPort?: number; cpuThreads?: number; memoryBytes?: string }) {
    if (!body?.token || !body.fqdn || !body.publicAddress) throw new UnauthorizedException("token, fqdn and publicAddress are required.");
    if (body.memoryBytes && !/^\\d+$/.test(body.memoryBytes)) throw new UnauthorizedException("memoryBytes must be an integer string.");
    return this.nodes.enroll({
      token: body.token, fqdn: body.fqdn, publicAddress: body.publicAddress,
      agentPort: body.agentPort, cpuThreads: body.cpuThreads, memoryBytes: body.memoryBytes,
    });
  }

  @Post("heartbeat")
  @HttpCode(200)
  heartbeat(@Headers("authorization") authorization: string, @Body() body: { cpuThreads?: number; memoryBytes?: string; diskBytes?: string }) {
    const token = authorization?.startsWith("Bearer ") ? authorization.slice(7) : "";
    if (!token) throw new UnauthorizedException("Bearer node token required.");
    for (const value of [body?.memoryBytes, body?.diskBytes]) if (value !== undefined && !/^\\d+$/.test(value)) throw new UnauthorizedException("Metrics must be non-negative integer strings.");
    return this.nodes.heartbeat(token, body ?? {});
  }

  @Get()
  list() { return this.nodes.list(); }
}
