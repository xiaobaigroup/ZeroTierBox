import { Moon, nullMoon } from "../common/entities/Moon"
import { netNavInfo } from "../common/entities/NavInfo"
import { Node } from "../common/entities/Node"
import { theListItem } from "../components/ListItem"
import TopBuilder from "../components/TopBuilder"

@Component
export struct NodeList {

  @State NodeList: Node[] = [
    {
      address: '地址',
      type: 'root',
      client_version: '1.2.33',
      delay: 36,
      comm_path: 'xxxx'
    },
  ]
  @State isNavBar: boolean = true
  // 应用窗口的高度
  @StorageProp('windowHeight') windowHeight: number = 0

  build() {
    Column() {
      TopBuilder({
        title: 'Moon节点',
        isNavBar: this.isNavBar,
        showBackButton: false,
      })
      List({space: 7}) {
        ForEach(this.NodeList, (item: Node) => {
          ListItem() {
            theListItem({
              title: item.address,
              subtitle: `配置文件：${item.type == 'root' ? '根服务器' : 'Moon中转'}`,
              subtitle1: item.client_version,
              subtitle2: `${item.delay}ms`,
              subtitle3: item.comm_path
            })
          }.borderRadius(20)
          .backgroundColor($r('app.color.container_background'))
        }, (item: Node) => `${item.address}${Date.now()}`)
      }
      .margin({top: 5})
      .contentEndOffset(56)
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
    }
    .margin({left: this.isNavBar ? 0 : 16, right: this.isNavBar ? 0 : 16})
  }


}