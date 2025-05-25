import { Network } from '../../model/NetworkConfig';
import { VirtualNetworkConfig } from '../../sdk/VirtualNetworkConfig';
import {  NetworkDetails } from '../entities/Network';

export function ConvertInfo(item: Network, virtualConfig: VirtualNetworkConfig | undefined): NetworkDetails[] {
  let ips: NetworkDetails[] = (virtualConfig?.assignedAddresses ?? []).map(d => {
    return ({ title: '内网ip', value: d}) as NetworkDetails
  });
  const Info: NetworkDetails[] = [
    { title: '网络名称', value: virtualConfig?.name ?? '未知'},
    { title: '网络ID', value: item.networkId },
    { title: '状态', value: virtualConfig?.getStatus() ?? '尚未连接' },
    { title: '网络类型', value: virtualConfig?.getType() ?? '' },
    ...ips,
    { title: 'MAC地址', value: virtualConfig?.mac ?? ''},
    { title: 'MTU', value: virtualConfig?.mtu ?? ''},
    { title: '广播', value: virtualConfig?.broadcastEnabled ? '启用' : '关闭' },
    { title: '网络桥接', value: virtualConfig?.bridge ? '启用' : '禁用' },
    { title: 'DNS模式', value:  virtualConfig?.dns ?? "无dns"  },
  ]
  return Info
}