import { UIConfig } from "../entryability/AppState"

/**
 * 空列表
 * @param name 页面标题-Resource
 */
@Component
export struct Nothing {

  // 页面标题
  @State name: ResourceStr = ''
  @State isTips: boolean = true
  @StorageLink('uiConfig') uiConfig: UIConfig = new UIConfig()
  // 一级文本色
  @State font_primary: ResourceColor = $r('sys.color.font_primary')
  // 二级文本色，深灰色
  @State font_secondary: ResourceColor = $r('sys.color.font_secondary')

  build() {
    Column({space: 3}) {
      Text() {
        Span($r('app.string.nothing_primary'))
        Span(this.name)
      }
      .fontSize($r('app.float.nothing_font_primary_size'))
      .fontColor(this.font_secondary)
      .fontWeight(FontWeight.Medium)
      .textAlign(TextAlign.Center)
      if (this.isTips) {
        Text() {
          Span($r('app.string.nothing_secondary'))
          Span(this.name)
        }
        .fontSize($r('app.float.font_secondary_size'))
        .fontColor(this.font_secondary)
        .textAlign(TextAlign.Center)
      }
    }
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Start)
    .margin({top: 30})
    .width('100%')
    .height('85%')
  }
}