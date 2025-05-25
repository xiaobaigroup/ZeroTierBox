import { SettingsData } from "../entities/SettingsData"


export const SettingsList = (): SettingsData[] => {
  let result: SettingsData[] = new Array()
  result = [
    new SettingsData(0, 'Planet设置', ''),
    new SettingsData(1, '启动自定义Planet', '可以让客户端完全隔离Zerotier官方服务器，需手动重连配置生效'),
    new SettingsData(2, '设置Planet文件', ''),
    new SettingsData(0, '网络设置', ''),
    new SettingsData(1, '允许移动网络下使用', ''),
    new SettingsData(1, '禁用Ipv6', '需要手动断开、重连使配置生效'),

  ]
  return result
}