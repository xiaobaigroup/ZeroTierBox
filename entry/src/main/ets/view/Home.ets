import { BottonBuilder } from "../components/Button";
import { Nothing } from "../components/Nothing";
import { Network } from "../common/entities/Network";
import { ProxyCard } from "../components/ProxyCard";
import { theListItem } from "../components/ListItem";
import { isEnd } from "../common/utils/GetEndInfo";
import { hilog } from "@kit.PerformanceAnalysisKit";


@Component
export struct Home {

  @State IP: string = ''
  @State latency: number = 0
  @Consume NetworkData: Network[]
  @State currentCheck: number = 0

  build() {
    Column({space: 10}) {
      // 标题栏
      Row({space: 10}) {
        Text($r('app.string.EntryAbility_label'))
          .fontSize($r('app.float.home_title_font_size'))
          .fontWeight(FontWeight.Bold)
        Blank()
        BottonBuilder({icons: $r('sys.symbol.plus')})
        BottonBuilder({icons: $r('sys.symbol.dot_grid_2x2')})
      }.width('100%')
      // 列表栏
      if (this.NetworkData.length === 0) {
        Nothing({ name: $r('app.string.network') })
      } else {
        ProxyCard({
          name: this.NetworkData[this.currentCheck].name,
          ip: this.IP,
          latency: this.latency
        })
        List() {
          ForEach(this.NetworkData, (item: Network, index: number) => {
            ListItem() {
             Column() {
               theListItem({
                 title: item.name,
                 subtitle: `网络ID：${item.id}`,
                 index: index,
                 currentCheck: this.currentCheck
               })
               if (!isEnd(this.NetworkData.length, index)) {
                 Row().height(0.5).backgroundColor($r('app.color.divider')).width('93%')
               }
             }
            }.onClick(() => {
              this.currentCheck = index
              // TODO 网络切换功能实现

            })
          })
        }
        .borderRadius(20)
        .backgroundColor($r('app.color.container_background'))

      }
    }.width('100%').height('100%')
    .padding({left: 14, right: 14})

  }
}