
export interface IpAddress{
  address: string
  port: number
}

export class VirtualNetworkDNS  {
  domain: string;
  server_addr: Array<IpAddress>;
  constructor(domain: string, servers: Array<IpAddress>) {
    this.domain = domain;
    this.server_addr = servers;
  }
}