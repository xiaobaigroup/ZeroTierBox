import { vpnExtension } from '@kit.NetworkKit';
import { common, Context } from '@kit.AbilityKit';
import { JSON } from '@kit.ArkTS';

export class Address {
  address: string;
  family: number;
  constructor(address: string, family: number) {
    this.address = address;
    this.family = family;
  }
}
class AddressWithPrefix {
  address: Address;
  prefixLength: number;
  constructor(address: Address, prefixLength: number) {
    this.address = address;
    this.prefixLength = prefixLength;
  }
}
class RouteInfo{
  interface: string = "";
  destination: AddressWithPrefix = new AddressWithPrefix(new Address("10.242.0.0",1), 1);
  gateway: Address = new Address("",1);
  hasGateway: boolean = false;
  isDefaultRoute: boolean = false;
}
class Config {
  addresses: AddressWithPrefix[];
  mtu: number;
  routes: RouteInfo[];
  dnsAddresses: string[];
  trustedApplications: string[];
  blockedApplications: string[];
  constructor(
    tunIp: string,
    blockedAppName: string
  ) {
    this.addresses = [
      new AddressWithPrefix(new Address(tunIp, 1), 24)
    ];
    this.routes = [new RouteInfo()];
    this.mtu = 1400;
    this.dnsAddresses = ["172.19.0.2"];
    this.blockedApplications = []
    this.trustedApplications =[];
  }
}
export class VpnService{
  noVpn: boolean = false // 模拟器开启
  running: boolean = false
  vpnConnection : vpnExtension.VpnConnection | undefined
  public configPath: string = ""
  protectSocketPath: string = ""
  context?: Context
  constructor() {
  }
  async StartVpn(context: Context, tunnelConfig: string, fd:number): Promise<number> {
    let config = JSON.parse(tunnelConfig) as Config
    console.log("VPNService", `tunnelConfig: ${tunnelConfig}`)
    let tunFd = -1
    try {
      this.vpnConnection = vpnExtension.createVpnConnection(context as common.VpnExtensionContext);
      if (this.vpnConnection) {

        tunFd = await this.vpnConnection.create(config)
        await this.vpnConnection.protect(fd)
        console.log("VPNService", `获取tunFd: ${tunFd}`)
      }
      return tunFd;
    } catch (error) {
      console.log("VPNService", `Vpn启动失败  ${error.message} => ${error.stack}` )
      this.vpnConnection?.destroy()
      return -1
    }
  }
  protected(fd: number){
    this.vpnConnection?.protect(fd)
  }
  stopVpn(){
    console.log("VPNService", `停止vpn服务` )
    this.vpnConnection?.destroy()
  }
}
export default new VpnService()


