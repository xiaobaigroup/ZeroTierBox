import { UIConfig } from "../entryability/AppState"


@Preview
@Component
struct TopBuilder {
  @State isNavBar: boolean = false
  @State title: ResourceStr = ''
  @State subtitle: ResourceStr = ''
  @State showBackButton: boolean = true
  @State icon_primary: ResourceColor = $r('sys.color.icon_primary') //一级图标色，黑色
  @StorageLink('uiConfig') uiConfig: UIConfig = new UIConfig()
  onBack: () => void = () => {}

  build() {
    Row({space: 5}) {
      if (this.showBackButton) {
        // 返回图标
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          SymbolGlyph($r('sys.symbol.chevron_left'))
            .fontSize(28)
            .fontColor([this.icon_primary])
        }
        .margin({left: this.isNavBar ? 8 : 0 })
        .width(40)
        .height(40)
        .backgroundColor($r('app.color.back'))
        .onClick(() => {
          this.onBack()
        })
      }
      Column() {
        Text(this.title)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: this.isNavBar ? 0 : 7.5})
        if(this.subtitle) {
          Text(this.subtitle)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .maxLines(1)
            .fontSize(12)
            .fontWeight(FontWeight.Normal)
            .margin(this.showBackButton ? {left: 8, top: 2 } : {left: 16, top: 2})
        }
      }
      .justifyContent(this.isNavBar ? FlexAlign.Center : FlexAlign.End)
      .alignItems(HorizontalAlign.Start)
      .height(this.isNavBar ? 35 : 56)
    }
    .margin({bottom: 8})
    .alignItems(this.isNavBar ? VerticalAlign.Top : VerticalAlign.Bottom)
    .width('100%')
    .height(this.isNavBar ? 35 : 56)
  }
}

export default  TopBuilder