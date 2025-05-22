import { Network, nullNetwork } from '../common/entities/Network'
import { UIConfig } from '../entryability/AppState'
import { Home } from '../view/Home'

@Entry
@Component
struct Index {
  // 测试数据，后续置空
  @Provide NetworkData: Network[]  = [
    {
      name: '0Xiaobai_Network1',
      id: 'QWERTYUIOPASDFGH',
      status: true,
      type: true,
      ip: '255.255.255.255',
      mac: 'aa:bb:cc:dd:ee:ff',
      mtu: 2800,
      broadcast: true,
      bridging: false,
      dns: 'net',
      dns_info: {
        ipv4: ['http://127.0.0.1'],
        ipv6: ['https://127.0.0.1']
      },
      enable_route: true
    },
    {
      name: '1Xiaobai_Network2',
      id: 'QWERTYUIOLASDFGH',
      status: true,
      type: true,
      ip: '125.255.255.255',
      mac: 'aa:bb:cc:dd:ee:ff',
      mtu: 2800,
      broadcast: false,
      bridging: true,
      dns: 'custom',
      dns_info: {
        ipv4: ['http://127.0.0.1'],
        ipv6: ['https://127.0.0.1']
      },
      enable_route: false
    },
    {
      name: '2Xiaobai_Network3',
      id: 'QWERTYUIOPASFJHH',
      status: true,
      type: true,
      ip: '255.255.235.255',
      mac: 'aa:bb:cc:gg:ee:ff',
      mtu: 2800,
      broadcast: true,
      bridging: false,
      dns: 'not',
      dns_info: {
        ipv4: ['http://127.0.0.1'],
        ipv6: ['https://127.0.0.1']
      },
      enable_route: false
    },
    {
      name: '3Xiaobai_Network4',
      id: 'QWERTYUIOPASDFHD',
      status: true,
      type: true,
      ip: '255.165.255.255',
      mac: 'aa:bb:cc:dd:ee:ff',
      mtu: 2800,
      broadcast: true,
      bridging: false,
      dns: 'net',
      dns_info: {
        ipv4: ['http://127.0.0.1'],
        ipv6: ['https://127.0.0.1']
      },
      enable_route: false
    }

  ]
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

