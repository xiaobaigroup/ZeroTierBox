import { Context } from "@ohos.arkui.UIContext";
import { IpAddress, VirtualNetworkDNS } from "./VirtualNetworkDNS";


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
export enum VirtualNetworkStatus {
  NETWORK_STATUS_REQUESTING_CONFIGURATION = 0,
  NETWORK_STATUS_OK = 1,
  NETWORK_STATUS_ACCESS_DENIED = 2,
  NETWORK_STATUS_NOT_FOUND = 3,
  NETWORK_STATUS_PORT_ERROR = 4,
  NETWORK_STATUS_CLIENT_TOO_OLD = 5,
  NETWORK_STATUS_AUTHENTICATION_REQUIRED = 6
}


export async function  ShowNetworkStatus(context: Context, status: number){
  let message: string | undefined = undefined
  switch (status) {
    case VirtualNetworkStatus.NETWORK_STATUS_OK:
      message = await context.resourceManager.getStringValue($r("app.string.toast_network_status_ok"))
      break;
    case VirtualNetworkStatus.NETWORK_STATUS_ACCESS_DENIED:
      message = await context.resourceManager.getStringValue($r("app.string.toast_network_status_access_denied"))
      break;
    case VirtualNetworkStatus.NETWORK_STATUS_NOT_FOUND:
      message = await context.resourceManager.getStringValue($r("app.string.toast_network_status_not_found"))
      break;
    case VirtualNetworkStatus.NETWORK_STATUS_PORT_ERROR:
      message = await context.resourceManager.getStringValue($r("app.string.toast_network_status_port_error"))
      break;
    case VirtualNetworkStatus.NETWORK_STATUS_CLIENT_TOO_OLD:
      message = await context.resourceManager.getStringValue($r("app.string.toast_network_status_client_too_old"))
      break;
    case VirtualNetworkStatus.NETWORK_STATUS_AUTHENTICATION_REQUIRED:
      message = await context.resourceManager.getStringValue($r("app.string.toast_network_status_authentication_required"))
      break;
    case VirtualNetworkStatus.NETWORK_STATUS_REQUESTING_CONFIGURATION:
    default:
      break;
  }
  return message;
}
export async function  GetNetworkStatus(context: Context, status: number){
  let message: string | undefined = undefined
  switch (status) {
    case VirtualNetworkStatus.NETWORK_STATUS_OK:
      message = await context.resourceManager.getStringValue($r("app.string.network_status_ok"))
      break;
    case VirtualNetworkStatus.NETWORK_STATUS_ACCESS_DENIED:
      message = await context.resourceManager.getStringValue($r("app.string.network_status_access_denied"))
      break;
    case VirtualNetworkStatus.NETWORK_STATUS_NOT_FOUND:
      message = await context.resourceManager.getStringValue($r("app.string.network_status_not_found"))
      break;
    case VirtualNetworkStatus.NETWORK_STATUS_PORT_ERROR:
      message = await context.resourceManager.getStringValue($r("app.string.network_status_port_error"))
      break;
    case VirtualNetworkStatus.NETWORK_STATUS_CLIENT_TOO_OLD:
      message = await context.resourceManager.getStringValue($r("app.string.network_status_client_too_old"))
      break;
    case VirtualNetworkStatus.NETWORK_STATUS_AUTHENTICATION_REQUIRED:
      message = await context.resourceManager.getStringValue($r("app.string.network_status_authentication_required"))
      break;
    case VirtualNetworkStatus.NETWORK_STATUS_REQUESTING_CONFIGURATION:
    default:
      break;
  }
  return message;
}


export class VirtualNetworkConfig {
  private readonly nwid: number;
  readonly mac: number;
  readonly name: string;
  readonly status: VirtualNetworkStatus;
  readonly type: VirtualNetworkType;
  readonly mtu: number;
  readonly dhcp: boolean;
  readonly bridge: boolean;
  readonly broadcastEnabled: boolean;
  readonly portError: number;
  readonly netconfRevision: number;
  readonly assignedAddresses: IpAddress[]; // 使用字符串数组代替 InetSocketAddress[]
  readonly routes: string[]; // 假设 VirtualNetworkRoute 是一个字符串数组
  readonly dns: VirtualNetworkDNS; // 假设 VirtualNetworkDNS 是字符串类型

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
    assignedAddresses: IpAddress[],
    routes: string[],
    dns: VirtualNetworkDNS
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
  static async  GetStatus(context: Context, c: VirtualNetworkConfig | undefined): Promise<string | undefined>{
    if(!c)
      return;
    return await GetNetworkStatus(context, c.status)
  }
  static async GetType(context: Context, c: VirtualNetworkConfig | undefined): Promise<string | undefined>{
    switch (c?.type){
      case  VirtualNetworkType.NETWORK_TYPE_PRIVATE : return  await context.resourceManager.getStringValue($r("app.string.network_type_private"))
      case  VirtualNetworkType.NETWORK_TYPE_PUBLIC : return  await context.resourceManager.getStringValue($r("app.string.network_type_public"))
      default :
        return await context.resourceManager.getStringValue($r("app.string.network_type_unknown"))
    }
  }
  compareTo(other: VirtualNetworkConfig): number {
    if (this.nwid < other.nwid) return -1;
    if (this.nwid > other.nwid) return 1;
    return 0; // nwid 相等
  }
}



