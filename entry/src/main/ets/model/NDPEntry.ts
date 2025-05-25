import Network from '@system.network';


export class NDPEntry {
  mac: number;
  address: string;  // InetAddress is typically represented as a string in TypeScript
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