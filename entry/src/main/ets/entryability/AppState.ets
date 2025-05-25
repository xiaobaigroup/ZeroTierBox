

export class UIConfig {
  // 背景模糊
  BackgroundBlurr: boolean = true
  currentViewContent: 'moon' | 'net' | 'node' | 'settings' = 'net'
  constructor() {
  }
}

@Observed
// use @StorageLink('appConfig')
export class AppState {
  static async init(){
    PersistentStorage.persistProp("uiConfig", new UIConfig())

  }

  // 清理数据 还原默认值
  static ResetConfig(){
    AppStorage.set("uiConfig",  new UIConfig())
    // TODO 还原其他配置

  }

}