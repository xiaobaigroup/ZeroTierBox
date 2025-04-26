import { HomePageMoreMenu } from "../entities/HomePageMoreMenu"

export const HomePageMoreMenuData = (): HomePageMoreMenu[] => {
  let result: HomePageMoreMenu[] = new Array()
  result = [
    new HomePageMoreMenu($r('sys.symbol.mobiledata'), 'node-list'),
    new HomePageMoreMenu($r('sys.symbol.worldclock'), 'moon-node'),
    new HomePageMoreMenu($r('sys.symbol.gearshape'), 'settings'),
    ]
  return result
}