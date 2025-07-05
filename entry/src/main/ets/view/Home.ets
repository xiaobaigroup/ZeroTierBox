import { ButtonBuilder } from "../components/Button";
import { Nothing } from "../components/Nothing";
import { Network } from "../common/entities/Network";
import { ProxyCard } from "./ProxyCard";
import { theListItem } from "../components/ListItem";
import { isEnd } from "../common/utils/GetEndInfo";
import { NetworkDetail } from "./NetworkDetail";
import { EditNetwork } from "./EditNetwork";
import { HomePageMoreMenuData } from "../common/model/HomeMoreMenu";
import { HomePageMoreMenu } from "../common/entities/HomePageMoreMenu";
import { promptAction, SymbolGlyphModifier } from "@kit.ArkUI";
import { MoonNode } from "./MoonNode";
import { EditMoon } from "./EditMoon";
import { UIConfig } from "../entryability/AppState";
import { NodeList } from "./NodeList";
import { emitter } from "@kit.BasicServicesKit";
import { EventIds } from "../common/EventConstants";
import { Settings } from "./Settings";
import ZeroTierViewModel from "../service/ZeroTierViewModel";
import { Xb_GetResourceString, Xb_Studio } from "xb_components";
import TopBuilder from "../components/TopBuilder";
import { UserAgreementPage } from "./UserPrivacy";
import { animationStyle } from "xb_components/src/main/ets/components/Animation";


@Component
export struct Home {

  @State IP: string = ''
  @Consume currentBp: string
  @State latency: number = 0
  @Consume isNewNet: boolean
  @Consume isNewMoon: boolean
  @Consume NetworkData: Network[]
  @Consume currentViewNetwork: Network
  @Consume showModalPage: boolean
  @State isShowXb: boolean = false
  @State isShowNetPage: boolean = false
  @State isShowNodePage: boolean = false
  @State isShowMoonPage: boolean = false
  @StorageProp('2in1') is2in1: boolean = false
  @Consume isEnableIndexForegroundBlur: boolean
  @Consume('PriUserPageStack') PageInfos: NavPathStack
  @Consume('netPageStack') netPageStack: NavPathStack
  @Consume('moonPageStack') moonPageStack: NavPathStack
  @StorageLink('uiConfig') uiConfig: UIConfig = new UIConfig()
  // 应用窗口的宽度
  @StorageProp('windowWidth') windowWidth: number = 0
  // 应用窗口的高度
  @StorageProp('windowHeight') windowHeight: number = 0
  // 摄像头避让宽度
  @StorageProp('leftAvoidWidth') leftAvoidWidth: number = 0


  async aboutToAppear(): Promise<void> {
    emitter.on({eventId: EventIds.CloseModel},()=>{
      this.showModalPage = false
    })
  }

