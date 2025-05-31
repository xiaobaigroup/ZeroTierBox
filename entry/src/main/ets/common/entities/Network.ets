import { Network, NetworkConfig } from "../../model/NetworkConfig"

export const nullNetwork = ()=>new Network("", "未知", false, new NetworkConfig(false, false, 0))


export interface NetworkDetails {
  title: string,
  value: string | number
}
export  { Network, NetworkConfig } from "../../model/NetworkConfig"