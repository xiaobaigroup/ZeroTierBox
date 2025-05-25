import { common } from "@kit.AbilityKit";

export class DnsServer {
  id: number;
  networkId: number;
  nameserver: string;
  constructor(id: number, networkId: number, nameserver: string) {
    this.id = id;
    this.networkId = networkId;
    this.nameserver = nameserver;
  }
}

