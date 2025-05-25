
/**
 * 保存、取消、删除竖排按钮
 * @param theDialogTitle 弹窗标题-ResourceStr
 */
@CustomDialog
export struct ColumnCustomDialog {

  @State isNew: boolean = false
  @State Unit: ResourceStr = ''
  controller: CustomDialogController
  @State theplaceholder: string = ''
  @State theDialogTitle: ResourceStr = ''
  @Consume isEnableIndexForegroundBlur: boolean
  cancel?: () => void
  confirm?: () => void
  delete?: () => void

  aboutToAppear(): void {
    // 开启背景模糊
    this.isEnableIndexForegroundBlur = true
  }
  aboutToDisappear(): void {
    // 关闭背景模糊
    this.isEnableIndexForegroundBlur = false
  }

  build() {
    Column() {
      Text(this.theDialogTitle)
        .fontWeight(FontWeight.Medium)
        .fontSize(20)
        .margin({ top: 15, bottom: 15 })
      Button('保存并退出')
        .width('100%')
        .height(39)
        .onClick(() => {
          this.controller.close()
          if (this.confirm) {
            this.confirm()
          }
        })
        .fontColor(Color.White)
      Button('取消')
        .height(39)
        .width('100%')
        .fontColor($r('app.color.button_icon'))
        .backgroundColor($r('app.color.container_background'))
        .onClick(() => {
          this.controller.close()
          if (this.cancel) {
            this.cancel()
          }
        })
      if (!this.isNew) {
        Button('删除')
          .height(39)
          .width('100%')
          .fontColor(Color.Red)
          .backgroundColor($r('app.color.container_background'))
          .onClick(() => {
            this.controller.close()
            if (this.delete) {
              this.delete()
            }
          })
      }
    }
    .padding(16)
    .backgroundColor($r('app.color.container_background'))
    .width('100%')
  }
}

@CustomDialog
export struct ColumnFunctionDialog {
  @State text: string[] = []
  controller: CustomDialogController
  @State theplaceholder: string = ''
  @State theDialogTitle: ResourceStr = ''
  @State StartSymbolGlyph: Resource[] = []
  @Consume isEnableIndexForegroundBlur: boolean
  doc?: () => void
  url?: () => void

  aboutToAppear(): void {
    // 开启背景模糊
    this.isEnableIndexForegroundBlur = true
  }
  aboutToDisappear(): void {
    // 关闭背景模糊
    this.isEnableIndexForegroundBlur = false
  }

  build() {
    Column() {
      Text(this.theDialogTitle)
        .fontWeight(FontWeight.Medium)
        .fontSize(20)
        .margin({ top: 15, bottom: 15 })
      Row({space: 10}) {
        SymbolGlyph(this.StartSymbolGlyph[0])
        Text(this.text[0])
      }
        .width('100%')
        .height(39)
        .onClick(() => {
          this.controller.close()
          if (this.doc) {
            this.doc()
          }
        })

      Row({space: 10}) {
        SymbolGlyph(this.StartSymbolGlyph[1])
        Text(this.text[1])
      }
        .height(39)
        .width('100%')
        .onClick(() => {
          this.controller.close()
          if (this.url) {
            this.url()
          }
        })

    }
    .padding(16)
    .backgroundColor($r('app.color.container_background'))
    .width('100%')
  }
}