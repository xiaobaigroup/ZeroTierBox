import { Network } from "../common/entities/Network"
import { getColorForLatency } from "../common/utils/GetLatencyColor"

@Component
export struct ProxyCard {
  @State latency: number = 0
  @Consume currentRadioNetwork: Network
  @Consume('icon_emphasize') icon_emphasize: ResourceColor

  build() {
    Column() {
      Row() {
        // 名称-内网IP
        Column() {
          Text(this.currentRadioNetwork.name)
            .maxLines(2)
            .fontSize($r('app.float.home_title_font_size'))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('sys.color.font_primary'))
            .textOverflow({ overflow: TextOverflow.Ellipsis})
          Text(this.currentRadioNetwork.ip)
            .fontSize($r('app.float.font_secondary_size'))
            .fontColor($r('sys.color.font_secondary'))
            .maxLines(1)
        }.constraintSize({ maxWidth: '70%'})
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Start)
        Blank()
        // 速度
        Column() {
          Row({space: 5}) {
            Text()
              // .fontSize(this.isLandscapePhone ? 12:this.SpeedfontSize12_14_14_16.value)
              .fontColor($r('sys.color.font_primary'))
              .textAlign(TextAlign.End)
            SymbolGlyph($r('sys.symbol.chevron_up'))
              .fontColor([$r('sys.color.font_primary')])
          }.justifyContent(FlexAlign.End)

          Row({space: 5}) {
            Text()
              // .fontSize(this.isLandscapePhone ? 12:this.SpeedfontSize12_14_14_16.value)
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
        Text(`Ping ${this.latency ? this.latency + 'ms' : '--' }`)
          .fontColor(getColorForLatency(this.latency ?? 0))
          .id("latency")
        Blank()
        // 开启按钮
        Button('开启代理')
          .width(96)
          .height(40)
          .fontColor(this.icon_emphasize)
          .fontSize(16)
          .backgroundColor($r('app.color.home_card_background'))
          .id("buttton-proxy")
      }.width('100%')
    }
    .padding(14)
    .borderRadius(20)
    .width("100%").height(210)
    .backgroundColor($r('app.color.container_background'))
  }
}