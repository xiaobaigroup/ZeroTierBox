import { Moon, nullMoon } from "../common/entities/Moon"
import { netNavInfo } from "../common/entities/NavInfo"
import { Network, nullNetwork } from "../common/entities/Network"
import { ColumnCustomDialog } from "../components/CustomDialog"
import { theListItem } from "../components/ListItem"
import TopBuilder from "../components/TopBuilder"
import { PromptAction } from "@kit.ArkUI"
import { BusinessError } from "@kit.BasicServicesKit"


// 系统路由
@Builder
export function EditMoonPageBuilder(name: string, param: Object) {
  EditMoon()
}

@Component
export struct EditMoon {

  @Consume isNewMoon: boolean
  @Consume currentBp: string
  @State isNavBar: boolean = false
  @State enableSave: boolean = false
  @Consume isEnableIndexForegroundBlur: boolean
  @Consume('moonPageStack') moonPageStack: NavPathStack
  @State @Watch('onInfoChange') moonInfo: Moon = nullMoon
  @State @Watch('onInfoChange') lastMoonInfo: Moon = nullMoon

  build() {
    NavDestination() {
      TopBuilder({
        title: this.isNewMoon ? '添加Moon节点' : '编辑Moon节点',
        isNavBar: this.isNavBar,
        showBackButton: !this.isNewMoon,
        onBack: () => {
          this.moonPageStack.pop(true)
        },
        showSaveButton: true,
        enableSave: this.enableSave,
        onSave: () => {

        }
      })
      List({space: 7}) {
        if (this.isNewMoon) {
          ListItem() { Text('添加方式') }
          ListItem() {
            Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Center, justifyContent: FlexAlign.SpaceAround }) {
              ForEach([
                { t: '从URL添加', s: $r('sys.symbol.link') },
                { t: '从本地文件添加', s: $r('sys.symbol.doc') },
              ], (n: [string, Resource], i: number) => {
                Column({space: 2}) {
                  SymbolGlyph(n['s'])
                  Text(n['t'])
                    .fontSize(this.currentBp == 'xs' || this.currentBp == 'sm' ? 14 : 16)
                    .fontWeight(n['t'] == '从URL添加' ? FontWeight.Bold : FontWeight.Medium)
                    .fontColor(n['t'] == '从URL添加' ? $r('sys.color.font_primary') : $r('sys.color.font_secondary'))
                }
                .height(56)
                .width('90%')
                .borderRadius(18)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .backgroundColor(n['t'] == '从URL添加' ? $r('app.color.container_background') : $r('app.color.back'))
                .onClick(() => {
                  animateTo({
                    duration: 300,
                    iterations: 1,
                    playMode: PlayMode.Normal,
                    curve:Curve.Friction,
                  }, () => {
                    if (i == 0) {
                      // 从URL

                    } else {
                      // 从文件

                    }
                  })
                })
              })
            }.height(60)
            .borderRadius(20)
            .padding({left: 2, right: 2})
            .backgroundColor($r('app.color.back'))
          }
        }
        // 地址 & 种子
        ListItem() {
          Column({space: 7}) {
            Text('Moon地址')
            TextInput({text: $$this.moonInfo.address, placeholder: '请输入Moon地址...'})
            Text('Moon种子')
            TextInput({text: $$this.moonInfo.seed, placeholder: '请输入Moon种子...'})
          }
          .alignItems(HorizontalAlign.Start)
        }
        if (!this.isNewMoon) {
          // 删除此节点
          ListItem() {
            theListItem({
              title: '删除此节点',
              isSkip: true,
              titleColor: Color.Red,
              isRowClick: true,
              onClickCheck: () => {
                this.deleteCurrent()
              }
            })
          }.borderRadius(20)
          .width('100%').height(56)
          .backgroundColor($r('app.color.container_background'))
        }
      }
      .width('100%')
      .layoutWeight(1)
      .contentEndOffset(56)
      .scrollBar(BarState.Off)
      .alignListItem(ListItemAlign.Start)
    }
    .hideToolBar(true)
    .hideTitleBar(true)
    .backgroundColor($r('app.color.background'))
    .onReady(async (ctx: NavDestinationContext) => {
      // 接收信息
      try {
        const params: netNavInfo = ctx?.pathInfo?.param as netNavInfo
        this.isNavBar = params.isNavbar
        this.isNewMoon = params.isNew as boolean
        this.moonInfo = params.moon_info ? params.moon_info as Moon : nullMoon
        this.lastMoonInfo = params.moon_info ? params.moon_info as Moon : nullMoon
        console.log('EditMoon 编辑网络页接收的params：', JSON.stringify(params))
      } catch (e) {
        console.log(`EditMoon Navigate onReady catch exception: ${JSON.stringify(e)}`)
      }
    })
    .onBackPressed(() => {
      this.moonPageStack.pop(true)
      return true
    })
  }

  deleteCurrent() {
    let uiContext = this.getUIContext();
    let promptAction: PromptAction = uiContext.getPromptAction();
    try {
      promptAction.showDialog({
        title: '是否删除本节点',
        buttons: [
          {
            text: '删除',
            color: '#ffff0000'
          },
          {
            text: '取消',
            color: $r('app.color.button_icon')
          }
        ]
      }, (err, data) => {
        if (err) {
          console.error('EditMoon #onClickCheck showDialog err: ' + err);
          return;
        }
        if (data.index == 0) {
          // 删除
          this.onDelete()
        } else {
          // 取消
        }
        console.info('EditMoon #onClickCheck showDialog success callback, click button: ' + data.index);
      })
    } catch (error) {
      let message = (error as BusinessError).message
      let code = (error as BusinessError).code
      console.error(`EditMoon #onClickCheck showActionMenu args error code is ${code}, message is ${message}`)
    }
  }

  onInfoChange() {
    console.log('EditMoon#onInfoChange 节点：', JSON.stringify(this.moonInfo))
    console.log('EditMoon#onInfoChange 保存的节点：', JSON.stringify(this.lastMoonInfo))
    if (this.moonInfo !== this.lastMoonInfo && this.moonInfo !== nullMoon && this.lastMoonInfo !== nullMoon) {
      this.enableSave = true
      console.log('EditMoon#onInfoChange 是否编辑节点：', this.enableSave)
    } else {
      this.enableSave = false
      console.log('EditMoon#onInfoChange 是否编辑节点：', this.enableSave)
    }
  }

  /**保存Moon节点*/
  onAccept() {

  }
  /**取消保存Moon节点*/
  onCancel() {

  }
  /**删除Moon节点*/
  onDelete() {

  }
  SaveDialogController: CustomDialogController = new CustomDialogController({
    builder: ColumnCustomDialog({
      isNew: this.isNewMoon,
      theDialogTitle: '是否保存当前Moon节点',
      confirm: ()=> { this.onAccept() },
      cancel: ()=> { this.onCancel() },
      delete: () => { this.onDelete() }
    }),
    onWillDismiss: (dismissDialogAction: DismissDialogAction) => {
      // 1、PRESS_BACK    点击三键back、左滑/右滑、键盘ESC。
      // 2、TOUCH_OUTSIDE    点击遮障层时
      // 3、CLOSE_BUTTON    点击关闭按钮
      if (dismissDialogAction.reason === DismissReason.TOUCH_OUTSIDE) {
        // 点击遮蔽层不响应，防误触
      } else {
        // 完成任务后主动通过dismiss主动关闭对话框
        dismissDialogAction.dismiss()
        // 关闭背景模糊
        this.isEnableIndexForegroundBlur = false
      }
    },
  })

}