

export class UIConfig {
  currentViewContent: 'moon' | 'net' | 'node' | 'settings' | 'xb' | 'user' = 'net'
  // 模拟定位启用变量
  backgroundLocateModel: boolean = false
  // 模拟画中画启用变量
  backgroundPiPModel: boolean = false
  // 是否进行过通知授权
  isRequestNotification: boolean = false
  // 第一次打开
  isFirstStart: boolean = true
  // 背景模糊
  BackgroundBlurr: boolean = true
  currentLanguage: string = 'zh-CN'
  constructor() {
  }
}

@Observed
// use @StorageLink('appConfig')
export class AppState {
  static async init() {
    PersistentStorage.persistProp("uiConfig", new UIConfig())

  }

  // 清理数据 还原默认值
  static ResetConfig(){
    AppStorage.set("uiConfig",  new UIConfig())
    // TODO 还原其他配置

  }

}