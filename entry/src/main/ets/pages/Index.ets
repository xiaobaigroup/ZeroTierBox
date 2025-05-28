import {  nullNetwork } from '../common/entities/Network'
import { UIConfig } from '../entryability/AppState'
import { Home } from '../view/Home'
import { emitter } from '@kit.BasicServicesKit'
import { EventIds } from '../common/EventConstants'
import ZeroTierViewModel from '../service/ZeroTierViewModel'
import { Network } from '../model/NetworkConfig'

@Entry
@Component
struct Index {
  // 测试数据，后续置空
  @Provide NetworkData: Network[]  = []
  @Provide isNewNet: boolean = false
  @Provide isNewMoon: boolean = false
  @Provide currentBp: string = 'unknown'
  @Provide currentViewNetwork: Network = nullNetwork
  @Provide currentRadioNetwork: Network = nullNetwork
  // 是否开启前景模糊
  @Provide isEnableIndexForegroundBlur: boolean = false
  // 状态栏避让高度
  @StorageProp('topRectHeight') topRectHeight: number = 0
  @StorageLink('uiConfig') uiConfig: UIConfig = new UIConfig()
  // 导航条区域的高度
  @StorageProp('bottomRectHeight') bottomRectHeight: number = 0
  // 网络信息路由
  @Provide('netPageStack') netPageStack: NavPathStack = new NavPathStack()
  // Moon节点路由
  @Provide('moonPageStack') moonPageStack: NavPathStack = new NavPathStack()
  // 主题色
  @Provide('icon_emphasize') icon_emphasize: ResourceColor = $r('sys.color.icon_emphasize')

  aboutToAppear(): void {
    emitter.on({eventId: EventIds.FetchNetworks}, async ()=>{
      this.NetworkData = await ZeroTierViewModel.fetchNetworkList()
      if (this.NetworkData.length >0)
        this.currentViewNetwork = this.NetworkData[0]
    })
    emitter.emit({eventId: EventIds.FetchNetworks})
  }
  build() {
    Column() {
      Home()
    }
    .height('100%')
    .width('100%')
    .backgroundColor($r('app.color.background'))
    .foregroundBlurStyle(
      this.isEnableIndexForegroundBlur && this.uiConfig.BackgroundBlurr ? BlurStyle.Thin : BlurStyle.NONE,
      { colorMode: ThemeColorMode.SYSTEM, adaptiveColor: AdaptiveColor.DEFAULT, scale: 0.3 })
    .padding({ top: this.topRectHeight, bottom: this.bottomRectHeight - 10 })
  }
}

