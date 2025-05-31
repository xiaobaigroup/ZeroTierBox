
export class DnsServer {
  type: number;
  nameserver: string;
  constructor(type: number, nameserver: string) {
    this.type = type;
    this.nameserver = nameserver;
  }
}

