import { IpAddress } from "../sdk/VirtualNetworkDNS";
import { DnsServer } from "./DnsServer";

@Observed
export class Network {
  networkId: string; //hex string
  networkName?: string;
  lastActivated: boolean;
  networkConfig: NetworkConfig;
  constructor(
    networkId: string, //hex string
    networkName: string,
    lastActivated: boolean,
    networkConfig: NetworkConfig,
  ) {
    this.networkId = networkId;
    this.networkName = networkName;
    this.lastActivated = lastActivated;
    this.networkConfig = networkConfig
  }
  dnsModel(){
    if (this.networkConfig.dnsServers.length == 0){
      return "none"
    }
    if (!this.networkConfig.useCustomDNS){
      return "net"
    }
    return "custom"
  }
}

export class NetworkConfig {
  routeViaZeroTier: boolean;
  useCustomDNS: boolean;
  dnsMode: number;
  assignedAddresses: IpAddress[] = []; // Assuming AssignedAddress is another class
  dnsServers: DnsServer[] = []; // Assuming DnsServer is another class
  constructor(
    routeViaZeroTier: boolean,
    useCustomDNS: boolean,
    dnsMode: number,
  ) {
    this.routeViaZeroTier = routeViaZeroTier;
    this.useCustomDNS = useCustomDNS;
    this.dnsMode = dnsMode;
    this.dnsServers = [
      new DnsServer(1, ""),
      new DnsServer(1, ""),
      new DnsServer(2, ""),
      new DnsServer(2, "")
    ]
  }
}