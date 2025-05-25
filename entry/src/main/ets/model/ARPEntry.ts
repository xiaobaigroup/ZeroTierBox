export class ARPEntry {
  mac: number;
  address: string;  // InetAddress is a Java class for IP addresses, in TypeScript it's typically a string
  private time: number;

  constructor(mac: number, address: string) {
    this.mac = mac;
    this.address = address;
    this.updateTime();
  }

  private updateTime(): void {
    this.time = Date.now();
  }

  // Getter for `time` to prevent direct access
  getTime(): number {
    return this.time;
  }
}
export class ARPReplyData {
  destMac: number;  // `long` in Java is represented as `number` in TypeScript
  destAddress: string;  // `InetAddress` is typically a string in TypeScript to represent an IP address

  constructor(destMac: number, destAddress: string) {
    this.destMac = destMac;
    this.destAddress = destAddress;
  }
}