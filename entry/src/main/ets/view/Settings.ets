import { OptionItem, SettingsData } from "../common/entities/SettingsData"
import { FileUtils } from "../common/utils/FileUtils"
import { SettingsList } from "../common/model/SettingsModel"
import { ColumnFunctionDialog } from "../components/CustomDialog"
import { theListItem } from "../components/ListItem"
import TopBuilder from "../components/TopBuilder"
import { ZTConfig } from "../service/Config"
import ZeroTierViewModel from "../service/ZeroTierViewModel"
import { SymbolGlyphModifier } from "@kit.ArkUI"
import { ChangeLanguage } from "../common/utils/ChangeLanguageUtil"

@Component
export struct Settings {
  @StorageLink('ztConfig') ztConfig: ZTConfig = new ZTConfig()
  @State isNavBar: boolean = true
  @State settingsList: SettingsData[] = []
  async aboutToAppear() {
    this.settingsList = SettingsList(this.ztConfig)
  }

  build() {
    Flex({
      direction: FlexDirection.Column
    })
    {
      TopBuilder({
        title: '设置',
        showBackButton: false,
        isNavBar: this.isNavBar,
      })
      List({space: 7}) {
        ForEach(this.settingsList, (item: SettingsData, index: number) => {
          ListItem() {
            if (item.styles == 0) {
              Text(item.title)
            } else if (item.styles == 1) {
              theListItem({
                title: item.title,
                subtitle: item.subtitle,
                isToggle: true,
                isOn: item.value as boolean, // 需要替换
                onToggleChange: (isOn) => {
                    if(item.title == "启动自定义Planet"){
                      this.ztConfig.customPlanet = isOn

                    }
                    if(item.title == "禁用Ipv6"){
                      this.ztConfig.disableIPv6 = isOn

                    }
                }
              }).width('100%')
                .borderRadius(20)
                .backgroundColor($r('app.color.container_background'))
            } else if (item.styles == 2) {
              theListItem({
                title: item.title,
                tips: item.subtitle,
                isMenu: true,
                menu: () => { this.switchLanguageMenu(item, index) }
              }).width('100%')
                .borderRadius(20)
                .backgroundColor($r('app.color.container_background'))
            } else {
              theListItem({
                title: item.title,
                isRowClick: true,
                onClickCheck: () => {
                  FileUtils.openFile(getContext(this)).then((f)=>{
                    ZeroTierViewModel.loadPlanetFile(f)
                  })
                }
              }).width('100%')
                .borderRadius(20)
                .backgroundColor($r('app.color.container_background'))
            }
          }

        })
      }
    }.padding(this.isNavBar ? 0 : 12)
  }

  PlanetDialogController: CustomDialogController = new CustomDialogController({
    builder: ColumnFunctionDialog({
      theDialogTitle: '加载Planet文件',
      StartSymbolGlyph: [$r('sys.symbol.doc'), $r('sys.symbol.link')],
      text: ['从文件导入', '从URL导入'],
      doc: ()=> {
      },
      url: ()=> {
      },
    }),
  })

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
            let Item = this.settingsList[itemIndex]
            Item.value = option.value
            ChangeLanguage(option.value as string)
            this.settingsList.splice(itemIndex, 1, Item)
          })
      }, (menuItem: OptionItem) => JSON.stringify(menuItem))
    }
  }


}