  build() {
    Column({space: 10}) {
      // 标题栏
      Row({space: 10}) {
        Text($r('app.string.EntryAbility_label'))
          .fontSize($r('app.float.home_title_font_size'))
          .fontWeight(FontWeight.Bold)
        Blank()
        if (this.uiConfig.currentViewContent !== 'node') {
          ButtonBuilder({
            icons: $r('sys.symbol.plus'),
            onCheck: () => {
              if (this.uiConfig.currentViewContent == 'net') {
                this.isNewNet = true
                this.showModalPage = true
              } else if (this.uiConfig.currentViewContent == 'moon' && this.currentBp !== 'sm' && this.currentBp !== 'xs') {
                this.isNewMoon = true
                this.showModalPage = true
              } else {
                this.isNewNet = true
                this.showModalPage = true
              }
            }
          })
        }
        Column() {
          ButtonBuilder({
            icons: $r('sys.symbol.dot_grid_2x2')
          })
        }.bindMenu(this.MoreMenu())
        .hitTestBehavior(HitTestMode.Block)
      }.height(56)
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .padding({left: this.leftAvoidWidth})

      // 列表栏
      Scroll() {
        GridRow({
          columns: 8,
          gutter: { x: 10, y: 12 },
          breakpoints: { value: ["320vp", "600vp", "1000vp"],
            reference: BreakpointsReference.WindowSize },
          direction: GridRowDirection.Row
        })
        {
          // 信息
          GridCol({
            span: { xs: 8, sm: 8, md: 4, lg: 4 }
          })
          {
            Column({space: 12}) {
              ProxyCard({
                latency: this.latency
              })
                .clickEffect(animationStyle.isClick())
              // 网络列表
              if (this.NetworkData.length === 0) {
                Nothing({ name: $r('app.string.network') })
              } else {
                List() {
                  ForEach(this.NetworkData, (item: Network, index: number) => {
                    ListItem() {
                      Column() {
                        theListItem({
                          title: item.networkName,
                          subtitle: `${Xb_GetResourceString($r('app.string.network'), this)}ID：${item.networkId}`,
                          theId: item.networkId,
                          theRadioGroup: 'Network',
                          isRowClick: true,
                          onClickCheck: () => {
                            if (this.currentBp == 'xs' || this.currentBp == 'sm' && this.currentViewNetwork?.networkId == item.networkId) {
                              this.isNewNet = false
                              this.isShowNodePage = false
                              this.isShowMoonPage = false
                              this.isShowNetPage = true
                              this.showModalPage = true
                            } else {
                              this.currentViewNetwork = item
                              ZeroTierViewModel.active(item)
                            }
                          }
                        })
                        if (!isEnd(this.NetworkData.length, index)) {
                          Row()
                            .height(0.5).backgroundColor($r('app.color.divider')).width('93%')
                        }
                      }.backgroundColor($r('app.color.container_background'))
                      .borderRadius({
                        topLeft: index === 0 ? 20 : 0,
                        topRight: index === 0 ? 20 : 0,
                        bottomLeft: index === this.NetworkData.length - 1 ? 20 : 0,
                        bottomRight: index === this.NetworkData.length - 1 ? 20 : 0
                      })
                    }
                  })
                }
                .contentEndOffset(61)
                .scrollBar(BarState.Off)
                .height(53 * this.NetworkData.length + 61)
                .enableScrollInteraction(this.windowHeight > 450)
              }

            }
          }.height('100%')
          if (this.currentBp == 'md' || this.currentBp == 'lg') {
            // 详情 & 编辑
            GridCol({
              span: { xs: 0,  sm: 0, md: 4, lg: 4 },
            })
            {
              if (this.uiConfig.currentViewContent == 'net') {
                if(this.currentViewNetwork){
                  NetworkDetail()
                }
              } else if (this.uiConfig.currentViewContent == 'moon') {
                // Moon节点
                MoonNode()
              } else if (this.uiConfig.currentViewContent == 'node') {
                // 节点列表
                NodeList()
              } else if (this.uiConfig.currentViewContent == 'xb') {
                // 小白工坊
                Column() {
                  Xb_Studio({
                    route: undefined,
                    showTopTitle: false,
                    PageBackgroundColor: Color.Transparent
                  })
                }.width('100%')
                .height('100%')
                .borderRadius(20)
                .padding({ top: 12 })
                .backgroundColor($r('app.color.start_window_background'))
              } else {
                // 设置
                Settings({ isNavBar: true })
              }
            }
          }
        }
        .onBreakpointChange((breakpoint) => {
          // 确定当前断点
          this.currentBp = breakpoint
        })
      }
      .layoutWeight(1)
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
      .enableScrollInteraction(this.windowHeight <= 450)

    }.width('100%')
    .padding({left: 14, right: 14})
    .justifyContent(FlexAlign.Start)
    .bindSheet($$this.showModalPage, this.showNetModalPage(), {
      detents: [SheetSize.LARGE],
      dragBar: false,
      backgroundColor: $r('app.color.background'),
      keyboardAvoidMode: SheetKeyboardAvoidMode.RESIZE_ONLY,
      scrollSizeMode: ScrollSizeMode.CONTINUOUS,
      preferType: SheetType.CENTER,
      onWillDismiss: () => {
        this.isEnableIndexForegroundBlur = false
        this.showModalPage = false
        this.isNewNet = false
        this.isNewMoon = false
        this.isShowNetPage = false
        this.isShowNodePage = false
        this.isShowMoonPage = false
        this.isShowXb = false
        this.netPageStack.clear()
        this.moonPageStack.clear()
      },
      onWillAppear: () => {
        // 重置页面栈
        this.netPageStack.clear()
        this.moonPageStack.clear()
      },
      onDisappear: () => {
        // 重置用户协议页面栈
        this.PageInfos.clear()
      },
      onWillSpringBackWhenDismiss: () => {} // 此处置空来防止模态页注册onWillDismiss后关闭时的反弹抽搐
    })
  }

