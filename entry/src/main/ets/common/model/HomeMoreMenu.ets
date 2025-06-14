import { HomePageMoreMenu } from "../entities/HomePageMoreMenu"

export const HomePageMoreMenuData = (): HomePageMoreMenu[] => {
  let result: HomePageMoreMenu[] = new Array()
  result = [
    new HomePageMoreMenu($r('sys.symbol.mobiledata'), $r('app.string.menu_peers'), 'node'),
    new HomePageMoreMenu($r('sys.symbol.worldclock'), $r('app.string.network_detail'), 'net'),
    new HomePageMoreMenu($r('sys.symbol.worldclock'), $r('app.string.moon_node'), 'moon'),
    new HomePageMoreMenu($r('sys.symbol.gearshape'), $r('app.string.settings'), 'settings'),
    new HomePageMoreMenu($r('sys.symbol.hand_thumbsup'), $r('app.string.xb_studio'), 'xb'),
    ]
  return result
}