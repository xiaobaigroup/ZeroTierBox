import { Network } from "../model/NetworkConfig";
import { NetworkRepo } from "../repos/NetworkRepo";

export class ZeroTierViewModel{
  networkRepo = new NetworkRepo()

  async  init(context: Context){
    await this.networkRepo.init(context)
  }
  fetchNetworkList(){
    return this.networkRepo.queryAll()
  }
  async addOrUpdateNetwork(net: Network){
     await this.networkRepo.addOrUpdate(net)
  }
  async delNetwork(net: Network){
    await this.networkRepo.delete(net.networkId)
  }
}

export default new ZeroTierViewModel()