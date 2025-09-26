import {  nullNetwork } from '../common/entities/Network'
import { UIConfig } from '../entryability/AppState'
import { Home } from '../view/Home'
import { emitter } from '@kit.BasicServicesKit'
import { EventIds } from '../common/EventConstants'
import ZeroTierViewModel from '../service/ZeroTierViewModel'
import { Network } from '../model/NetworkConfig'
import { PipManager } from '../common/utils/PipManager'
import { deviceInfo } from '@kit.BasicServicesKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { UserAgreementPage } from '../view/UserPrivacy'

@Entry
@Component
struct Index {

  @Provide NetworkData: Network[]  = []
  @Provide isNewNet: boolean = false
  @Provide isNewMoon: boolean = false
  @Provide showModalPage: boolean = false
  @Provide isShowWelcome: boolean = false
  @Provide currentBp: string = 'unknown'
  @Provide currentViewNetwork: Network = nullNetwork()
  // 是否开启前景模糊
  @Provide isEnableIndexForegroundBlur: boolean = false
  // 状态栏避让高度
  @StorageProp('topRectHeight') topRectHeight: number = 0
  @Provide @Watch('ShowPipChange') vpnStarted: boolean = false
  @StorageLink('uiConfig') @Watch('ShowPipChange') uiConfig: UIConfig = new UIConfig()
  // 导航条区域的高度
  @StorageProp('bottomRectHeight') bottomRectHeight: number = 0
  // 网络信息路由
  @Provide('netPageStack') netPageStack: NavPathStack = new NavPathStack()
  // Moon节点路由
  @Provide('moonPageStack') moonPageStack: NavPathStack = new NavPathStack()
  // 设置路由
  @Provide('settingsPageStack') settingsPageStack: NavPathStack = new NavPathStack()
  // 用户协议与隐私政策
  @Provide('PriUserPageStack') PageInfos: NavPathStack = new NavPathStack()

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
    .bindSheet($$this.isShowWelcome, this.WelcomeSheet(), {
      detents: [SheetSize.LARGE],
      showClose: false,
      dragBar: false,
      backgroundColor: $r('app.color.background'),
      keyboardAvoidMode: SheetKeyboardAvoidMode.RESIZE_ONLY,
      scrollSizeMode: ScrollSizeMode.CONTINUOUS,
      preferType: SheetType.CENTER,
      onWillDismiss: ((DismissSheetAction: DismissSheetAction) => {
        hilog.info(0xFF00, "WelcomeTestTag", "#onWillDismiss 欢迎页启用状态： %{private}s", this.isShowWelcome)
        if (!this.isShowWelcome || DismissSheetAction.reason === DismissReason.CLOSE_BUTTON) {
          hilog.info(0xFF00, "WelcomeTestTag", "#onWillDismiss 里 欢迎页启用状态： %{private}s", this.isShowWelcome)
          DismissSheetAction.dismiss()
        }
      }),
      onWillDisappear: () => {
        hilog.info(0xFF00, "WelcomeTestTag", "#onWillDisappear 欢迎页启用状态： %{private}s", this.isShowWelcome)
        // 关闭背景模糊
        this.isEnableIndexForegroundBlur = false
      },
      onDisappear: () => {
        this.PageInfos.clear()
      }
    })
  }

  @Builder
  WelcomeSheet() {
    UserAgreementPage()
  }

  async aboutToAppear() {
    // console.log(`WelcomeTestTag 前 是否首次启动：${JSON.stringify(this.uiConfig)}`)
    if (this.uiConfig.isFirstStart) {
      this.isShowWelcome = true
      this.isEnableIndexForegroundBlur = true
      // hilog.info(0xFF00, "WelcomeTestTag", "后 欢迎页启用状态： %{private}s", this.isShowWelcome)
    }
    emitter.on({eventId: EventIds.FetchNetworks}, async ()=>{
      this.NetworkData = await ZeroTierViewModel.fetchNetworkList()
      this.currentViewNetwork = await ZeroTierViewModel.fetchActivated()
    })
    emitter.emit({eventId: EventIds.FetchNetworks})
  }

  aboutToDisappear(): void {
    // 解注册画中画生命周期及状态回调
    PipManager.getInstance().unregisterPipStateChangeListener()
  }

  onPageShow(): void {
    this.ShowPipChange()
    PipManager.getInstance().stopPip()
  }

  onPageHide(): void {
    this.ShowPipChange()
  }

  /**
   * 画中画根据代理启动和后台按钮监听是否开启
   */
  ShowPipChange() {
    if (deviceInfo.deviceType === 'tablet') {
      PipManager.getInstance().updateContentSize(80, 30)
    }
    if(this.uiConfig.backgroundPiPModel && this.vpnStarted) {
      // 创建画中画控制器
      PipManager.getInstance().init(getContext(this))
      // 禁用自动启用
      PipManager.getInstance().setAutoStart(true)
      hilog.info(0xFF00, "PipTag", "代理启用状态： %{private}s", this.vpnStarted)
      hilog.info(0xFF00, "PipTag", "画中画启用状态： %{private}s", this.uiConfig.backgroundPiPModel)
    } else {
      PipManager.getInstance().setAutoStart(false)
    }
  }

}

