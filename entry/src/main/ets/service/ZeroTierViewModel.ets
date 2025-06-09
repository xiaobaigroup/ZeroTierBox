import SocketProxyService from "../ipc/SocketProxyService";
import { Network } from "../model/NetworkConfig";
import { MoonOrbit, MoonOrbitRepo } from "../repos/MoonOrbitRepo";
import { NetworkRepo } from "../repos/NetworkRepo";
import { Context } from "@kit.AbilityKit";
import { VirtualNetworkConfig } from "../sdk/VirtualNetworkConfig";
import { promptAction } from "@kit.ArkUI";
import { fileIo } from "@kit.CoreFileKit";
import { Constants } from "../common/Constans";
import { ZTConfig } from "./Config";
import { util } from "@kit.ArkTS";
import { uint8ArrayToHex } from "../common/utils/FileUtils";
import { rcp } from "@kit.RemoteCommunicationKit";
import { emitter } from "@kit.BasicServicesKit";
import { EventIds } from "../common/EventConstants";

const  MOON_FILE_HEADER = new Uint8Array([0x7f])
const  PLANET_FILE_HEADER = new Uint8Array([0x01])

export class ZeroTierViewModel{
  networkRepo = new NetworkRepo()
  moonOrbitRepo = new MoonOrbitRepo()
  context?: Context
  currentNetwork?: Network
  async init(context: Context){
    this.context = context
    SocketProxyService.init(context)
    await this.networkRepo.init(context)
    await this.moonOrbitRepo.init(this.networkRepo.store)
  }
  async startNetwork(net: Network, callback:()=>void){
    this.currentNetwork = net
    const ztConfig = AppStorage.get<ZTConfig>("ztConfig") ?? new ZTConfig()
    await this.updateZt(ztConfig)
    await SocketProxyService.startNetwork(net, ztConfig.disableIPv6, (res)=>{
      callback()
      if(res){
        this.updateNetwork(net)
        this.orbitNetworks()
      }
    })
  }
  async stopNetwork(net: Network){
    await SocketProxyService.stopNetwork(net.networkId)
    this.currentNetwork = undefined
  }
  getNetworkConfig(net: Network): Promise<VirtualNetworkConfig | undefined>{
    return SocketProxyService.getNetworkConfig(net.networkId);
  }
  async updateZt(ztConfig: ZTConfig){
    await SocketProxyService.updateZTConfig(this.context!.filesDir, this.currentNetwork?.networkConfig?.routeViaZeroTier ?? false, ztConfig.disableIPv6, ztConfig.customPlanet )
  }
  async updateNetwork(net: Network){
    let vn = await this.getNetworkConfig(net);
    if(vn?.name != net.networkName){
      net.networkName = vn?.name ?? undefined
      net.networkConfig.assignedAddresses = vn?.assignedAddresses ?? []
      await this.addOrUpdateNetwork(net)
    }
    emitter.emit({eventId: EventIds.FetchNetworks})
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
    const moonWorldId = parseInt(moon.moonWorldId, 16);
    const moonSeed = parseInt(moon.moonSeed, 16);
    if(!(0 <= moonWorldId && moonWorldId <= 0xffffffffff)){
      const message = await this.context!.resourceManager.getStringValue($r("app.string.moon_world_id_wrong_format"))
      promptAction.showToast({message: message})
      return
    }
    if(!(0 <= moonSeed && moonSeed <= 0xffffffffff)){
      const message = await this.context!.resourceManager.getStringValue($r("app.string.moon_seed_wrong_format"))
      promptAction.showToast({message: message})
      return
    }
    if(moon.fromFile){
      const file =  moon.cacheFilePath(this.context!)
      const temp =  moon.tempFilePath(this.context!)
      try {
        await fileIo.moveFile(temp, file)
      }catch (e) {
        const message = await this.context!.resourceManager.getStringValue($r("app.string.cannot_open_moon"))
        promptAction.showToast({message: message})
      }
    }
    await this.moonOrbitRepo.addOrUpdate(moon)
    const message = await this.context!.resourceManager.getStringValue($r("app.string.moon_orbit_add_success"))
    promptAction.showToast({message: message})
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
  async loadMoonFile(file: string | undefined){
    const temp =  this.context!.filesDir +"/"+ Constants.FILE_TEMP
    try {
      await fileIo.copyFile(file, temp)
      const moonWordId = await this.checkTempMoonFile(temp)
      if (!moonWordId) {
        const message = await this.context!.resourceManager.getStringValue($r("app.string.moon_wrong_file_format"))
        promptAction.showToast({message: message})
        return;
      }
      this.addOrUpdateMoonOrbit(new MoonOrbit(moonWordId, moonWordId, true))
    }catch (e) {
      const message = await this.context!.resourceManager.getStringValue($r("app.string.cannot_open_moon"))
      promptAction.showToast({message: message})
    }


  }
  async downPlanetUrl(url: string){
    const session = rcp.createSession()

    try {
      const res = await session.get(url)
      if(res.body != null){
        const temp =  this.context!.filesDir +"/"+ Constants.FILE_TEMP
        const tempFile = await fileIo.open(temp, fileIo.OpenMode.WRITE_ONLY | fileIo.OpenMode.CREATE | fileIo.OpenMode.TRUNC)
        fileIo.write(tempFile.fd, res.body)
      }
      const result = await this.dealTempPlanetFile()
      if (!result) {
        const message = await this.context!.resourceManager.getStringValue($r("app.string.planet_wrong_format"))
        promptAction.showToast({message: message})
        return;
      }
      const message = await this.context!.resourceManager.getStringValue($r("app.string.set_planet_succ"))
      promptAction.showToast({message: message})
    }catch (e) {
      const message = await this.context!.resourceManager.getStringValue($r("app.string.cannot_download_planet_file"))
      promptAction.showToast({message: message})
    }


  }
  async loadPlanetFile(file:string | undefined){
    const temp =  this.context!.filesDir +"/"+ Constants.FILE_TEMP
    await fileIo.copyFile(file, temp)
    try {
      const result = await this.dealTempPlanetFile()
      if (!result) {
        const message = await this.context!.resourceManager.getStringValue($r("app.string.planet_wrong_format"))
        promptAction.showToast({message: message})
        return;
      }
      const message = await this.context!.resourceManager.getStringValue($r("app.string.set_planet_succ"))
      promptAction.showToast({message: message})
    }catch (e) {
      const message = await this.context!.resourceManager.getStringValue($r("app.string.cannot_open_planet"))
      promptAction.showToast({message: message})
    }
  }
  async dealTempPlanetFile() {
    // Plant 文件校验
    const temp =  this.context!.filesDir +"/"+ Constants.FILE_TEMP
    const buffer = new Uint8Array(PLANET_FILE_HEADER.length)
    const file = await fileIo.open(temp, fileIo.OpenMode.READ_ONLY)
    const count = await fileIo.read(file.fd, buffer.buffer)

    if (count != PLANET_FILE_HEADER.length) {
      return false;
    }
    // 校验
    if (buffer[0] != PLANET_FILE_HEADER[0]) {
      return false;
    }
    fileIo.moveFile(temp, this.context?.filesDir + "/"+ Constants.FILE_CUSTOM_PLANET)
    return true
  }

  async checkTempMoonFile(filePath:string): Promise<string| undefined>{
    const file = await fileIo.open(filePath, fileIo.OpenMode.READ_ONLY)
    const dataLen = MOON_FILE_HEADER.length + 8
    const buffer = new Uint8Array(dataLen)
    const count = await fileIo.read(file.fd, buffer.buffer)
    if(count != dataLen){
      return ;
    }
    if (buffer[0] != MOON_FILE_HEADER[0]) {
      return ;
    }
    const hex = uint8ArrayToHex(buffer.slice(MOON_FILE_HEADER.length, dataLen))
    return hex
  }
  fetchActivated(): Promise<Network>{
    return this.networkRepo.fetchLastActivated()
  }
  async active(net: Network){
    try {
      net.lastActivated = true
      await this.networkRepo.active(net)
    }catch (e) {
      promptAction.showToast({message: e.message})
    }

  }


}



export default new ZeroTierViewModel()