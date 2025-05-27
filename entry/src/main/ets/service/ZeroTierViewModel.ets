import SocketProxyService from "../ipc/SocketProxyService";
import { Network } from "../model/NetworkConfig";
import { MoonOrbit, MoonOrbitRepo } from "../repos/MoonOrbitRepo";
import { NetworkRepo } from "../repos/NetworkRepo";
import { Context } from "@kit.AbilityKit";
import { VirtualNetworkConfig } from "../sdk/VirtualNetworkConfig";
import { JSON } from "@kit.ArkTS";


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
    SocketProxyService.startNetwork(net.networkId, (res)=>{
      callback()
      if(res){
        this.orbitNetworks()
      }
    })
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
  async fetchPeers(){
   return await SocketProxyService.getPeers()
  }
  async addOrUpdateNetwork(net: Network){
     await this.networkRepo.addOrUpdate(net)
  }
  async addOrUpdateMoonOrbit(moon: MoonOrbit){
    await this.moonOrbitRepo.addOrUpdate(moon)
    await SocketProxyService.orbit(moon.moonWorldId, moon.moonSeed)
  }
  async delNetwork(net: Network){
    await this.networkRepo.delete(net.networkId)
  }
  async orbitNetworks(){
    let moonList = await this.fetchMoonOrbitList()
    for (let moon of moonList){
      await SocketProxyService.orbit(moon.moonWorldId, moon.moonSeed)
    }
  }

  async delMoonOrbit(net: MoonOrbit){
    await this.moonOrbitRepo.delete(net.moonWorldId)
  }
}

export default new ZeroTierViewModel()