
enum VirtualNetworkConfigOperation {
  VIRTUAL_NETWORK_CONFIG_OPERATION_UP = 1,
  VIRTUAL_NETWORK_CONFIG_OPERATION_CONFIG_UPDATE = 2,
  VIRTUAL_NETWORK_CONFIG_OPERATION_DOWN = 3,
  VIRTUAL_NETWORK_CONFIG_OPERATION_DESTROY = 4
}

namespace VirtualNetworkConfigOperation {
  export function fromInt(id: number): VirtualNetworkConfigOperation {
    switch (id) {
      case 1:
        return VirtualNetworkConfigOperation.VIRTUAL_NETWORK_CONFIG_OPERATION_UP;
      case 2:
        return VirtualNetworkConfigOperation.VIRTUAL_NETWORK_CONFIG_OPERATION_CONFIG_UPDATE;
      case 3:
        return VirtualNetworkConfigOperation.VIRTUAL_NETWORK_CONFIG_OPERATION_DOWN;
      case 4:
        return VirtualNetworkConfigOperation.VIRTUAL_NETWORK_CONFIG_OPERATION_DESTROY;
      default:
        throw new Error("Unhandled value: " + id);
    }
  }
}

enum VirtualNetworkType {
  NETWORK_TYPE_PRIVATE = 0,
  NETWORK_TYPE_PUBLIC = 1
}
enum VirtualNetworkStatus {
  NETWORK_STATUS_REQUESTING_CONFIGURATION = 0,
  NETWORK_STATUS_OK = 1,
  NETWORK_STATUS_ACCESS_DENIED = 2,
  NETWORK_STATUS_NOT_FOUND = 3,
  NETWORK_STATUS_PORT_ERROR = 4,
  NETWORK_STATUS_CLIENT_TOO_OLD = 5,
  NETWORK_STATUS_AUTHENTICATION_REQUIRED = 6
}

export class VirtualNetworkConfig {
  private readonly nwid: number;
  private readonly mac: number;
  private readonly name: string;
  private readonly status: VirtualNetworkStatus;
  private readonly type: VirtualNetworkType;
  private readonly mtu: number;
  private readonly dhcp: boolean;
  private readonly bridge: boolean;
  private readonly broadcastEnabled: boolean;
  private readonly portError: number;
  private readonly netconfRevision: number;
  private readonly assignedAddresses: string[]; // 使用字符串数组代替 InetSocketAddress[]
  private readonly routes: string[]; // 假设 VirtualNetworkRoute 是一个字符串数组
  private readonly dns: string; // 假设 VirtualNetworkDNS 是字符串类型

  constructor(
    nwid: number,
    mac: number,
    name: string,
    status: VirtualNetworkStatus,
    type: VirtualNetworkType,
    mtu: number,
    dhcp: boolean,
    bridge: boolean,
    broadcastEnabled: boolean,
    portError: number,
    netconfRevision: number,
    assignedAddresses: string[],
    routes: string[],
    dns: string
  ) {
    this.nwid = nwid;
    this.mac = mac;
    this.name = name;
    this.status = status;
    this.type = type;
    this.mtu = mtu;
    this.dhcp = dhcp;
    this.bridge = bridge;
    this.broadcastEnabled = broadcastEnabled;
    this.portError = portError;
    this.netconfRevision = netconfRevision;
    this.assignedAddresses = assignedAddresses;
    this.routes = routes;
    this.dns = dns;
  }

  compareTo(other: VirtualNetworkConfig): number {
    if (this.nwid < other.nwid) return -1;
    if (this.nwid > other.nwid) return 1;
    return 0; // nwid 相等
  }
}