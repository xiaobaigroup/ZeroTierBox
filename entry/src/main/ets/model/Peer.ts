import { IpAddress } from "../sdk/VirtualNetworkDNS"

interface PhysicalPath{
  address: IpAddress
  perferred: boolean
}
export interface Peer{
  address: string
  versionMajor: number
  versionMinor: number
  versionRev: number
  latency: number
  role: number
  paths: PhysicalPath[]
}