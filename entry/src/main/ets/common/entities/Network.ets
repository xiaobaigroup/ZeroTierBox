
export interface Network {
  name: string
  id: string
  status: boolean
  type: boolean
  ip: string
  mac: string
  mtu: number
  broadcast: boolean
  bridging: boolean
  dns: 'not' | 'net' | 'custom'
  dns_info: DNSInfo
  enable_route: boolean
}

interface DNSInfo {
  ipv4: string[],
  ipv6: string[]
}

export const nullNetwork: Network = {
  name: '',
  id: '',
  status: false,
  type: false,
  ip: '',
  mac: '',
  mtu: 0,
  broadcast: false,
  bridging: false,
  dns: 'not',
  dns_info: {
    ipv4: [],
    ipv6: []
  },
  enable_route: false
}

export interface NetworkDetails {
  title: string,
  value: string | number
}