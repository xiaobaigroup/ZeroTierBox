import { Network } from "../common/entities/Network"

@Component
export struct theListItem {

  @State theId: string = ''
  @State tips: string = ''
  @State title: string = ''
  @Prop isOn: boolean = false
  @State subtitle: string = ''
  @State isSkip: boolean = false
  @State isToggle: boolean = false
  // 是否整行点击
  @State isRowClick: boolean = false
  @State titleColor: ResourceColor = ''
  @Consume currentRadioNetwork: Network
  onRadioChange: (isChecked: boolean) => void = () => {}
  onToggleChange: (isOn: boolean) => void = () => {}
  onLeftClickCheck: () => void = () => {}
  onClickCheck: () => void = () => {}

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
          .geometryTransition(this.title)
          .hitTestBehavior(HitTestMode.None)
          .fontSize(16)
        if(this.subtitle != '') {
          Text(this.subtitle)
            .fontWeight(FontWeight.Normal)
            .hitTestBehavior(HitTestMode.None)
            .fontColor($r('sys.color.font_secondary'))
            .margin({top: 2})
            .fontSize(14)
        }
      }.height(53)
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.Center)
      .hitTestBehavior(this.isRowClick ? HitTestMode.None : HitTestMode.Default)
      .onClick(() => {
        console.log(`ListItem #onClick 已点击左边`)
        this.onLeftClickCheck()
      })

      if (this.tips) {
        Text(this.tips)
          .fontWeight(FontWeight.Normal)
          .fontColor($r('sys.color.font_secondary'))
          .margin({top: 2})
          .fontSize(14)
      } else if (this.isSkip) {
        SymbolGlyph($r('sys.symbol.chevron_right'))
          .fontSize(28)
          .hitTestBehavior(HitTestMode.None)
          .fontColor([$r('sys.color.font_primary')])
      } else if (this.isToggle) {
        Toggle({ type: ToggleType.Switch, isOn: this.isOn })
          .onChange((isOn: boolean) => {
            this.onToggleChange(isOn)
          })
      } else {
        Radio({value: this.theId, group: 'Network'})
          .hitTestBehavior(HitTestMode.Block)
          .checked(this.currentRadioNetwork.id === this.theId)
          .onChange((isChecked) => {
            this.onRadioChange(isChecked)
          })
      }
    }
    .height(53)
    .width('100%')
    .padding({left: 15, right: 12, top: 6, bottom: 6})
    .onClick(() => {
      // 整行点击，需配合isRowClick使用
      this.onClickCheck()
    })
  }
}