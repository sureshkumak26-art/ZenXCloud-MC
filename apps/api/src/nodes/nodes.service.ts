import { Injectable, UnauthorizedException } from "@nestjs/common";
import { createHash, randomBytes } from "node:crypto";
import { PrismaService } from "../prisma/prisma.service";

const sha256 = (value: string) => createHash("sha256").update(value).digest("hex");

@Injectable()
export class NodesService {
  constructor(private readonly prisma: PrismaService) {}

  async issueEnrollment(nodeName: string) {
    const token = randomBytes(32).toString("base64url");
    const expiresAt = new Date(Date.now() + 15 * 60 * 1000);
    await this.prisma.nodeEnrollmentToken.create({
      data: { tokenHash: sha256(token), nodeName, expiresAt },
    });
    return { token, expiresAt: expiresAt.toISOString(), nodeName };
  }

  async enroll(input: { token: string; fqdn: string; publicAddress: string; agentPort?: number; cpuThreads?: number; memoryBytes?: string }) {
    const tokenHash = sha256(input.token);
    const record = await this.prisma.nodeEnrollmentToken.findUnique({ where: { tokenHash } });
    if (!record || record.usedAt || record.expiresAt <= new Date()) throw new UnauthorizedException("Enrollment token is invalid, expired, or already used.");

    const agentToken = randomBytes(48).toString("base64url");
    const node = await this.prisma.$transaction(async (tx) => {
      const consumed = await tx.nodeEnrollmentToken.updateMany({
        where: { id: record.id, usedAt: null, expiresAt: { gt: new Date() } },
        data: { usedAt: new Date() },
      });
      if (consumed.count !== 1) throw new UnauthorizedException("Enrollment token has already been used.");
      return tx.node.create({
        data: {
          name: record.nodeName, fqdn: input.fqdn, publicAddress: input.publicAddress,
          agentPort: input.agentPort ?? 8443, cpuThreads: input.cpuThreads ?? 1,
          memoryBytes: BigInt(input.memoryBytes ?? "0"), agentTokenHash: sha256(agentToken),
          status: "INSTALLING",
        },
        select: { id: true, name: true, fqdn: true, publicAddress: true, agentPort: true },
      });
    });
    return { node, agentToken, message: "Save this agent token securely. It is shown only once." };
  }

  async heartbeat(agentToken: string, metrics: { cpuThreads?: number; memoryBytes?: string; diskBytes?: string }) {
    const node = await this.prisma.node.findUnique({ where: { agentTokenHash: sha256(agentToken) } });
    if (!node) throw new UnauthorizedException("Invalid node agent credential.");
    const updated = await this.prisma.node.update({
      where: { id: node.id },
      data: {
        status: "ONLINE", lastHeartbeat: new Date(),
        cpuThreads: metrics.cpuThreads ?? node.cpuThreads,
        memoryBytes: metrics.memoryBytes === undefined ? node.memoryBytes : BigInt(metrics.memoryBytes),
        diskBytes: metrics.diskBytes === undefined ? node.diskBytes : BigInt(metrics.diskBytes),
      },
      select: { id: true, name: true, status: true, lastHeartbeat: true },
    });
    return updated;
  }

  async list() {
    const nodes = await this.prisma.node.findMany({
      orderBy: { createdAt: "desc" },
      select: { id: true, name: true, fqdn: true, location: true, publicAddress: true, agentPort: true, status: true, memoryBytes: true, diskBytes: true, cpuThreads: true, lastHeartbeat: true, createdAt: true },
    });
    return { configured: true, nodes: nodes.map(n => ({ ...n, memoryBytes: n.memoryBytes.toString(), diskBytes: n.diskBytes.toString() })) };
  }
}
