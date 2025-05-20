import { Moon } from "../common/entities/Moon"
import { netNavInfo } from "../common/entities/NavInfo"
import { theListItem } from "../components/ListItem"
import TopBuilder from "../components/TopBuilder"

@Component
export struct MoonNode {

  @State MoonList: Moon[] = [
    {
      name: '123',
      address: '地址',
      seed: '55555'
    },
    {
      name: '1253',
      address: '地址',
      seed: '55555'
    },
    {
      name: '1236',
      address: '地址',
      seed: '55555'
    },
    {
      name: '12873',
      address: '地址',
      seed: '55555'
    },
    {
    name: '127823',
    address: '地址',
    seed: '55555'
    },
    {
    name: '128723',
    address: '地址',
    seed: '55555'
    },
    {
    name: '127823',
    address: '地址',
    seed: '55555'
    },
    {
    name: '1887223',
    address: '地址',
    seed: '55555'
    },
  ]
  @State isNavBar: boolean = true
  @Consume('moonPageStack') moonPageStack: NavPathStack
  // 应用窗口的高度
  @StorageProp('windowHeight') windowHeight: number = 0

  build() {
    Navigation(this.moonPageStack) {
      TopBuilder({
        title: 'Moon节点',
        isNavBar: this.isNavBar,
        showBackButton: false,
        showAddButton: true,
        onAdd: () => {
          this.pushToEdit()
        }
      })
      List({space: 7}) {
        ForEach(this.MoonList, (item: Moon) => {
          ListItem() {
            theListItem({
              title: item.name,
              subtitle: item.address,
              isSkip: true,
              isRowClick: true,
              onClickCheck: () => {
                this.pushToEdit(item)
              }
            })
          }.borderRadius(20)
          .backgroundColor($r('app.color.container_background'))
        }, (item: Moon) => `${item.name}${Date.now()}`)
      }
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

  pushToEdit(item?: Moon) {
    const params: netNavInfo = {
      isNavbar: this.isNavBar,
      isNew: item ? false : true,
      moon_info: item
    }
    this.moonPageStack.pushPathByName('EditMoonPage', params, false)
  }

}