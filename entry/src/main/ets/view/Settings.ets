import { OptionItem, SettingsData } from "../common/entities/SettingsData"
import { FileUtils } from "../common/utils/FileUtils"
import { SettingsList } from "../common/model/SettingsModel"
import { ColumnFunctionDialog, theRowCustomDialog } from "../components/CustomDialog"
import { theListItem } from "../components/ListItem"
import TopBuilder from "../components/TopBuilder"
import { ZTConfig } from "../service/Config"
import ZeroTierViewModel from "../service/ZeroTierViewModel"
import { SymbolGlyphModifier } from "@kit.ArkUI"
import { ChangeLanguage } from "../common/utils/ChangeLanguageUtil"
import { UIConfig } from "../entryability/AppState"
import { notificationManager } from "@kit.NotificationKit"
import { BusinessError } from "@kit.BasicServicesKit"
import { hilog } from "@kit.PerformanceAnalysisKit"
import { common } from "@kit.AbilityKit"
import { Privacy, UserAgreement } from "./UserPrivacy"

const context = getContext(this) as common.UIAbilityContext

@Component
export struct Settings {

  @Consume currentBp: string
  @Consume showModalPage: boolean
  @State isNavBar: boolean = true
  @Consume('icon_emphasize') icon_emphasize: ResourceColor
  @StorageLink('ztConfig') ztConfig: ZTConfig = new ZTConfig()
  @StorageLink('uiConfig') uiConfig: UIConfig = new UIConfig()
  @Consume('settingsPageStack') settingsPageStack: NavPathStack
  @Consume('isEnableIndexForegroundBlur') isEnableIndexForegroundBlur: boolean
  async aboutToAppear() {
  }

  build() {
    Navigation(this.settingsPageStack) {
      Column() {
        TopBuilder({
          title: $r('app.string.settings'),
          showBackButton: false,
          isNavBar: this.isNavBar,
        })
        List({space: 7}) {
          ForEach(SettingsList(this.ztConfig, this.uiConfig), (item: SettingsData, index: number) => {
            ListItem() {
              if (item.styles == 0) {
                Text(item.title)
              } else if (item.styles == 1) {
                theListItem({
                  title: item.title,
                  subtitle: item.subtitle,
                  isToggle: true,
                  isOn: item.value as boolean,
                  onToggleChange: (isOn) => {
                    this.toggleCheck(index, isOn)
                  }
                }).width('100%')
                  .borderRadius(20)
                  .backgroundColor($r('app.color.container_background'))
              } else if (item.styles == 2) {
                theListItem({
                  title: item.title,
                  tips: item.value as string == 'zh-CN' ? $r('app.string.zh_CN') : $r('app.string.en_US'),
                  isMenu: true,
                  menu: () => { this.switchLanguageMenu(item, index) }
                }).width('100%')
                  .borderRadius(20)
                  .backgroundColor($r('app.color.container_background'))
              } else if (item.styles == 3) {
                theListItem({
                  title: item.title,
                  isRowClick: true,
                  onClickCheck: () => {
                    this.PlanetDialogController.open()
                  }
                }).width('100%')
                  .borderRadius(20)
                  .backgroundColor($r('app.color.container_background'))
              } else {
                theListItem({
                  title: item.title,
                  isRowClick: true,
                  isSkip: true,
                  onClickCheck: () => {
                    if (this.currentBp == 'xs' || this.currentBp == 'sm') {
                      this.settingsPageStack.pushPathByName('SettingsUserAg', this.isNavBar, !this.isNavBar)
                    } else {
                      this.uiConfig.currentViewContent = 'user'
                      this.isEnableIndexForegroundBlur = true
                      this.showModalPage = true
                    }
                  }
                }).width('100%')
                  .borderRadius(20)
                  .backgroundColor($r('app.color.container_background'))
              }
            }

          })
        }
        .layoutWeight(1)
        .contentEndOffset(56)
        .align(Alignment.Top)
        .scrollBar(BarState.Off)
      }.padding(this.isNavBar ? 0 : { left: 16, right: 16 })
    }
    .width('100%')
    .height('100%')
    .hideToolBar(true)
    .hideTitleBar(true)
  }

