import { Body, Controller, Get, Headers, HttpCode, Post, UnauthorizedException } from "@nestjs/common";
import { NodesService } from "./nodes.service";

@Controller("nodes")
export class NodesController {
  constructor(private readonly nodes: NodesService) {}

  @Get("health")
  health() { return { service: "zenxcloud-api", status: "ok", timestamp: new Date().toISOString() }; }

  // Enrollment is intentionally disabled until an admin-authenticated, hashed one-time token
  // issuer and TLS deployment are configured. Never accept a node-supplied shared secret here.
  @Post("enroll")
  @HttpCode(501)
  enroll(@Body() _body: unknown, @Headers("authorization") _authorization?: string) {
    throw new UnauthorizedException("Node enrollment is not configured. Create a one-time token from the secured admin panel first.");
  }

  @Get()
  list() { return this.nodes.listDemoSafe(); }
}