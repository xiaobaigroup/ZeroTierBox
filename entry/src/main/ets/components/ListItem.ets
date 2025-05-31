import { getResourceString } from "../common/utils/ResourceStringUtil"
import { Network } from "../model/NetworkConfig"

@Component
export struct theListItem {

  @State theId: string = ''
  @State tips: ResourceStr = ''
  @State title: ResourceStr = ''
  @Prop isOn: boolean = false
  @State subtitle: ResourceStr = ''
  @State subtitle1: ResourceStr = ''
  @State subtitle2: ResourceStr = ''
  @State subtitle3: ResourceStr = ''
  @State subtitle4: ResourceStr = ''
  @State isSkip: boolean = false
  @State currentRadio: string = ''
  @State isToggle: boolean = false
  @State isMenu: boolean = false
  @State theRadioGroup: string = ''
  // 是否整行点击
  @State isRowClick: boolean = false
  @State titleColor: ResourceColor = ''

  @Consume currentViewNetwork: Network

  // 菜单
  @BuilderParam menu: () => void = this.defaultMenuBuilder

  onRadioChange: (isChecked: boolean) => void = () => {}
  onToggleChange: (isOn: boolean) => void = () => {}
  onLeftClickCheck: () => void = () => {}
  onClickCheck: () => void = () => {}

  // 默认菜单
  @Builder
  defaultMenuBuilder() {
    Menu()
  }

  build() {
    Flex({
      direction: FlexDirection.Row,
      justifyContent: FlexAlign.SpaceBetween,
      alignItems: ItemAlign.Center
    })
    {
      Column() {
        Text(this.title)
          .fontColor(this.titleColor)
          .fontWeight(FontWeight.Medium)
          .geometryTransition(getResourceString(this.title, this))
          .hitTestBehavior(HitTestMode.None)
          .fontSize(16)
        if (this.subtitle) {
          Text(this.subtitle)
            .theText()
        }
        if (this.subtitle1) {
          Text(this.subtitle1)
            .theText()
        }
        if (this.subtitle2) {
          Text(this.subtitle2)
            .theText()
        }
        if (this.subtitle3) {
          Text(this.subtitle3)
            .theText()
        }
        if (this.subtitle4) {
          Text(this.subtitle4)
            .theText()
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.Center)
      .hitTestBehavior(this.isRowClick ? HitTestMode.None : HitTestMode.Default)
      .onClick(() => {
        console.log(`ListItem #onClick 已点击左边`)
        this.onLeftClickCheck()
      })

      if (this.tips) {
        Row() {
          Text(this.tips)
            .fontWeight(FontWeight.Normal)
            .fontColor($r('sys.color.font_secondary'))
            .margin({top: 2})
            .fontSize(14)
          if (this.isMenu) {
            SymbolGlyph($r('sys.symbol.arrowtriangle_down_fill'))
              .fontSize(14)
              .margin({left: 7})
              .fontColor([$r('sys.color.font_primary')])
          }
        }.bindMenu(this.isMenu ? this.menu() : undefined)
      } else if (this.isSkip) {
        SymbolGlyph($r('sys.symbol.chevron_right'))
          .fontSize(28)
          .hitTestBehavior(HitTestMode.None)
          .fontColor([$r('sys.color.font_primary')])
      } else if (this.isToggle) {
        Toggle({ type: ToggleType.Switch, isOn: $$this.isOn })
          .onChange((isOn: boolean) => {
            this.onToggleChange(isOn)
          })
      } else if (this.theId) {
        Radio({value: this.theId, group: this.theRadioGroup})
          .hitTestBehavior(this.isRowClick ? HitTestMode.None : HitTestMode.Block)
          .checked(this.currentViewNetwork?.networkId === this.theId)
          .onChange((isChecked) => {
            this.onRadioChange(isChecked)
          })
      }
    }
    .width('100%')
    .constraintSize({minHeight: 53})
    .padding({left: 15, right: 12, top: 6, bottom: 6})
    .onClick(() => {
      // 整行点击，需配合isRowClick使用
      this.onClickCheck()
    })

  }
}

@Extend(Text)
function theText() {
  .fontWeight(FontWeight.Normal)
  .hitTestBehavior(HitTestMode.None)
  .fontColor($r('sys.color.font_secondary'))
  .margin({top: 2})
  .fontSize(14)
}