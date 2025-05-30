import { Moon, nullMoon } from "../common/entities/Moon"
import { netNavInfo } from "../common/entities/NavInfo"
import { theListItem } from "../components/ListItem"
import TopBuilder from "../components/TopBuilder"
import { MoonOrbit } from "../repos/MoonOrbitRepo"
import { emitter } from "@kit.BasicServicesKit"
import { EventIds } from "../common/EventConstants"
import ZeroTierViewModel from "../service/ZeroTierViewModel"
import { getResourceString } from "../common/utils/ResourceStringUtil"

@Component
export struct MoonNode {

  @State MoonList: MoonOrbit[] = []
  @State isNavBar: boolean = true
  @State currentMoonNode: MoonOrbit = nullMoon
  @Consume('moonPageStack') moonPageStack: NavPathStack
  // 应用窗口的高度
  @StorageProp('windowHeight') windowHeight: number = 0
  aboutToAppear(): void {
    emitter.on({eventId: EventIds.FetchMoons}, async  ()=>{
      this.MoonList = await ZeroTierViewModel.fetchMoonOrbitList()
    })
    emitter.emit({eventId: EventIds.FetchMoons})
  }
  fileType(item: MoonOrbit){
    if(item.fromFile){
      return "外部文件"
    }else {
      return `${item.checkCacheFile(getContext(this)) ? '已缓存' : '等待获取'}`
    }

  }
  build() {
    Navigation(this.moonPageStack) {
      TopBuilder({
        title: $r('app.string.moon_node'),
        isNavBar: this.isNavBar,
        showBackButton: false,
        showAddButton: !this.isNavBar,
        onAdd: () => {
          this.pushToEdit()
        }
      })
      List({space: 7}) {
        ForEach(this.MoonList, (item: MoonOrbit) => {
          ListItem() {
            theListItem({
              title: item.moonWorldId,
              subtitle: item.moonSeed,
              theId: item.moonWorldId,
              theRadioGroup: 'Moon',
              currentRadio: this.currentMoonNode.moonWorldId,
              subtitle1: this.fileType(item),
              onRadioChange: (isChecked) => {
                if (isChecked) {
                  this.currentMoonNode = item
                }
              },
              onLeftClickCheck: () => {
                this.pushToEdit(item)
              }
            })
          }.borderRadius(20)
          .backgroundColor($r('app.color.container_background'))
        }, (item: MoonOrbit) => `${item.moonWorldId}`)
      }
      .layoutWeight(1)
      .margin({top: 5})
      .contentEndOffset(56)
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
    }
    .hideToolBar(true)
    .hideTitleBar(true)
    .mode(NavigationMode.Stack)
    .margin({left: this.isNavBar ? 0 : 16, right: this.isNavBar ? 0 : 16})
  }

  pushToEdit(item?: MoonOrbit) {
    const params: netNavInfo = {
      isNavbar: this.isNavBar,
      isNew: item ? false : true,
      moon_info: item
    }
    this.moonPageStack.pushPathByName('EditMoonPage', params, false)
  }

}