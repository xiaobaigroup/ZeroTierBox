import { UIConfig } from "../../entryability/AppState"
import { ZTConfig } from "../../service/Config"
import { OptionItem, SettingsData } from "../entities/SettingsData"


export const SettingsList = (ztConfig: ZTConfig, uiConfig: UIConfig): SettingsData[] => {
  let result: SettingsData[] = new Array()
  result = [
    new SettingsData(0, $r('app.string.planet_settings'), ''),
    new SettingsData(1, $r('app.string.planet_settings_custom'), $r('app.string.planet_settings_custom_tips'), ztConfig.customPlanet),
    new SettingsData(3, $r('app.string.planet_settings_file'), ''),
    new SettingsData(0, $r('app.string.preferences_network'), ''),
    new SettingsData(1, $r('app.string.preferences_network_disable_ipv6'), $r('app.string.preferences_network_disable_ipv6_summary'), ztConfig.disableIPv6),
    new SettingsData(0, $r('app.string.preferences_general'), ''),
    new SettingsData(2, $r('app.string.language'), $r('app.string.zh_CN'), uiConfig.currentLanguage).bindOption(LanguageMenu),
    new SettingsData(1, $r('app.string.simulate_locate'), $r('app.string.simulate_locate_subtitle'), uiConfig.backgroundLocateModel),
    new SettingsData(1, $r('app.string.simulate_pip'), $r('app.string.simulate_pip_subtitle'), uiConfig.backgroundPiPModel),
    new SettingsData(4, $r('app.string.user_privacy'), ''),
  ]
  return result
}

const LanguageMenu: OptionItem[] = [
  {title: $r('app.string.zh_CN'), value: 'zh-CN'},
  {title: $r('app.string.en_US'), value: 'en-US'},
]