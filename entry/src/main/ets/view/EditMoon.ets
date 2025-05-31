import { Moon, nullMoon } from "../common/entities/Moon"
import { netNavInfo } from "../common/entities/NavInfo"
import { ColumnCustomDialog } from "../components/CustomDialog"
import { theListItem } from "../components/ListItem"
import TopBuilder from "../components/TopBuilder"
import { PromptAction } from "@kit.ArkUI"
import { BusinessError, emitter } from "@kit.BasicServicesKit"
import ZeroTierViewModel from "../service/ZeroTierViewModel"
import { MoonOrbit } from "../repos/MoonOrbitRepo"
import { EventIds } from "../common/EventConstants"
import { FileUtils } from "../common/utils/FileUtils"
import { getResourceString } from "../common/utils/ResourceStringUtil"


// 系统路由
@Builder
export function EditMoonPageBuilder(name: string, param: netNavInfo) {
  EditMoon({moonInfo: param.moon_info})
}

@Component
export struct EditMoon {

  @Consume isNewMoon: boolean
  @Consume currentBp: string
  @State isNavBar: boolean = false
  @State enableSave: boolean = false
  @State fileMode: ResourceStr = ""
  @Consume isEnableIndexForegroundBlur: boolean
  @Consume('moonPageStack') moonPageStack: NavPathStack
  @State @Watch('onInfoChange') moonInfo: MoonOrbit = nullMoon
  @State @Watch('onInfoChange') lastMoonInfo: MoonOrbit = nullMoon
  aboutToAppear(): void {
    this.fileMode = this.moonInfo.fromFile ? 'file' : 'url'
  }
  build() {
    NavDestination() {
      TopBuilder({
        title: this.isNewMoon ? $r('app.string.add_moon_node') : $r('app.string.edit_moon_node'),
        isNavBar: this.isNavBar,
        showBackButton: !this.isNewMoon,
        onBack: () => {
          this.moonPageStack.pop(false)
        },
        showSaveButton: true,
        enableSave: this.enableSave,
        onSave: () => {
            this.SaveDialogController.open()
        }
      })
      List({space: 7}) {
        if (this.isNewMoon) {
          ListItem() { Text($r('app.string.join_path')) }
          ListItem() {
            Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Center, justifyContent: FlexAlign.SpaceAround }) {
              ForEach([
                { t: $r('app.string.import_via_url'), s: $r('sys.symbol.link'), id: 'url' },
                { t: $r('app.string.import_via_file'), s: $r('sys.symbol.doc'), id: 'file' },
              ], (n: [string, Resource], i: number) => {
                Column({space: 2}) {
                  SymbolGlyph(n['s'])
                  Text(n['t'])
                    .fontSize(this.currentBp == 'xs' || this.currentBp == 'sm' ? 14 : 16)
                    .fontWeight(n['id'] == this.fileMode ? FontWeight.Bold : FontWeight.Medium)
                    .fontColor(n['id'] == this.fileMode ? $r('sys.color.font_primary') : $r('sys.color.font_secondary'))
                }
                .height(56)
                .width('90%')
                .borderRadius(18)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .backgroundColor(n['id'] == this.fileMode ? $r('app.color.bar_background') : $r('app.color.back'))
                .onClick(() => {
                  animateTo({
                    duration: 300,
                    iterations: 1,
                    playMode: PlayMode.Normal,
                    curve:Curve.Friction,
                  }, () => {
                    this.fileMode = n["id"]
                    if (i == 0) {
                      this.moonInfo.fromFile = false
                      // 从URL
                    } else {
                      this.moonInfo.fromFile = true
                      FileUtils.openFile(getContext(this)).then((f)=>{
                          ZeroTierViewModel.loadMoonFile(f)
                      })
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
        if(!this.moonInfo.fromFile){
          // 地址 & 种子
          ListItem() {
            Column({space: 7}) {
              Text($r('app.string.moon_world_id'))
              TextInput({text: $$this.moonInfo.moonWorldId, placeholder: `${getResourceString($r('app.string.input'), this)}${getResourceString($r('app.string.moon_world_id'), this)}...`})
              Text($r('app.string.moon_seed'))
              TextInput({text: $$this.moonInfo.moonSeed, placeholder: `${getResourceString($r('app.string.input'), this)}${getResourceString($r('app.string.moon_seed'), this)}...`})
            }
            .alignItems(HorizontalAlign.Start)
          }
        }

        if (!this.isNewMoon) {
          // 删除此节点
          ListItem() {
            theListItem({
              title: $r('app.string.delete_node'),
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
        this.moonInfo = params.moon_info ? params.moon_info : nullMoon
        this.lastMoonInfo = params.moon_info ? params.moon_info : nullMoon
        console.log('EditMoon 编辑网络页接收的params：', JSON.stringify(params))
      } catch (e) {
        console.log(`EditMoon Navigate onReady catch exception: ${JSON.stringify(e)}`)
      }
    })
    .onBackPressed(() => {
      this.moonPageStack.pop(false)
      return true
    })
  }

  deleteCurrent() {
    let uiContext = this.getUIContext();
    let promptAction: PromptAction = uiContext.getPromptAction();
    try {
      promptAction.showDialog({
        title: $r('app.string.delete_node_'),
        buttons: [
          {
            text: $r('app.string.delete'),
            color: '#ffff0000'
          },
          {
            text: $r('app.string.cancel'),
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
  async onAccept() {
    await ZeroTierViewModel.addOrUpdateMoonOrbit(this.moonInfo)
    emitter.emit({eventId: EventIds.FetchMoons})
    emitter.emit({eventId: EventIds.CloseModel})
    this.moonPageStack.pop(true)
  }
  /**取消保存Moon节点*/
  onCancel() {

  }
  /**删除Moon节点*/
  async onDelete() {
    await ZeroTierViewModel.delMoonOrbit(this.moonInfo)
    emitter.emit({eventId: EventIds.FetchMoons})
    emitter.emit({eventId: EventIds.CloseModel})
    this.moonPageStack.pop(true)
  }
  SaveDialogController: CustomDialogController = new CustomDialogController({
    builder: ColumnCustomDialog({
      isNew: this.isNewMoon,
      theDialogTitle: $r('app.string.save_current_node'),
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