  async toggleCheck(index: number, isOn: boolean) {
    if(index == 1){
      this.ztConfig.customPlanet = !this.ztConfig.customPlanet
    }
    if(index == 4){
      this.ztConfig.disableIPv6 = !this.ztConfig.disableIPv6
    }
    if(index == 7){
      // 模拟定位
      if (!this.uiConfig.backgroundLocateModel) {
        await this.noticePermission()
        hilog.info(0xFF00, "BackgrounderSwitchtestTag",'模拟定位开启状态：%{public}s', this.uiConfig.backgroundLocateModel)
      }
    }
    if(index == 8){
      // 模拟画中画
      if (!isOn) {
        this.uiConfig.backgroundPiPModel = false
      } else {
        this.uiConfig.backgroundPiPModel = true
      }

    }
  }

  async noticePermission() {
    try {
      // 先获取最新权限状态
      const currentStatus = await notificationManager.isNotificationEnabled()
      if (currentStatus) {
        // 已有权限时通知开关启用或关闭
        // 显示通知设置 显式动画
        this.getUIContext()?.animateTo({
          duration: 300,
        }, () => {
          this.uiConfig.backgroundLocateModel = true
        })

      } else {
        this.uiConfig.backgroundLocateModel = false
        if (!this.uiConfig.isRequestNotification) {
          // 首次请求权限
          try {
            await notificationManager.requestEnableNotification(context)
            this.uiConfig.isRequestNotification = true
            // 显示通知设置 显式动画
            this.getUIContext()?.animateTo({
              duration: 300,
            }, () => {
              this.uiConfig.backgroundLocateModel = true
            })
          } catch (err) {
            if ((err as BusinessError).code === 1600004) {
              hilog.error(0xFF00, "BackgrounderSwitchtestTag",'用户拒绝授权')
              this.uiConfig.backgroundLocateModel = false
              this.uiConfig.isRequestNotification = true
            }
          }
        } else {
          // 已请求过权限且通知开关,模拟定位开关均未启用，进入跳转设置
          this.toDialogController.open()
        }
      }
    } catch (err) {
      hilog.error(0xFF00, "BackgrounderSwitchtestTag", `Toggle Error: ${(err as BusinessError).code}, ${(err as BusinessError).message}`);
    }
  }

  /**
   *  跳转至设置界面开启通知权限
   */
  handleToSettings() {
    context.startAbility({
      bundleName: 'com.huawei.hmos.settings', // 系统设置界面的包名 （固定）
      abilityName: 'com.huawei.hmos.settings.MainAbility', // 系统设置的Ability的名字（固定）
      uri: "application_info_entry", // 系统设置的界面 （固定）
      parameters: {
        pushParams: "org.xbstudio.zerotierbox",
      }
    })
  }

  toDialogController: CustomDialogController = new CustomDialogController({
    builder: theRowCustomDialog({
      theDialogTitle: $r('app.string.notice_request_to_settings'),
      contentText: $r('app.string.notice_request_to_settings_text'),
      cancel: ()=> {
        this.uiConfig.backgroundLocateModel = false
        this.isEnableIndexForegroundBlur = false
      },
      confirm: ()=> {
        this.handleToSettings()
        this.isEnableIndexForegroundBlur = false
      },
      leftButton: this.toBuilder
    }),
  })

  PlanetDialogController: CustomDialogController = new CustomDialogController({
    builder: ColumnFunctionDialog({
      theDialogTitle: $r('app.string.load_planet_file'),
      StartSymbolGlyph: [$r('sys.symbol.doc'), $r('sys.symbol.link')],
      text: [$r('app.string.import_via_file'), $r('app.string.import_via_url')],
      doc: ()=> {
        FileUtils.openFile(getContext(this)).then(async  (f)=>{
          await ZeroTierViewModel.loadPlanetFile(f)
          this.PlanetDialogController.close()
        })
      },
      url: async (url: string)=> {
        await ZeroTierViewModel.downPlanetUrl(url) // http://27.19.118.116:3180/planet
        this.PlanetDialogController.close()
      },
    }),
  })

