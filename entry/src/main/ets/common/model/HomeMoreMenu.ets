import { HomePageMoreMenu } from "../entities/HomePageMoreMenu"

export const HomePageMoreMenuData = (): HomePageMoreMenu[] => {
  let result: HomePageMoreMenu[] = new Array()
  result = [
    new HomePageMoreMenu($r('sys.symbol.mobiledata'), '节点列表', 'node'),
    new HomePageMoreMenu($r('sys.symbol.worldclock'), '网络信息', 'net'),
    new HomePageMoreMenu($r('sys.symbol.worldclock'), 'Moon节点', 'moon'),
    // new HomePageMoreMenu($r('sys.symbol.gearshape'), '设置', '_settings'),
    ]
  return result
}