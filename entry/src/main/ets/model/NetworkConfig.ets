import { AssignedAddress } from "./AssignedAddress";
import { DnsServer } from "./DnsServer";

export class Network {
  networkId: string; //hex string
  networkName: string;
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
  assignedAddresses: AssignedAddress[] = []; // Assuming AssignedAddress is another class
  dnsServers: DnsServer[] = []; // Assuming DnsServer is another class
  constructor(
    routeViaZeroTier: boolean,
    useCustomDNS: boolean,
    dnsMode: number,
    dnsServers: DnsServer[]
  ) {
    this.routeViaZeroTier = routeViaZeroTier;
    this.useCustomDNS = useCustomDNS;
    this.dnsMode = dnsMode;
    this.dnsServers = dnsServers
  }
}