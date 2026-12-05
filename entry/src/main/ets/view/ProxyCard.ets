import { Xb_BackgroundLocateService } from "xb_components"
import { Network, nullNetwork } from "../common/entities/Network"
import { getColorForLatency } from "../common/utils/GetLatencyColor"
import { IpAddress } from "../sdk/VirtualNetworkDNS"
import ZeroTierViewModel from "../service/ZeroTierViewModel"

@Component
export struct ProxyCard {
  @State latency: number = 0
  @Consume vpnStarted: boolean
  @State vpnStarting: boolean = false
  @Consume @Watch("NetworkChange") currentViewNetwork: Network
  @State startNetwork: Network = nullNetwork()
  @Consume('icon_emphasize') icon_emphasize: ResourceColor

  NetworkChange(){
      if(ZeroTierViewModel.currentNetwork == null){
        this.startNetwork = this.currentViewNetwork
      }else{
        this.startNetwork = ZeroTierViewModel.currentNetwork
      }
  }

  build() {
    Column() {
      Row() {
        // 名称-内网IP
        Column() {
          Text(this.startNetwork?.networkName)
            .maxLines(2)
            .fontSize($r('app.float.home_title_font_size'))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('sys.color.font_primary'))
            .textOverflow({ overflow: TextOverflow.Ellipsis})
          Text(this.startNetwork?.networkId ?? "")
            .maxLines(2)
            .fontSize($r('app.float.button_icons_font_size'))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('sys.color.font_primary'))
            .textOverflow({ overflow: TextOverflow.Ellipsis})
          ForEach(this.startNetwork?.networkConfig?.assignedAddresses ?? [], (addr: IpAddress)=>{
            Text(addr.address)
              .fontSize($r('app.float.font_secondary_size'))
              .fontColor($r('sys.color.font_secondary'))
              .maxLines(1)
          })

        }.constraintSize({ maxWidth: '70%'})
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Start)
        Blank()
        // 速度
        Column() {
          Row({space: 5}) {
            Text()
              .fontColor($r('sys.color.font_primary'))
              .textAlign(TextAlign.End)
            SymbolGlyph($r('sys.symbol.chevron_up'))
              .fontColor([$r('sys.color.font_primary')])
          }.justifyContent(FlexAlign.End)

          Row({space: 5}) {
            Text()
              .fontColor($r('sys.color.font_primary'))
              .textAlign(TextAlign.End)
            SymbolGlyph($r('sys.symbol.chevron_down'))
              .fontColor([$r('sys.color.font_primary')])
          }.justifyContent(FlexAlign.End)
        }
      }.width('100%')
      Blank()
      Row() {
        // 延迟
        Text() // `Ping ${this.latency ? this.latency + 'ms' : '--' }`
          .fontColor(getColorForLatency(this.latency ?? 0))
          .id("latency")
        Blank()
        if(this.vpnStarting){
          LoadingProgress()
            .width(96)
            .height(40)
        } else {
          // 开启按钮
          Button(!this.vpnStarted ? $r('app.string.start') : $r('app.string.stop'))
            .height(40)
            .fontColor(this.icon_emphasize)
            .fontSize(16)
            .backgroundColor($r('app.color.home_card_background'))
            .id("buttton-proxy")
            .onClick(async ()=>{
              if (!this.startNetwork)
                return;
              this.vpnStarting = true
              setTimeout(() => {
                this.vpnStarting = false
              }, 10000)
              this.vpnStarted = !this.vpnStarted
              // 注意vpnStarted已被取反所以要反着判断
              if (!this.vpnStarted) {
                await ZeroTierViewModel.stopNetwork(this.startNetwork)
                this.vpnStarting = false
                Xb_BackgroundLocateService.stop(this.getUIContext().getHostContext()!)
              } else {
                ZeroTierViewModel.startNetwork(this.startNetwork,()=>{
                  this.vpnStarting = false
                  this.startNetwork = this.startNetwork
                })
                Xb_BackgroundLocateService.start(this.getUIContext().getHostContext()!)
              }
            })
        }

      }.width('100%')
    }
    .padding(14)
    .borderRadius(20)
    .width("100%").height(210)
    .backgroundColor($r('app.color.container_background'))
  }
}