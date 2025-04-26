
@Component
export struct theListItem {

  @State tips: string = ''
  @Prop index: number = 0
  @State title: string = ''
  @State subtitle: string = ''
  @Prop currentCheck: number = 0

  build() {
    Row() {
      Column() {
        Text(this.title)
          .fontWeight(FontWeight.Medium)
          .geometryTransition(this.title)
          .fontSize(16)
        if(this.subtitle) {
          Text(this.subtitle)
            .fontWeight(FontWeight.Normal)
            .fontColor($r('sys.color.font_secondary'))
            .margin({top: 2})
            .fontSize(14)
        }
      }.layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      Blank()
      if (this.tips) {
        Text(this.tips)
          .fontWeight(FontWeight.Normal)
          .fontColor($r('sys.color.font_secondary'))
          .margin({top: 2})
          .fontSize(14)
      } else {
        Checkbox({name: this.index.toString(), group: this.title + this.index})
          .hitTestBehavior(HitTestMode.None)
          .select(this.currentCheck === this.index)
      }
    }
    .width('100%')
    .borderRadius(20)
    .constraintSize({minHeight: 53})
    .padding({left: 15, right: 12, top: 6, bottom: 6})

  }
}