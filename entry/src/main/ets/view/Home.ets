import { ButtonBuilder } from "../components/Button";
import { Nothing } from "../components/Nothing";
import { Network } from "../common/entities/Network";
import { ProxyCard } from "./ProxyCard";
import { theListItem } from "../components/ListItem";
import { isEnd } from "../common/utils/GetEndInfo";
import { hilog } from "@kit.PerformanceAnalysisKit";
import { NetworkDetail } from "./NetworkDetail";
import { ConvertInfo } from "../common/utils/ConvertNetworkDetails";


@Component
export struct Home {

  @State IP: string = ''
  @Consume currentBp: string
  @State latency: number = 0
  @Consume NetworkData: Network[]
  @Consume currentViewNetwork: Network
  @Consume currentRadioNetwork: Network
  @State showNetworkDetail: boolean = false
  @Consume isEnableIndexForegroundBlur: boolean

  aboutToAppear(): void {
    // 临时赋值
    this.currentRadioNetwork = this.NetworkData[0]
    this.currentViewNetwork = this.NetworkData[0]
  }

  build() {
    Column({space: 10}) {
      // 标题栏
      Row({space: 10}) {
        Text($r('app.string.EntryAbility_label'))
          .fontSize($r('app.float.home_title_font_size'))
          .fontWeight(FontWeight.Bold)
        Blank()
        ButtonBuilder({icons: $r('sys.symbol.plus')})
        ButtonBuilder({icons: $r('sys.symbol.dot_grid_2x2')})
      }.height(56)
      .width('100%')
      .alignItems(VerticalAlign.Center)
      // 列表栏
      if (this.NetworkData.length === 0) {
        Nothing({ name: $r('app.string.network') })
      } else {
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
              // 代理信息
              ProxyCard({
                latency: this.latency
              })
              // 网络列表
              List() {
                ForEach(this.NetworkData, (item: Network, index: number) => {
                  ListItem() {
                    Column() {
                      theListItem({
                        title: item.name,
                        subtitle: `网络ID：${item.id}`,
                        theId: item.id,
                        onRadioChange: (isChecked) => {
                          console.log(`Home #ListItem#onCheckChange 已变化：${isChecked}`)
                          if (isChecked) {
                            console.log(`Home #ListItem#onCheckChange 已选中：${isChecked}`)
                            this.currentRadioNetwork = item
                            // TODO 网络切换功能实现

                          }
                        },
                        onClickCheck: () => {
                          this.currentViewNetwork = item
                          if (this.currentBp == 'xs' || this.currentBp == 'sm') {
                            this.showNetworkDetail = true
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
            }
          }
          // 详情 & 编辑
          GridCol({
            span: { xs: 0,  sm: 0, md: 4, lg: 4 },
          })
          {
            if (this.currentBp == 'md' || this.currentBp == 'lg') {
              // 网络详情
              NetworkDetail({
                networkDetail: ConvertInfo(this.currentViewNetwork)
              })
            }
          }
        }
        .onBreakpointChange((breakpoint) => {
          // 确定当前断点
          this.currentBp = breakpoint
        })
      }
    }.width('100%').height('100%')
    .padding({left: 14, right: 14})
    .bindSheet($$this.showNetworkDetail, this.NetworkDetailSheet(), {
      detents: [SheetSize.LARGE],
      dragBar: false,
      backgroundColor: $r('app.color.background'),
      keyboardAvoidMode: SheetKeyboardAvoidMode.RESIZE_ONLY,
      scrollSizeMode: ScrollSizeMode.CONTINUOUS,
      preferType: SheetType.CENTER,
      onWillDismiss: () => {
        this.showNetworkDetail = false
        this.isEnableIndexForegroundBlur = false

      }
    })
  }

  @Builder
  NetworkDetailSheet() {
    NetworkDetail({
      isNavBar: false,
      networkDetail: ConvertInfo(this.currentViewNetwork)
    })
  }

}