import { Xb_PriUserComWeb } from "xb_components"
import { Xb_TopTitleBar } from "xb_components/src/main/ets/components/Xb_TopTitleBar"
import { UIConfig } from "../entryability/AppState"

// 用户协议
@Component
export struct UserAgreementPage {

  @Consume('PriUserPageStack') PageInfos: NavPathStack

  build() {
    Navigation(this.PageInfos) {
      Stack() {
        Row() {
          Text($r('app.string.user_agreement'))
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
        }.topRow()

        UserAgreement()
      }.alignContent(Alignment.TopStart)
    }
    .width('100%')
    .height('100%')
    .hideToolBar(true)
    .hideTitleBar(true)
    .backgroundColor($r('app.color.background'))
  }
}

@Component
export struct UserAgreement {

  @Consume currentBp: string
  @Prop PageInfo: NavPathStack
  @Consume showModalPage: boolean
  @Consume isShowWelcome: boolean
  @Consume isEnableIndexForegroundBlur: boolean
  @Consume('PriUserPageStack') PageInfos: NavPathStack
  @StorageLink('uiConfig') uiConfig: UIConfig = new UIConfig()

  onLeftClick?: () => void
  onRightClick?: () => void

  build() {
    Xb_PriUserComWeb({
      appName: 'ZeroTierBox',
      needAccount: false,
      needOpenSource: true,
      isWelcomeStack: this.isShowWelcome,
      nextPage: 'PrivacyPage',
      priuserPageInfos: undefined,
      currentLanguage: this.uiConfig.currentLanguage,
      docSrc: $rawfile('html/user_agreement.html'),
      onLeftCheck: !this.uiConfig.isFirstStart ? () => {
        const excludedSizes = ['sm', 'xs']
        if (!excludedSizes.includes(this.currentBp)) {
          this.showModalPage = false
          this.isEnableIndexForegroundBlur = false
        }
        if (this.onLeftClick) {
          this.onLeftClick()
        }
      } : undefined,
      onRightCheck: () => {
        if (!this.onRightClick) {
          this.PageInfos.pushPathByName('PrivacyPage', true)
        } else {
         this.onRightClick()
        }
      }
    })
  }

}

@Builder
export function PrivacyPageBuilder(name: string) {
  PrivacyPage()
}

// 隐私政策
@Component
struct PrivacyPage {

  @Consume('PriUserPageStack') PageInfos: NavPathStack
  @StorageLink('uiConfig') uiConfig: UIConfig = new UIConfig()

  build() {
    NavDestination() {
      Stack() {
        Row() {
          Text($r('app.string.privacy'))
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
        }.topRow()

        Privacy({
          onLeftClick: this.uiConfig.isFirstStart ? undefined : () => {
            this.PageInfos.pop(true)
          }
        })

      }.alignContent(Alignment.TopStart)
    }
    .width('100%')
    .height('100%')
    .hideTitleBar(true)
    .backgroundColor($r('app.color.background'))
  }
}

@Component
export struct Privacy {

  @Consume currentBp: string
  @Prop isEnd: boolean = false
  @Consume showModalPage: boolean
  @Consume isShowWelcome: boolean
  @StorageLink('uiConfig') uiConfig: UIConfig = new UIConfig()

  onLeftClick?: () => void
  onRightClick?: () => void

  build() {
    Xb_PriUserComWeb({
      isEnd: this.isEnd,
      appName: 'ZeroTierBox',
      needAccount: false,
      needOpenSource: true,
      isWelcomeStack: this.isShowWelcome,
      currentLanguage: this.uiConfig.currentLanguage,
      priuserPageInfos: undefined,
      docSrc: $rawfile('html/privacy.html'),
      onLeftCheck: this.onLeftClick ? () => {
        if (this.onLeftClick) {
          this.onLeftClick()
        }
      } : undefined,
      onRightCheck: () => {
        this.isShowWelcome = false
        if (this.currentBp != 'sm' && this.currentBp != 'xs') {
          this.showModalPage = false
        }
        this.uiConfig.isFirstStart = false
        if (this.onRightClick) {
          this.onRightClick()
        }
      },
    })
  }

}

@Extend(Row)
function topRow() {
  .zIndex(2)
  .height(56)
  .width('100%')
  .backgroundColor($r('app.color.background'))
  .alignItems(VerticalAlign.Center)
  .justifyContent(FlexAlign.Center)
}