import { Network, NetworkDetails } from '../entities/Network';

export function ConvertInfo(item: Network): NetworkDetails[] {
  const Info: NetworkDetails[] = [
    { title: '网络名称', value: item.name },
    { title: '网络ID', value: item.id },
    { title: '状态', value: item.status ? '正常' : '失效' },
    { title: '网络类型', value: item.type ? '公共' : '私有' },
    { title: '内网IP', value: item.ip },
    { title: 'MAC地址', value: item.mac },
    { title: 'MTU', value: item.mtu },
    { title: '广播', value: item.broadcast ? '启用' : '关闭' },
    { title: '网络桥接', value: item.bridging ? '启用' : '禁用' },
    { title: 'DNS模式', value: item.dns == 'not' ? '无' : item.dns == 'net' ? '网络' : '自定义' },
  ]
  return Info
}