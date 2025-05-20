

@Component
export struct ButtonBuilder {
  icon_primary: ResourceColor = $r('sys.color.icon_primary')
  icons: Resource = $r('sys.color.icon_primary')
  onCheck: () => void = () => {}


  build() {
    Button({ type: ButtonType.Circle, stateEffect: true }) {
      SymbolGlyph(this.icons)
        .fontSize($r('app.float.button_icons_font_size'))
        .fontColor([this.icon_primary])
    }
    .width($r('app.float.button_size'))
    .height($r('app.float.button_size'))
    .backgroundColor($r('app.color.settings_container_background'))
    .onClick(() => {
      this.onCheck()
    })
  }
}