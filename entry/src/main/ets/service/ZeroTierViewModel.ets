import { Network } from "../model/NetworkConfig";
import { MoonOrbit, MoonOrbitRepo } from "../repos/MoonOrbitRepo";
import { NetworkRepo } from "../repos/NetworkRepo";

export class ZeroTierViewModel{
  networkRepo = new NetworkRepo()
  moonOrbitRepo = new MoonOrbitRepo()

  async  init(context: Context){
    await this.networkRepo.init(context)
    await this.moonOrbitRepo.init(this.networkRepo.store)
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