  @Builder
  toBuilder() {
    Button($r('app.string.to'))
      .backgroundColor($r('app.color.container_background'))
      .fontColor(this.icon_emphasize)
      .width('100%')
      .height(39)
  }

  @Builder
  switchLanguageMenu(item: SettingsData, itemIndex: number) {
    Menu() {
      MenuItem({ content: item.title}).contentFont({ weight: FontWeight.Bold })
      ForEach(item.options ?? [], (option: OptionItem) => {
        MenuItem({
          content: option.title,
          symbolEndIcon: item.value == option.value ? new SymbolGlyphModifier($r('sys.symbol.checkmark')) : undefined
        })
          .onChange(() => {
            // let Item = this.settingsList[itemIndex]
            // Item.value = option.value
            this.uiConfig.currentLanguage = option.value as string
            ChangeLanguage(option.value as string)
            // Item.subtitle = option.value == 'zh-CN' ? $r('app.string.zh_CN') : $r('app.string.en_US')
            // this.settingsList.splice(itemIndex, 1, Item)
          })
      }, (menuItem: OptionItem) => JSON.stringify(menuItem))
    }
  }

}

@Builder
export function SettingsUserAgBuilder(name: string) {
  SettingsUserAg()
}

@Component
export struct SettingsUserAg {

  @State isNavBar: boolean = false
  @Consume('settingsPageStack') settingsPageStack: NavPathStack

  build() {
    NavDestination() {
      Stack() {
        Row() {
          TopBuilder({
            title: $r('app.string.user_agreement'),
            showBackButton: true,
            isNavBar: this.isNavBar,
            onBack: () => {
              this.settingsPageStack.pop()
            }
          })
        }.topRow()

        Flex() {
          UserAgreement({
            onLeftClick: () => {
              this.settingsPageStack.pop()
            },
            onRightClick: () => {
              this.settingsPageStack.pushPathByName('SettingsPrivacyPage', this.isNavBar, !this.isNavBar)
            }
          })
        }
        .borderRadius(20)
      }
      .width('100%')
      .height('100%')
      .alignContent(Alignment.TopStart)
    }
    .width('100%')
    .height('100%')
    .hideTitleBar(true)
    .onReady((ctx) => {
      const param = ctx.pathInfo.param as boolean
      this.isNavBar = param
      console.log(`SettingsUserAg-#onReady isNavBar：${this.isNavBar}`)
    })
  }

}

@Builder
export function SettingsPrivacyPageBuilder(name: string) {
  SettingsPrivacyPage()
}

@Component
struct SettingsPrivacyPage {

  @State isNavBar: boolean = false
  @Consume('settingsPageStack') settingsPageStack: NavPathStack

  build() {
    NavDestination() {
      Stack() {
        Row() {
          TopBuilder({
            title: $r('app.string.privacy'),
            showBackButton: true,
            isNavBar: this.isNavBar,
            onBack: () => {
              this.settingsPageStack.pop()
            }
          })
        }.topRow()

        Flex() {
          Privacy({
            onLeftClick: () => {
              this.settingsPageStack.pop()
            },
            onRightClick: () => {
              this.settingsPageStack.clear()
            }
          })
        }
        .borderRadius(20)
      }
      .width('100%')
      .height('100%')
      .alignContent(Alignment.TopStart)
    }
    .width('100%')
    .height('100%')
    .hideTitleBar(true)
    .onReady((ctx) => {
      const param = ctx.pathInfo.param as boolean
      this.isNavBar = param
      console.log(`SettingsPrivacyPage-#onReady isNavBar：${this.isNavBar}`)
    })
  }
}

@Extend(Row)
function topRow() {
  .zIndex(2)
  .height(56)
  .width('100%')
  .padding({ left: 16, top: 16})
  .backgroundColor($r('app.color.start_window_background'))
  .alignItems(VerticalAlign.Center)
  .justifyContent(FlexAlign.Center)
}