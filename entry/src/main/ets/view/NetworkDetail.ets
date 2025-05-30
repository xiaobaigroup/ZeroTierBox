import { netNavInfo } from "../common/entities/NavInfo"
import { Network, NetworkDetails } from "../common/entities/Network"
import { ConvertInfo } from "../common/utils/ConvertNetworkDetails"
import { theListItem } from "../components/ListItem"
import TopBuilder from "../components/TopBuilder"
import ZeroTierViewModel from "../service/ZeroTierViewModel"

@Component
export struct NetworkDetail {
  @State isNavBar: boolean = true
  @Consume @Watch('onNetworkChange') currentViewNetwork: Network
  @State networkDetail: NetworkDetails[] = []
  @Consume('netPageStack') netPageStack: NavPathStack
  // 应用窗口的高度
  @StorageProp('windowHeight') windowHeight: number = 0
  async aboutToAppear(): Promise<void> {
    this.onNetworkChange()
  }
  async onNetworkChange(){
    let network = await ZeroTierViewModel.getNetworkConfig(this.currentViewNetwork)
    this.networkDetail = await ConvertInfo(this.currentViewNetwork, network, getContext(this))
  }
  build() {
    Navigation(this.netPageStack) {
      TopBuilder({
        title: $r('app.string.network_detail'),
        isNavBar: this.isNavBar,
        showBackButton: false
      })
      Scroll() {
        Column() {
          // 表头
          Text($r('app.string.info'))
            .margin({ bottom: 7})
          ForEach(this.networkDetail, (item: NetworkDetails, index: number) => {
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
          })

          Text($r('app.string.operation'))
            .margin({top: 7, bottom: 7})

          // 功能行
          Row() {
            // 编辑
            theListItem({
              title: $r('app.string.edit_network'),
              isSkip: true,
              isRowClick: true,
              onClickCheck: () => {
                this.pushToEdit()
              }
            })
          }.borderRadius(20)
          .margin({ bottom: 7})
          .backgroundColor($r('app.color.container_background'))
          // Row() {
          //   // 删除
          //   theListItem({
          //     title: '删除此网络',
          //     isSkip: true,
          //     titleColor: Color.Red,
          //     isRowClick: true,
          //     onClickCheck: () => {
          //
          //     }
          //   })
          // }.borderRadius(20)
          // .backgroundColor($r('app.color.container_background'))
          // .hitTestBehavior(HitTestMode.Block)
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Start)
      }.layoutWeight(1)
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
    }
    .hideToolBar(true)
    .hideTitleBar(true)
    .mode(NavigationMode.Stack)
    .margin({left: this.isNavBar ? 0 : 16, right: this.isNavBar ? 0 : 16})
  }

  pushToEdit() {
    const params: netNavInfo = {
      isNavbar: this.isNavBar,
      network_info: this.currentViewNetwork
    }
    console.log('EditNetwork 编辑网络页将要接收的params：', JSON.stringify(params))
    this.netPageStack.pushPathByName('EditNetworkPage', params, false)
  }

}






