import { socket } from '@kit.NetworkKit';
import {  RpcResult, ZeroTierRpcType } from './RpcRequest';
import { JSON, util } from '@kit.ArkTS';
import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import { ShowNetworkStatus, VirtualNetworkConfig, VirtualNetworkStatus } from '../sdk/VirtualNetworkConfig';
import { Peer } from '../model/Peer';
import { Network } from '../model/NetworkConfig';


export class  SocketProxyService {
  context?: common.Context
  init(context: common.Context) {
    this.context = context
  }
  async updateZTConfig(filePath: string, route: boolean, ipv6: boolean, custom: boolean): Promise<number>{
    let json = await this.sendMessageRequest(ZeroTierRpcType.UpdateZTConfig, [filePath, route, ipv6, custom])
    return json as number
  }
  async startNetwork(net: Network, ipv6: boolean, callback:(result: boolean) => void):Promise<boolean>{
    await this.callbackRequest(ZeroTierRpcType.StartNetwork, [JSON.stringify(net), ipv6], async (result: string)=>{
      const json = JSON.parse(result) as RpcResult
      console.log("StartNetwork", json.result)
      const message = await ShowNetworkStatus(this.context!, json["result"] as number)
      if (json["result"] == VirtualNetworkStatus.NETWORK_STATUS_OK){
        callback(true)
      } else {
        callback(false)
      }
      promptAction.showToast({message:  message?.replace("%1$s", net.networkId), duration: 2000})
    })
    return true
  }
  async onEvent(changed: (status: string, networkId: string)=>void):Promise<boolean>{
    await this.callbackRequest(ZeroTierRpcType.OnEvent, [], (result: string)=>{
      const json = JSON.parse(result) as RpcResult
      changed(json["key"] as string, json["value"] as string)
    })
    return true
  }
  async stopNetwork(networkId: string): Promise<boolean>{
    let json = await this.sendMessageRequest(ZeroTierRpcType.StopNetWork, [networkId])
    return json as boolean
  }
  async getNetworkConfig(networkId: string): Promise<VirtualNetworkConfig | undefined>{
    try {
      let json = await this.sendMessageRequest(ZeroTierRpcType.GetNetworkConfig, [networkId])
      console.log("GetNetworkConfig: ", json);
      return JSON.parse(json as string) as VirtualNetworkConfig
    }catch (e) {
      promptAction.showToast({message: e.message})
      return;
    }
  }
  async orbit(moonWorldId: string, moonSeed: string): Promise<number>{
    let json = await this.sendMessageRequest(ZeroTierRpcType.Orbit, [moonWorldId, moonSeed])
    return json as number
  }
  async getPeers(): Promise<Peer[]>{
    let json = await this.sendMessageRequest(ZeroTierRpcType.GetPeers, [])
    return JSON.parse(json as string) as Peer[]
  }
  async getNodeStatus(nodeId: string): Promise<number>{
    let json = await this.sendMessageRequest(ZeroTierRpcType.GetNodeStatus, [nodeId])
    return json as number
  }
  async GetNetworkConfigs(): Promise<VirtualNetworkConfig[]>{
    let json = await this.sendMessageRequest(ZeroTierRpcType.GetNetworkConfigs, [])
    return JSON.parse(json as string) as VirtualNetworkConfig[]
  }

  async sendMessageRequest(
    method: number,
    params: (string| number | boolean) [] = []
  ): Promise<string| number | boolean | undefined>{
    return new Promise(async (resolve, reject)=>{
      let client: socket.LocalSocket = socket.constructLocalSocketInstance();
      let messageBuffer = ""
      client.on('message', async (value: socket.LocalSocketMessageInfo) => {
        let text = new util.TextDecoder()
        let result = text.decodeToString(new Uint8Array(value.message))
        try {
          let json = JSON.parse(messageBuffer + result) as RpcResult
          resolve(json.result)
          if(json.error){
            console.error("socketService proxy error: ",json.error)
          }
          client.close();
        } catch (e) {
          messageBuffer += result
        }
      })
      client.on("error", ()=>{
        console.log("socketService proxy error" )
        promptAction.showToast({message:"ipc服务失败"})
        reject("失败")
      })
      const socketPath = this.context?.filesDir + '/ipc_socket'

      client.connect({address: { address: socketPath }, timeout:1000}).then(async ()=>{
        client.send({ data: JSON.stringify({method, params}) });
      }).catch((e:Error)=>{
        promptAction.showToast({message:"ipc服务连接失败: "+ e.message})
        console.log("socketService error", e.message)
        reject(e)
      });
    })
  }

  async callbackRequest(
    method: number,
    params: (string| number | boolean) [] = [],
    callBack:(message:string)=>void
  ): Promise<()=>void>{
    return new Promise(async (resolve, reject)=>{
      let tcp: socket.LocalSocket = socket.constructLocalSocketInstance();
      tcp.on('message', (value: socket.LocalSocketMessageInfo) => {
        let text = new util.TextDecoder()
        callBack(text.decodeToString(new Uint8Array(value.message)))
      })
      tcp.on('error', (e:Error) => {
        console.log("socketService error", e.message)
        reject("失败")
      });
      const socketPath = this.context?.filesDir + '/ipc_socket'
      tcp.connect({address: { address: socketPath }, timeout:3000}).then(()=>{
        tcp.send({ data: JSON.stringify({method, params}) });
        resolve(()=>{
          tcp.close()
        })
      }).catch((e:Error)=>{
        console.log("socketService error", e.message)
        reject(e)
      });
    })
  }
}

export default new SocketProxyService()