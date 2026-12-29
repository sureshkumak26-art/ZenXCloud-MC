import { Injectable } from "@nestjs/common";
@Injectable()
export class NodesService {
  // Placeholder only: no live node records are returned until database persistence is wired.
  listDemoSafe() {
    return { configured: false, nodes: [], message: "Connect PostgreSQL and complete admin authentication before enrolling nodes." };
  }
}