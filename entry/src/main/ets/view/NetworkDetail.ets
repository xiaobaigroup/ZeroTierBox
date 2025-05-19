import { netNavInfo } from "../common/entities/NavInfo"
import { Network, NetworkDetails } from "../common/entities/Network"
import { theListItem } from "../components/ListItem"
import TopBuilder from "../components/TopBuilder"

@Component
export struct NetworkDetail {

  @State isNavBar: boolean = true
  @Consume currentViewNetwork: Network
  @Prop networkDetail: NetworkDetails[]
  @Consume('netPageStack') netPageStack: NavPathStack

  build() {
    Navigation(this.netPageStack) {
      TopBuilder({
        title: '网络详情',
        isNavBar: this.isNavBar,
        showBackButton: false
      })
      List() {
        ListItem() {
          // 表头
          Text('信息')
            .margin({ bottom: 7})
        }
        ForEach(this.networkDetail, (item: NetworkDetails, index: number) => {
          ListItem() {
            Column() {
              // 列表行
              theListItem({
                title: item.title,
                tips: item.value.toString()
              })
              if (index != 1 && index < this.networkDetail.length - 1) {
                Row().height(0.5).backgroundColor($r('app.color.divider')).width('93%')
              }
            }.backgroundColor($r('app.color.container_background'))
            .margin({ bottom: index == 1 ? 5 : 0})
            .borderRadius({
              topLeft: index == 0 || index == 2  ? 20 : 0,
              topRight: index == 0 || index == 2  ? 20 : 0,
              bottomLeft: index == this.networkDetail.length - 1 || index == 1 ? 20 : 0,
              bottomRight: index == this.networkDetail.length - 1 || index == 1 ? 20 : 0
            })
          }
        })

        ListItem() {
          Text('信息')
            .margin({top: 7, bottom: 7})
        }

        // 功能行
        ListItem() {
          // 编辑
          theListItem({
            title: '编辑此网络',
            isSkip: true,
          })
        }.borderRadius(20)
        .margin({ bottom: 7})
        .backgroundColor($r('app.color.container_background'))
        .onClick(() => {
          const params: netNavInfo = {
            isNavbar: false,
            network_info: this.currentViewNetwork
          }
          this.netPageStack.pushPathByName('EditNetworkPage', params, false)
        })
        ListItem() {
          // 删除
          theListItem({
            title: '删除此网络',
            isSkip: true,
            titleColor: Color.Red
          })
        }.borderRadius(20)
        .backgroundColor($r('app.color.container_background'))
      }
      .contentEndOffset(110)
      .scrollBar(BarState.Off)
    }
    .hideToolBar(true)
    .hideTitleBar(true)
    .mode(NavigationMode.Stack)
    .margin({left: this.isNavBar ? 0 : 16, right: this.isNavBar ? 0 : 16})
  }
}