  @Builder
  MoreMenu() {
    Menu() {
      ForEach(HomePageMoreMenuData(), (item: HomePageMoreMenu, index: number) => {
        MenuItem({
          symbolStartIcon: new SymbolGlyphModifier(item.icon),
          content: item.title,
          symbolEndIcon: this.uiConfig.currentViewContent == item.name ? new SymbolGlyphModifier($r('sys.symbol.checkmark')) : undefined ,
        })
          .onClick(() => {
            if (index == 3) {
              // 设置
              this.uiConfig.currentViewContent = 'settings'
              console.log(`MoreMenu index: ${index} 当前显示内容：${this.uiConfig.currentViewContent}`)
              if (this.currentBp == 'xs' || this.currentBp == 'sm') {
                this.showModalPage = true
              }
            } else if (index == 2) {
              // Moon
              this.uiConfig.currentViewContent = 'moon'
              console.log(`MoreMenu index: ${index} 当前显示内容：${this.uiConfig.currentViewContent}`)
              if (this.currentBp == 'xs' || this.currentBp == 'sm') {
                this.isShowMoonPage = true
                this.showModalPage = true
              }
            } else if (index == 1) {
              if (this.uiConfig.currentViewContent == 'net') {
                promptAction.showToast({ message: $r('app.string.network_page_tips') })
              }
              // 网络信息
              this.uiConfig.currentViewContent = 'net'
              console.log(`MoreMenu index: ${index} 当前显示内容：${this.uiConfig.currentViewContent}`)
            } else if (index == 0) {
              this.uiConfig.currentViewContent = 'node'
              console.log(`MoreMenu index: ${index} 当前显示内容：${this.uiConfig.currentViewContent}`)
              // 节点列表
              if (this.currentBp == 'xs' || this.currentBp == 'sm') {
                this.isShowNodePage = true
                this.showModalPage = true
              }
            } else if (index == 4) {
              // 小白工坊
              this.uiConfig.currentViewContent = 'xb'
              console.log(`MoreMenu index: ${index} 当前显示内容：${this.uiConfig.currentViewContent}`)
              if (this.currentBp == 'xs' || this.currentBp == 'sm') {
                this.isShowXb = true
                this.showModalPage = true
              }
            }
          })
      })
    }
  }

  @Builder
  showNetModalPage() {
    if (this.isNewNet) {
      // 添加网络
      Column() {
        EditNetwork()
      }.width('100%')
      .padding({ left: 16, right: 16})
    } else if (this.isNewMoon) {
      // 添加Moon节点
      Column() {
        EditMoon()
      }.width('100%')
      .padding({ left: 16, right: 16})
    } else if (this.isShowNetPage) {
      // 网络信息
      NetworkDetail({
        isNavBar: false
      })
    } else if (this.isShowMoonPage) {
      // Moon节点
      MoonNode({
        isNavBar: false
      })
    } else if (this.isShowNodePage) {
      // Node列表
      NodeList({
        isNavBar: false
      })
    } else if (this.isShowXb) {
      // 小白工坊
      Column() {
        TopBuilder({
          title: '',
          showBackButton: false,
          isNavBar: false,
        })
          .margin({ left: 16})
        Xb_Studio({
          route: undefined,
          showTopTitle: false,
          PageBackgroundColor: $r('app.color.background')
        })
      }
    } else if (this.uiConfig.currentViewContent == 'user') {
      UserAgreementPage()
    } else {
      // 设置
      Settings({
        isNavBar: false
      })
    }
  }

}