import { netNavInfo } from "../common/entities/NavInfo"
import { Network, nullNetwork } from "../common/entities/Network"
import { ColumnCustomDialog } from "../components/CustomDialog"
import { theListItem } from "../components/ListItem"
import TopBuilder from "../components/TopBuilder"
import { PromptAction } from "@kit.ArkUI"
import { BusinessError, emitter } from "@kit.BasicServicesKit"
import ZeroTierViewModel from "../service/ZeroTierViewModel"
import { EventIds } from "../common/EventConstants"
import { getResourceString } from "../common/utils/ResourceStringUtil"
import { DnsServer } from "../model/DnsServer"


// 系统路由
@Builder
export function EditNetworkPageBuilder(name: string, param: netNavInfo) {

  EditNetwork({networkInfo: param.network_info!})
}

@Component
export struct EditNetwork {
  @Consume isNewNet: boolean
  @Consume currentBp: string
  @State isNavBar: boolean = false
  @State enableSave: boolean = false
  @Consume isEnableIndexForegroundBlur: boolean
  @Consume('netPageStack') netPageStack: NavPathStack
  @State @Watch('onInfoChange') networkInfo: Network = nullNetwork()
  @State @Watch('onInfoChange') dnsModel: number = 0
  @State dnsV4: DnsServer[] = []
  @State dnsV6: DnsServer[] = []
  aboutToAppear(): void {
    if(this.isNewNet){
      this.networkInfo = nullNetwork()
    }
    this.dnsV4 = this.networkInfo.networkConfig.dnsServers.filter((d) => d.type == 1)
    this.dnsV6 = this.networkInfo.networkConfig.dnsServers.filter((d) => d.type == 2)
    this.dnsModel = this.networkInfo.networkConfig.dnsMode
  }
  build() {
    NavDestination() {
      TopBuilder({
        title: this.isNewNet ? $r('app.string.join_network') : $r('app.string.edit_network'),
        isNavBar: this.isNavBar,
        showBackButton: !this.isNewNet,
        onBack: () => {
          this.netPageStack.pop(false)
        },
        showSaveButton: true,
        enableSave: this.enableSave,
        onSave: () => {
            this.SaveDialogController.open()
        }
      })
      List({space: 7}) {
        ListItem() { Text($r('app.string.network_id')) }
        ListItem() {
          TextInput({text: $$this.networkInfo.networkId , placeholder: `${getResourceString($r('app.string.input'), this)}${getResourceString($r('app.string.network_id'), this)}`})
        }
        ListItem() {
          Column() {
            theListItem({
              title: $r('app.string.default_route'),
              subtitle: $r('app.string.default_route_subtitle'),
              isToggle: true,
              isOn: this.networkInfo.networkConfig.routeViaZeroTier,
              onToggleChange: (isOn) => {
                this.networkInfo.networkConfig.routeViaZeroTier = isOn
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
              { t: $r('app.string.network_dns_mode_no_dns'), v: 0 },
              { t: $r('app.string.network_dns_tab_title'), v: 1 },
              { t: $r('app.string.network_dns_mode_custom_dns'), v: 2 }
            ], (n: [string], i: number) => {
              Button(n["t"], { buttonStyle: ButtonStyleMode.TEXTUAL, stateEffect: false })
                .height(36)
                .width('90%')
                .borderRadius(18)
                .stateEffect(false)
                .fontSize(this.currentBp == 'xs' || this.currentBp == 'sm' ? 14 : 16)
                .fontWeight(this.dnsModel== n["v"] ? FontWeight.Bold : FontWeight.Medium)
                .fontColor(this.dnsModel == n["v"] ? $r('sys.color.font_primary') : $r('sys.color.font_secondary'))
                .backgroundColor(this.dnsModel == n["v"] ? $r('app.color.bar_background') : $r('app.color.back'))
                .onClick(() => {
                  animateTo({
                    duration: 300,
                    iterations: 1,
                    playMode: PlayMode.Normal,
                    curve:Curve.Friction,
                  }, () => {
                    this.dnsModel = n["v"]
                    this.networkInfo.networkConfig.dnsMode = n["v"]
                    if(n["v"] == 2){
                      this.networkInfo.networkConfig.useCustomDNS = true
                    }else{
                      this.networkInfo.networkConfig.useCustomDNS = false
                    }
                  })
                })
            })
          }.height(40)
          .borderRadius(20)
          .padding({left: 2, right: 2})
          .backgroundColor($r('app.color.back'))
        }
        // DNS地址
        if (this.dnsModel == 2) {
          ListItem() {
            Column({space: 7}) {
              Text('IPv4 DNS')
              ForEach(this.dnsV4,(dns: DnsServer)=>{
                TextInput({text: dns.nameserver, placeholder: `${getResourceString($r('app.string.input_network_ipv4'), this)}...`}).onChange((v)=>{
                    dns.nameserver = v
                })
              })
              Text('IPv6 DNS')
              ForEach(this.dnsV6,(dns: DnsServer)=>{
                TextInput({text: dns.nameserver, placeholder: `${getResourceString($r('app.string.input_network_ipv6'), this)}...`}).onChange((v)=>{
                  dns.nameserver = v
                })
              })
            }
            .alignItems(HorizontalAlign.Start)
          }
        }else{
          ListItem() {
            if(this.dnsModel == 0){
              Text($r('app.string.no_dns_text'))
            }else{
              Text($r('app.string.network_dns_text'))
            }
          }
        }
        if (!this.isNewNet) {
          // 删除此网络
          ListItem() {
            theListItem({
              title: $r('app.string.delete_network'),
              isSkip: true,
              titleColor: Color.Red,
              isRowClick: true,
              onClickCheck: () => {
                this.deleteCurrent()
              }
            })
          }.borderRadius(20)
          .width('100%').height(56)
          .backgroundColor($r('app.color.container_background'))
        }
      }
      .width('100%')
      .layoutWeight(1)
      .contentEndOffset(56)
      .scrollBar(BarState.Off)
      .alignListItem(ListItemAlign.Start)
    }
    .hideToolBar(true)
    .hideTitleBar(true)
    .backgroundColor($r('app.color.background'))
    .onReady(async (ctx: NavDestinationContext) => {
      // 接收信息
      if (!this.isNewNet) {
        try {
          const params: netNavInfo = ctx?.pathInfo?.param as netNavInfo
          this.isNavBar = params.isNavbar
          this.networkInfo = params.network_info as Network
          console.log('EditNetwork 编辑网络页接收的params：', JSON.stringify(params))
        } catch (e) {
          console.log(`EditNetwork Navigate onReady catch exception: ${JSON.stringify(e)}`)
        }
      }
    })
    .onBackPressed(() => {
      this.netPageStack.pop(false)
      return true
    })
  }

  deleteCurrent() {
    let uiContext = this.getUIContext();
    let promptAction: PromptAction = uiContext.getPromptAction();
    try {
      promptAction.showDialog({
        title: $r('app.string.delete_network_'),
        buttons: [
          {
            text: $r('app.string.delete'),
            color: '#ffff0000'
          },
          {
            text: $r('app.string.cancel'),
            color: $r('app.color.button_icon')
          }
        ]
      }, (err, data) => {
        if (err) {
          console.error('EditMoon #onClickCheck showDialog err: ' + err);
          return;
        }
        if (data.index == 0) {
          // 删除
          this.onDelete()
        } else {
          // 取消
        }
        console.info('EditMoon #onClickCheck showDialog success callback, click button: ' + data.index);
      })
    } catch (error) {
      let message = (error as BusinessError).message
      let code = (error as BusinessError).code
      console.error(`EditMoon #onClickCheck showActionMenu args error code is ${code}, message is ${message}`)
    }
  }

  onInfoChange() {
    if(this.networkInfo.networkId != ""){
      this.enableSave = true
      console.log('EditNetwork#onInfoChange 是否编辑网络：', this.enableSave)
    }

  }

  /**保存网络*/
  async onAccept() {
    await ZeroTierViewModel.addOrUpdateNetwork(this.networkInfo)
    emitter.emit({eventId: EventIds.FetchNetworks })
    emitter.emit({eventId: EventIds.CloseModel})
  }
  /**取消保存网络*/
  onCancel() {

  }
  /**删除网络*/
  async onDelete() {
    await ZeroTierViewModel.delNetwork(this.networkInfo)
    emitter.emit({eventId: EventIds.FetchNetworks })
    emitter.emit({eventId: EventIds.CloseModel})
  }

  SaveDialogController: CustomDialogController = new CustomDialogController({
    builder: ColumnCustomDialog({
      isNew: this.isNewNet,
      theDialogTitle: $r('app.string.save_current_network'),
      confirm: ()=> { this.onAccept() },
      cancel: ()=> { this.onCancel() },
      delete: () => { this.onDelete() }
    }),
    onWillDismiss: (dismissDialogAction: DismissDialogAction) => {
      // 1、PRESS_BACK    点击三键back、左滑/右滑、键盘ESC。
      // 2、TOUCH_OUTSIDE    点击遮障层时
      // 3、CLOSE_BUTTON    点击关闭按钮
      if (dismissDialogAction.reason === DismissReason.TOUCH_OUTSIDE) {
        // 点击遮蔽层不响应，防误触
      } else {
        // 完成任务后主动通过dismiss主动关闭对话框
        dismissDialogAction.dismiss()
        // 关闭背景模糊
        this.isEnableIndexForegroundBlur = false
      }
    },
  })

}