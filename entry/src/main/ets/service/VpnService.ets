import { vpnExtension } from '@kit.NetworkKit';
import { common, Context } from '@kit.AbilityKit';
import { JSON } from '@kit.ArkTS';
import { NetworkConfig } from '../model/NetworkConfig';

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
export class RouteInfo{
  interface: string = "vpn-tun";
  destination: AddressWithPrefix
  gateway: Address = new Address("",1);
  hasGateway: boolean = false;
  isDefaultRoute: boolean = false;
  constructor(ip:string, prefix: number) {
    this.destination = new AddressWithPrefix(new Address(ip,1), prefix);
  }
}
export class VpnConfig {
  addresses: AddressWithPrefix[];
  mtu: number;
  routes: RouteInfo[];
  dnsAddresses: string[];
  isIPv6Accepted: boolean = false;
  trustedApplications: string[];
  blockedApplications: string[];
  constructor(
    tunIp: string,
    len: number
  ) {
    this.addresses = [
      new AddressWithPrefix(new Address(tunIp, 1), len)
    ];
    this.routes = [];
    this.mtu = 1500;
    this.dnsAddresses = [];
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
  async StartVpn(context: Context, fd:number, vpnConfig: VpnConfig): Promise<number> {
    console.log("VPNService", `tunnelConfig: ${JSON.stringify(vpnConfig)}`)
    let tunFd = -1
    try {
      this.vpnConnection = vpnExtension.createVpnConnection(context as common.VpnExtensionContext);
      if (this.vpnConnection) {
        console.log("VPNService", `protect: ${fd}`)
        await this.vpnConnection.protect(fd)
        tunFd = await this.vpnConnection.create(new VpnConfig(vpnConfig.addresses[0].address.address, vpnConfig.addresses[0].prefixLength))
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
  addDnsService(netConfig: NetworkConfig, config: VpnConfig, disableIpv6: boolean){
    config.isIPv6Accepted = !disableIpv6
    switch (netConfig.dnsMode){
      case 0:
        config.dnsAddresses = []
        break
      case 1:
        break
      case 2:
        if(disableIpv6){
          config.dnsAddresses = netConfig.dnsServers.filter(f=>f.type == 1).map(d => d.nameserver)
        }else{
          config.dnsAddresses = netConfig.dnsServers.map(d => d.nameserver)
        }
      break
    }
    config.routes
  }
}
export default new VpnService()


