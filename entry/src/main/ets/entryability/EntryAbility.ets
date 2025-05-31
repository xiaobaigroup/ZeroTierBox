import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { AppState } from './AppState';
import { BusinessError, settings } from '@kit.BasicServicesKit';
import { deviceInfo } from '@kit.BasicServicesKit';
import ZeroTierViewModel from '../service/ZeroTierViewModel';
import { vpnExtension } from '@kit.NetworkKit';
import { ZTConfig } from '../service/Config';
import { PipManager } from '../common/utils/PipManager';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    ZeroTierViewModel.init(this.context)
    this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  async onWindowStageCreate(windowStage: window.WindowStage): Promise<void> {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    // 设置自动记忆最后关闭的窗口大小(仅2in1设备生效)
    try {
      await windowStage.setWindowRectAutoSave(true);
      hilog.info(0xFF00, "EntryAbility", 'Succeeded in setting window rect auto-save')
    } catch (exception) {
      hilog.error(0xFF00, "EntryAbility", 'Failed to set window rect auto-save. Cause code: %{public}s smessage: %{public}s', exception.code, exception.message)
    }

    windowStage.loadContent('pages/Index', async (err) => {

      vpnExtension.startVpnExtensionAbility({
        deviceId: "",
        bundleName: "org.xbstudio.zerotierbox",
        abilityName: "ZeroTierVpnAbility",
      })
      await ZTConfig.init()
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }

      // 设置标题栏 of the 2in1
      // windowClass.setWindowDecorVisible(false)
      // windowClass.setWindowTitleButtonVisible(false,false,false)
      // When the title bar is invisible, set the height of the title bar and control the height of the three buttons (full screen/restore, maximize, and close) in the upper right corner.
      // window.setWindowDecorHeight(64);

      // 初始化应用
      await AppState.init()
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
    });

    windowStage.getMainWindow().then((window: window.Window) => {
      // 通过主窗口UIContext创建typeNode节点
      let ctx = window.getUIContext();
      PipManager.getInstance().makeTypeNode(ctx)
    })

    // 获取应用主窗口
    let windowClass: window.Window = windowStage.getMainWindowSync();
    // 设置窗口全屏
    let isLayoutFullScreen = true;
    windowClass.setWindowLayoutFullScreen(isLayoutFullScreen).then(() => {
      console.info('Succeeded in setting the window layout to full-screen mode.');
    }).catch((err: BusinessError) => {
      console.error('Failed to set the window layout to full-screen mode. Cause:' + JSON.stringify(err));
    });

    // 获取布局避让遮挡的区域
    let type = window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR; // 以导航条避让为例
    let avoidArea = windowClass.getWindowAvoidArea(type);
    let bottomRectHeight = avoidArea.bottomRect.height; // 获取到导航条区域的高度
    AppStorage.setOrCreate('bottomRectHeight', px2vp(bottomRectHeight));

    type = window.AvoidAreaType.TYPE_SYSTEM; // 以状态栏避让为例
    avoidArea = windowClass.getWindowAvoidArea(type);
    let topRectHeight = avoidArea.topRect.height; // 获取状态栏区域高度
    AppStorage.setOrCreate('topRectHeight', px2vp(topRectHeight));

    // 注册监听函数，动态获取避让区域数据
    windowClass.on('avoidAreaChange', (data) => {
      if (data.type === window.AvoidAreaType.TYPE_SYSTEM) {
        let topRectHeight = data.area.topRect.height;
        AppStorage.setOrCreate('topRectHeight', px2vp(topRectHeight));
      } else if (data.type == window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR) {
        let bottomRectHeight = data.area.bottomRect.height;
        AppStorage.setOrCreate('bottomRectHeight', px2vp(bottomRectHeight));
      } else if (data.type == window.AvoidAreaType.TYPE_CUTOUT) {
        let leftAvoidWidth = data.area.leftRect.width
        AppStorage.setOrCreate('leftAvoidWidth', px2vp(leftAvoidWidth));
        hilog.info(0x0000, 'ZTWindowLog', '左侧避让宽度：%{public}i', px2vp(leftAvoidWidth))
      }
    });

    // 应用窗口初始高度和宽度
    let properties = windowClass.getWindowProperties()
    let rect = properties.windowRect
    let WindowHeight = rect.height
    let WindowWidth = rect.width
    hilog.info(0x0000, 'ZTWindowLog', '窗口高度：%{public}d 宽度：%{public}i', rect.height, rect.width)
    AppStorage.setOrCreate('windowHeight', px2vp(WindowHeight))
    AppStorage.setOrCreate('windowWidth', px2vp(WindowWidth))
    // 监听窗口大小变化
    try {
      windowClass.on('windowSizeChange', (data) => {
        console.info('#WindowChange Succeeded in enabling the listener for window size changes. Data: ' + JSON.stringify(data))
        AppStorage.setOrCreate('windowHeight', px2vp(data.height)) // 980px 约等于 512vp
        AppStorage.setOrCreate('windowWidth', px2vp(data.width))
      })
    } catch (exception) {
      console.error(`#EntryAbility Failed to enable the listener for window size changes. Cause code: ${exception.code}, message: ${exception.message}`)
    }

  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}