import { getResourceString } from "../common/utils/ResourceStringUtil"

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
        .margin({ bottom: 15 })
      Button($r('app.string.save'))
        .width('100%')
        .height(39)
        .onClick(() => {
          this.controller.close()
          if (this.confirm) {
            this.confirm()
          }
        })
        .fontColor(Color.White)
      Button($r('app.string.cancel'))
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
        Button($r('app.string.delete'))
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
  @State inputText: string = ''
  @State isUrl: boolean = false
  @State text: ResourceStr[] = []
  controller: CustomDialogController
  @State theplaceholder: string = ''
  @State theDialogTitle: ResourceStr = ''
  @State StartSymbolGlyph: Resource[] = []
  @Consume isEnableIndexForegroundBlur: boolean
  doc?: () => void
  url?: (url: string) => void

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
        .margin({ bottom: 15 })
      Row({space: 10}) {
        SymbolGlyph(this.StartSymbolGlyph[0])
        Text(this.text[0])
      }
        .width('100%')
        .height(39)
        .onClick(() => {
          this.controller.close()
          if (this.doc) {
            this.isUrl = false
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
          if (this.url) {
            this.isUrl = true
          }
        })
      if (this.isUrl) {
        TextInput({placeholder: `${getResourceString($r('app.string.input'), this)}URL`, text: $$this.inputText})
          .margin({bottom: 5})
        Row() {
          Button($r('app.string.cancel'))
            .height(39)
            .width('50%')
            .fontColor($r('app.color.button_icon'))
            .backgroundColor($r('app.color.container_background'))
            .onClick(() => {
              this.controller.close()
            })
          Button($r('app.string.load'))
            .width('50%')
            .height(39)
            .onClick(() => {
              this.controller.close()
              if (this.url) {
                this.url(this.inputText)
              }
            })
            .fontColor(Color.White)
        }
      }

    }
    .padding(16)
    .backgroundColor($r('app.color.container_background'))
    .width('100%')
  }
}

/**
 * 开启&关闭提示弹窗组件（横排按钮）
 * @param leftButton 传入自定义左按钮
 */
@CustomDialog
export struct theRowCustomDialog {
  @State theDialogTitle: ResourceStr = ''
  @State contentText: ResourceStr = ''
  cancel?: () => void
  confirm?: () => void
  controller: CustomDialogController
  // 主题色
  @Consume('icon_emphasize') icon_emphasize: ResourceColor
  @BuilderParam leftButton: () => void = this.defaultBuilder
  @Consume('isEnableIndexForegroundBlur') private isEnableIndexForegroundBlur: boolean
  // 默认的左按钮(蓝色字体开启)
  @Builder
  defaultBuilder() {
    Button('')
      .width('100%')
      .height(39)
      .fontColor(this.icon_emphasize)
      .backgroundColor($r('app.color.container_background'))
  }

  aboutToAppear(): void {
    this.isEnableIndexForegroundBlur = true
  }

  aboutToDisappear(): void {

  }

  build() {
    Column() {
      // 标题
      Text(this.theDialogTitle)
        .fontWeight(FontWeight.Medium)
        .fontSize(20)
        .margin({ bottom: 15 })
      // 内容文本
      Text(this.contentText)
        .fontWeight(FontWeight.Regular)
        .fontSize(18)
        .margin({bottom: 8 })
      Row() {
        // 左按钮
        Row() {
          this.leftButton()
        }.width('50%')
        .onClick(() => {
          this.controller.close()
          if (this.confirm) {
            this.confirm()
          }
        })
        Button($r('app.string.cancel'))
          .height(39)
          .width('50%')
          .fontColor(Color.White)
          .backgroundColor(this.icon_emphasize)
          .onClick(() => {
            this.controller.close()
            if (this.cancel) {
              this.cancel()
            }
          })
      }.width('100%')
    }
    .padding({left: 16, right: 16, top: 15, bottom: 15})
    .backgroundColor($r('app.color.container_background'))
    .width('100%')
  }
}