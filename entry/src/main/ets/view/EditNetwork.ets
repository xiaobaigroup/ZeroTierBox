import { netNavInfo } from "../common/entities/NavInfo"
import { Network, nullNetwork } from "../common/entities/Network"
import { theListItem } from "../components/ListItem"
import TopBuilder from "../components/TopBuilder"


// 系统路由
@Builder
export function EditNetworkPageBuilder(name: string, param: Object) {
  EditNetwork()
}

@Component
export struct EditNetwork {

  @State netID: string = ''
  @Consume currentBp: string
  @State isZTOn: boolean = false
  @State isNavBar: boolean = false
  @State isNewNet: boolean = false
  @State networkInfo: Network = nullNetwork
  @State lastNetworkInfo: Network = nullNetwork
  @Consume('netPageStack') netPageStack: NavPathStack

  build() {
    NavDestination() {
      TopBuilder({
        title: this.isNewNet ? '加入网络' : '编辑网络',
        isNavBar: false,
        onBack: () => {
          this.netPageStack.pop(false)
        }
      })
      List({space: 7}) {
        ListItem() { Text('网络ID') }
        ListItem() {
          TextInput({text: $$this.netID, placeholder: '请输入网络ID'})
        }
        ListItem() {
          Column() {
            theListItem({
              title: '通过ZeroTier路由所有流量',
              subtitle: '需要对网络进行额外配置',
              isToggle: true,
              isOn: this.isZTOn,
              onToggleChange: (isOn) => {
                this.isZTOn = isOn
              }
            })
          }.borderRadius(20)
          .width('100%').height(56)
          .backgroundColor($r('app.color.container_background'))
        }
        ListItem() { Text('DNS') }
        ListItem() {
          Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Center, justifyContent: FlexAlign.SpaceAround }) {
            ForEach([
              { t: '无DNS', v: 'not' },
              { t: '网络DNS', v: 'net' },
              { t: '自定义DNS', v: 'custom' }
            ], (n: [Resource, number], i: number) => {
              Button(n["t"], { buttonStyle: ButtonStyleMode.TEXTUAL, stateEffect: false })
                .height(36)
                .width('90%')
                .borderRadius(18)
                .stateEffect(false)
                .fontSize(this.currentBp == 'xs' || this.currentBp == 'sm' ? 14 : 16)
                .fontWeight(this.networkInfo.dns == n["v"] ? FontWeight.Bold : FontWeight.Medium)
                .fontColor(this.networkInfo.dns == n["v"] ? $r('sys.color.font_primary') : $r('sys.color.font_secondary'))
                .backgroundColor(this.networkInfo.dns == n["v"] ? $r('app.color.container_background') : $r('app.color.back'))
                .onClick(() => {
                  animateTo({
                    duration: 300,
                    iterations: 1,
                    playMode: PlayMode.Normal,
                    curve:Curve.Friction,
                  }, () => {
                    this.networkInfo.dns = n["v"]
                  })
                })
            })
          }.height(40)
          .borderRadius(20)
          .padding({left: 2, right: 2})
          .backgroundColor($r('app.color.back'))
        }
        // DNS地址
        if (this.networkInfo.dns == 'custom') {
          ListItem() {
            Column({space: 7}) {
              Text('IPv4 DNS')
              TextInput({text: $$this.netID, placeholder: '请输入网络IPv4地址...'})
              TextInput({text: $$this.netID, placeholder: '请输入网络IPv4地址...'})
              Text('IPv6 DNS')
              TextInput({text: $$this.netID, placeholder: '请输入网络IPv6地址...'})
              TextInput({text: $$this.netID, placeholder: '请输入网络IPv6地址...'})
            }
            .alignItems(HorizontalAlign.Start)
          }
        }
      }
      .width('100%')
      .height(441.29)
      .contentEndOffset(56)
      .scrollBar(BarState.Off)
      .padding({left: 8, right: 8})
      .alignListItem(ListItemAlign.Start)
    }
    .hideToolBar(true)
    .hideTitleBar(true)
    .backgroundColor($r('app.color.background'))
    .onReady(async (ctx: NavDestinationContext) => {
      // 接收信息
      try {
        const params: netNavInfo = ctx?.pathInfo?.param as netNavInfo
        this.isNavBar = params.isNavbar
        this.networkInfo = params.network_info as Network
        this.netID = this.networkInfo.id as string
        this.isZTOn = this.networkInfo.enable_route
        this.lastNetworkInfo = this.networkInfo
        console.log('EditNetwork 编辑网络页接收的params：', JSON.stringify(params))
      } catch (e) {
        console.log(`EditNetwork Navigate onReady catch exception: ${JSON.stringify(e)}`)
      }
    })
  }
}