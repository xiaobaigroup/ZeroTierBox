
export interface IpAddress{
  address: string
  port: number
}

export class VirtualNetworkDNS  {

  private domain: string;
  private servers: Array<IpAddress>;

  constructor(domain: string, servers: Array<IpAddress>) {
    this.domain = domain;
    this.servers = servers;
  }


}