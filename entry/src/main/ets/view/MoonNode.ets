import { Moon, nullMoon } from "../common/entities/Moon"
import { netNavInfo } from "../common/entities/NavInfo"
import { theListItem } from "../components/ListItem"
import TopBuilder from "../components/TopBuilder"

@Component
export struct MoonNode {

  @State MoonList: Moon[] = [
    {
      name: '123',
      address: '地址',
      seed: '55555',
      config_area: 'out'
    },
    {
      name: '1253',
      address: '地址',
      seed: '55555',
      config_area: 'in'
    },
  ]
  @State isNavBar: boolean = true
  @State currentMoonNode: Moon = nullMoon
  @Consume('moonPageStack') moonPageStack: NavPathStack
  // 应用窗口的高度
  @StorageProp('windowHeight') windowHeight: number = 0

  build() {
    Navigation(this.moonPageStack) {
      TopBuilder({
        title: 'Moon节点',
        isNavBar: this.isNavBar,
        showBackButton: false,
        showAddButton: !this.isNavBar,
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
              theId: item.name,
              theRadioGroup: 'Moon',
              currentRadio: this.currentMoonNode.name,
              subtitle1: `配置文件：${item.config_area == 'out' ? '外部文件' : '内部文件'}`,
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
        }, (item: Moon) => `${item.name}${Date.now()}`)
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
    .customNavContentTransition((from: NavContentInfo, to: NavContentInfo, operation: NavigationOperation)=>{
      return {
        onTransitionEnd: (isSuccess: boolean) => {},
        timeout: 10,
        // 转场开始时系统调用该方法，并传入转场上下文代理对象
        transition: (transitionProxy: NavigationTransitionProxy) => {
          animateTo({ onFinish: () => {transitionProxy.finishTransition()}},() => { })
        }
      }
    })
  }

  pushToEdit(item?: Moon) {
    const params: netNavInfo = {
      isNavbar: this.isNavBar,
      isNew: item ? false : true,
      moon_info: item
    }
    this.moonPageStack.pushPathByName('EditMoonPage', params, true)
  }

}