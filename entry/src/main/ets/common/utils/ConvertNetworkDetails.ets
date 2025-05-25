import { Network } from '../../model/NetworkConfig';
import {  NetworkDetails } from '../entities/Network';

export function ConvertInfo(item: Network): NetworkDetails[] {
  const Info: NetworkDetails[] = [
    { title: '网络名称', value: item.networkName },
    { title: '网络ID', value: item.networkId },
    { title: '状态', value: item.lastActivated ? '正常' : '失效' },
    { title: '网络类型', value: item.networkConfig.dnsMode ? '公共' : '私有' },
    { title: '内网IP', value: "" },
    { title: 'MAC地址', value: "" },
    { title: 'MTU', value: "" },
    { title: '广播', value: false ? '启用' : '关闭' },
    { title: '网络桥接', value: false ? '启用' : '禁用' },
    { title: 'DNS模式', value: item.networkConfig.useCustomDNS? '自定义': "" },
  ]
  return Info
}