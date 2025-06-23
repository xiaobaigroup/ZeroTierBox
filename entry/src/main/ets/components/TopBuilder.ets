import { UIConfig } from "../entryability/AppState"
import { LengthMetrics } from "@kit.ArkUI"


@Preview
@Component
struct TopBuilder {
  @State isNavBar: boolean = false
  @State title: ResourceStr = ''
  @State subtitle: ResourceStr = ''
  @Prop isMiddle: boolean = false
  @Prop enableSave: boolean = false
  @Prop showAddButton: boolean = false
  @Prop showSaveButton: boolean = false
  @State showBackButton: boolean = true
  @State icon_primary: ResourceColor = $r('sys.color.icon_primary') //一级图标色，黑色
  @StorageLink('uiConfig') uiConfig: UIConfig = new UIConfig()
  onBack: () => void = () => {}
  onSave: () => void = () => {}
  onAdd: () => void = () => {}

  build() {
    Flex({
      direction: FlexDirection.Row,
      space: { main: LengthMetrics.vp(5) },
      alignItems: this.isNavBar ? ItemAlign.Start : ItemAlign.End,
      justifyContent: this.isMiddle ? FlexAlign.SpaceBetween : FlexAlign.Start
    })
    {
      if (this.showBackButton) {
        // 返回图标
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          SymbolGlyph($r('sys.symbol.chevron_left'))
            .fontSize(28)
            .fontColor([this.icon_primary])
        }
        .width(40)
        .height(40)
        .backgroundColor($r('app.color.back'))
        .margin({ bottom: this.isNavBar ? 0 : 4.5})
        .onClick(() => {
          this.onBack()
        })
      }
      Column() {
        Text(this.title)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: this.isNavBar ? 2.5 : 7.5})
        if(this.subtitle) {
          Text(this.subtitle)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .maxLines(1)
            .fontSize(12)
            .fontWeight(FontWeight.Normal)
            .margin(this.showBackButton ? {left: 8, top: 2 } : {left: 16, top: 2})
        }
      }
      .justifyContent(FlexAlign.End)
      .alignItems(HorizontalAlign.Start)
      .height(this.isNavBar ? 35 : 56)
      .margin(this.subtitle ? 0 : { bottom: 7 })
      Blank()
      if (this.showSaveButton) {
        // 保存图标
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          SymbolGlyph($r('sys.symbol.save'))
            .fontSize(28)
        }
        .width(40)
        .height(40)
        .enabled(this.enableSave)
        .backgroundColor($r('app.color.button_icon'))
        .margin({left: this.isNavBar ? 8 : 0, right: this.isNavBar ? 0 : 45 })
        .onClick(() => {
          this.onSave()
        })
      } else if (this.showAddButton) {
        // 添加图标
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          SymbolGlyph($r('sys.symbol.plus'))
            .fontSize(19)
        }
        .width(40)
        .height(40)
        .backgroundColor($r('app.color.settings_container_background'))
        .margin({left: this.isNavBar ? 8 : 0, right: this.isNavBar ? 0 : 45 })
        .onClick(() => {
          this.onAdd()
        })
      }
    }.width('100%')
    .margin({bottom: 8})
    .height(this.isNavBar ? 35 : 56)

  }
}

export default  TopBuilder