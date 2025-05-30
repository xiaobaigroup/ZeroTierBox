import { Moon, nullMoon } from "../common/entities/Moon"
import { netNavInfo } from "../common/entities/NavInfo"
import { Node } from "../common/entities/Node"
import { theListItem } from "../components/ListItem"
import TopBuilder from "../components/TopBuilder"
import { Peer } from "../model/Peer"
import ZeroTierViewModel from "../service/ZeroTierViewModel"

function peerRoleToString(role: number) : ResourceStr {
  switch (role) {
    case 2:
      return $r("app.string.peer_role_planet");
    case 0:
      return  $r("app.string.peer_role_leaf");
    case 1:
      return $r("app.string.peer_role_moon");
  }
  return ""
}

@Component
export struct NodeList {

  @State NodeList: Peer[] = [

  ]
  @State isNavBar: boolean = true
  // 应用窗口的高度
  @StorageProp('windowHeight') windowHeight: number = 0
  async aboutToAppear() {
    this.NodeList = await ZeroTierViewModel.fetchPeers()
  }

  build() {
    Column() {
      TopBuilder({
        title: $r('app.string.menu_peers'),
        isNavBar: this.isNavBar,
        showBackButton: false,
      })
      List({space: 7}) {
        ForEach(this.NodeList, (item: Peer) => {
          ListItem() {
            theListItem({
              title: item.address.toString(),
              subtitle: peerRoleToString(item.role),
              subtitle1: `${item.versionMajor}:${item.versionMinor}:${item.versionRev}`,
              subtitle2: `${item.latency}ms`,
              subtitle3: item.paths?.find((p)=>p.perferred)?.address?.address ?? $r("app.string.peer_relay")
            })
          }.borderRadius(20)
          .backgroundColor($r('app.color.container_background'))
        }, (item: Node) => `${item.address}`)
      }
      .margin({top: 5})
      .contentEndOffset(56)
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
    }
    .margin({left: this.isNavBar ? 0 : 16, right: this.isNavBar ? 0 : 16})
  }


}