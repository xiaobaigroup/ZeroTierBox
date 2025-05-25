
export class VirtualNetworkDNS  {

  private domain: string;
  private servers: Array<InetSocketAddress>;

  constructor(domain: string, servers: Array<InetSocketAddress>) {
    this.domain = domain;
    this.servers = servers;
  }

  // `toString` 方法类似于 Java 中的 toString
  toString(): string {
    return `VirtualNetworkDNS(${this.domain}, ${this.servers})`;
  }

  // `equals` 方法模拟 Java 中的 equals
  equals(o: any): boolean {
    if (o === null) {
      return false;
    }

    if (!(o instanceof VirtualNetworkDNS)) {
      return false;
    }

    const d = o as VirtualNetworkDNS;

    return this.domain === d.domain && this.servers === d.servers;
  }

  // `compareTo` 方法类似于 Java 中的 compareTo，模拟 Comparable 接口
  compareTo(o: VirtualNetworkDNS): number {
    return this.domain.localeCompare(o.domain);
  }

  // `hashCode` 方法模拟 Java 中的 hashCode
  hashCode(): number {
    let result = 17;
    result = 37 * result + this.domain.hashCode();
    result = 37 * result + this.servers.hashCode();
    return result;
  }

  // Getter methods
  getDomain(): string {
    return this.domain;
  }

  getServers(): Array<InetSocketAddress> {
    return this.servers;
  }
}