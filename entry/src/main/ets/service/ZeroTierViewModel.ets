import SocketProxyService from "../ipc/SocketProxyService";
import { Network } from "../model/NetworkConfig";
import { MoonOrbit, MoonOrbitRepo } from "../repos/MoonOrbitRepo";
import { NetworkRepo } from "../repos/NetworkRepo";
import { Context } from "@kit.AbilityKit";
import { VirtualNetworkConfig } from "../sdk/VirtualNetworkConfig";


export class ZeroTierViewModel{
  networkRepo = new NetworkRepo()
  moonOrbitRepo = new MoonOrbitRepo()
  context?: Context = undefined

  async init(context: Context){
    SocketProxyService.init(context)
    await this.networkRepo.init(context)
    await this.moonOrbitRepo.init(this.networkRepo.store)
  }
  startNetwork(net: Network, callback:()=>void){
    SocketProxyService.startNetwork(net.networkId, callback)
  }
  stopNetwork(net: Network){
    SocketProxyService.stopNetwork(net.networkId)
  }
  getNetworkConfig(net: Network): Promise<VirtualNetworkConfig | undefined>{
    return SocketProxyService.getNetworkConfig(net.networkId);
  }

  fetchNetworkList(){
    return this.networkRepo.queryAll()
  }
  fetchMoonOrbitList(){
    return this.moonOrbitRepo.queryAll()
  }
  async addOrUpdateNetwork(net: Network){
     await this.networkRepo.addOrUpdate(net)
  }
  async addOrUpdateMoonOrbit(net: MoonOrbit){
    await this.moonOrbitRepo.addOrUpdate(net)
  }
  async delNetwork(net: Network){
    await this.networkRepo.delete(net.networkId)
  }
  async delMoonOrbit(net: MoonOrbit){
    await this.moonOrbitRepo.delete(net.moonWorldId)
  }
}

export default new ZeroTierViewModel()