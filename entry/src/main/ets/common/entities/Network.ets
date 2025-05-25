import { Network, NetworkConfig } from "../../model/NetworkConfig"


interface DNSInfo {
  ipv4: string[],
  ipv6: string[]
}
export const nullNetwork = new Network("","", false, new NetworkConfig(false,false, 0,[]))
export interface NetworkDetails {
  title: string,
  value: string | number
}
export  { Network, NetworkConfig } from "../../model/NetworkConfig"