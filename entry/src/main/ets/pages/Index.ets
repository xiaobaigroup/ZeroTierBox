import { Network } from '../common/entities/Network'
import { UIConfig } from '../entryability/AppState'
import { Home } from '../view/Home'

@Entry
@Component
struct Index {
  @Provide NetworkData: Network[]  = [
    {
      name: 'Xiaobai_Network',
      id: 'QWERTYUIOPASDFGH',
      status: true,
      type: true,
      ip: '255.255.255.255',
      mac: 'aa:bb:cc:dd:ee:ff',
      mtu: 2800,
      broadcast: true,
      bridging: false,
      dns: '无',
    },
    {
      name: 'Xiaobai_Network',
      id: 'QWERTYUIOPASDFGH',
      status: true,
      type: true,
      ip: '255.255.255.255',
      mac: 'aa:bb:cc:dd:ee:ff',
      mtu: 2800,
      broadcast: true,
      bridging: false,
      dns: '无',
    },
    {
      name: 'Xiaobai_Network',
      id: 'QWERTYUIOPASDFGH',
      status: true,
      type: true,
      ip: '255.255.255.255',
      mac: 'aa:bb:cc:dd:ee:ff',
      mtu: 2800,
      broadcast: true,
      bridging: false,
      dns: '无',
    },
    {
      name: 'Xiaobai_Network',
      id: 'QWERTYUIOPASDFGH',
      status: true,
      type: true,
      ip: '255.255.255.255',
      mac: 'aa:bb:cc:dd:ee:ff',
      mtu: 2800,
      broadcast: true,
      bridging: false,
      dns: '无',
    }

  ]
  // 是否开启前景模糊
  @Provide isEnableIndexForegroundBlur: boolean = false
  // 状态栏避让高度
  @StorageProp('topRectHeight') topRectHeight: number = 0
  @StorageLink('uiConfig') uiConfig: UIConfig = new UIConfig()
  // 导航条区域的高度
  @StorageProp('bottomRectHeight') bottomRectHeight: number = 0
  // 主题色
  @Provide('icon_emphasize') icon_emphasize: ResourceColor = $r('sys.color.icon_emphasize')

  build() {
    Column() {
      Home()
    }
    .height('100%')
    .width('100%')
    .backgroundColor($r('app.color.background'))
    .foregroundBlurStyle(
      this.isEnableIndexForegroundBlur && this.uiConfig.BackgroundBlurr ? BlurStyle.Thin : BlurStyle.NONE,
      { colorMode: ThemeColorMode.SYSTEM, adaptiveColor: AdaptiveColor.DEFAULT, scale: 0.3 }
    )
    .padding({ top: px2vp(this.topRectHeight) })
  }
}