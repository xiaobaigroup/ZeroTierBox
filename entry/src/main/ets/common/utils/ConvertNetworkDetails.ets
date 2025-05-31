import { Network } from '../../model/NetworkConfig';
import { VirtualNetworkConfig } from '../../sdk/VirtualNetworkConfig';
import {  NetworkDetails } from '../entities/Network';

export async  function ConvertInfo(item: Network, virtualConfig: VirtualNetworkConfig | undefined, context: Context): Promise<NetworkDetails[]> {
  let ips: NetworkDetails[] = (virtualConfig?.assignedAddresses ?? []).map(d => {
    return ({ title: '内网ip', value: d.address + ":" + d.port}) as NetworkDetails
  });
  let dns = virtualConfig?.dns?.server_addr?.map((d)=>d.address).join(",") ?? ""
  const Info: NetworkDetails[] = [
    { title: '网络名称', value: virtualConfig?.name ?? '未知'},
    { title: '网络ID', value: item.networkId },
    { title: '状态', value: await VirtualNetworkConfig.GetStatus(context,virtualConfig) ?? '尚未连接' },
    { title: '网络类型', value: await VirtualNetworkConfig.GetType(context, virtualConfig) ?? '' },
    ...ips,
    { title: 'MAC地址', value: virtualConfig?.mac ?? ''},
    { title: 'MTU', value: virtualConfig?.mtu ?? ''},
    { title: '广播', value: virtualConfig?.broadcastEnabled ? '启用' : '关闭' },
    { title: '网络桥接', value: virtualConfig?.bridge ? '启用' : '禁用' },
    { title: 'Search Domain', value: virtualConfig?.dns?.domain ?? ""  },
    { title: 'DNS Addresses', value: dns  },
  ]
  return Info
}