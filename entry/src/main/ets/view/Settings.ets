import { SettingsData } from "../common/entities/SettingsData"
import { FileUtils } from "../common/FileUtils"
import { SettingsList } from "../common/model/SettingsModel"
import { ColumnFunctionDialog } from "../components/CustomDialog"
import { theListItem } from "../components/ListItem"
import TopBuilder from "../components/TopBuilder"
import ZeroTierViewModel from "../service/ZeroTierViewModel"

@Component
export struct Settings {

  @State isNavBar: boolean = true
  @State settingsList: SettingsData[] = SettingsList()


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
        ForEach(this.settingsList, (item: SettingsData) => {
          ListItem() {
            if (item.styles == 0) {
              Text(item.title)
            } else if (item.styles == 1) {
              theListItem({
                title: item.title,
                subtitle: item.subtitle,
                isToggle: true,
                isOn: false, // 需要替换
                onToggleChange: (isOn) => {

                }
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


}