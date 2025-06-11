import { socket } from '@kit.NetworkKit';
import { RpcRequest, ZeroTierRpcType } from './RpcRequest';
import { JSON, util } from '@kit.ArkTS';
import json from '@ohos.util.json';
import { common, Context } from '@kit.AbilityKit';
import libzerotier from 'libzerotierbox.so';
import VpnService, { RouteInfo, VpnConfig } from '../service/VpnService';
import { Network, NetworkConfig } from '../model/NetworkConfig';
import { VirtualNetworkConfig } from '../sdk/VirtualNetworkConfig';

export class  SocketStubService{
  server: socket.LocalSocketServer = socket.constructLocalSocketServerInstance();
  clientPool: Map<number, socket.LocalSocketConnection>
  context: Context
  vpnStarted: boolean = false;
  constructor(context: Context) {
    this.context = context
    this.clientPool = new Map()
  }
  async onRemoteMessageRequest(client: socket.LocalSocketConnection, message: socket.LocalSocketMessageInfo): Promise<void>{
    let decoder = new util.TextDecoder()
    let request = json.parse(decoder.decodeToString(new Uint8Array(message.message))) as RpcRequest
    let code = request.method
    let params = request.params
    console.log("onRemoteMessageRequest: ", code, params);
    if (code == ZeroTierRpcType.StartNetwork){
        this.startVpn(params[0] as string, params[1] as boolean, async  (status)=>{
          console.log("StartNetwork: ", status);
          await this.sendClient(client, JSON.stringify({result: status}))
        })
    } else if (code == ZeroTierRpcType.OnEvent)
    {
      libzerotier.OnEvent((key, value) => {
        this.sendClient(client, JSON.stringify({key,value}))
      })
    }
    else {
      switch (code){
        case ZeroTierRpcType.UpdateZTConfig : {
          libzerotier.UpdateZeroTier(params[0] as string,params[1] as boolean, params[2] as boolean, params[3] as boolean)
          this.sendClient(client, JSON.stringify({result: true}))
          break;
        }
        case ZeroTierRpcType.StopNetWork : {
          await this.stopVpn(params[0] as string)
          this.sendClient(client, JSON.stringify({result: true}))
          break;
        }
        case ZeroTierRpcType.GetPeers : {
          try {
            const config = libzerotier.GetPeers()
            this.sendClient(client, JSON.stringify({result: config}))
          } catch (e) {
            this.sendClient(client, JSON.stringify({result: "", error: e.message}))
          }
          break;
        }
        case ZeroTierRpcType.Orbit :{
          try {
            const config = libzerotier.Orbit(params[0] as string, params[1] as string)
            this.sendClient(client, JSON.stringify({result: config}))
          } catch (e) {
            this.sendClient(client, JSON.stringify({result: "", error: e.message}))
          }
          break;
        }
        case ZeroTierRpcType.GetNetworkConfig : {
          const config = libzerotier.GetVirtualNetworkConfig(params[0] as string)
          this.sendClient(client, JSON.stringify({result: config}))
          break;
        }
        case ZeroTierRpcType.GetNodeStatus : {
          const status = libzerotier.GetNodeStatus(params[0] as string)
          this.sendClient(client,JSON.stringify({result: status}))
          break;
        }
        case ZeroTierRpcType.GetNetworkConfigs : {
          const configs = libzerotier.GetNetworkConfigs()
          this.sendClient(client, JSON.stringify({result: configs}))
          break;
        }
      }
    }
    console.debug("socketService stub request", JSON.stringify(request))
  }

  async sendClient(client: socket.LocalSocketConnection, message: string){
    await client.send({data: message, encoding:"utf-8"})
  }
  async onConnect(context: common.Context){
    try {
      const socketPath = context.filesDir + '/ipc_socket'
      await this.server.listen({ address: socketPath})
      this.server.on('connect', (client: socket.LocalSocketConnection) => {
          this.clientPool.set(client.clientId, client);
          client.on("message", (value: socket.LocalSocketMessageInfo) => {
            this.onRemoteMessageRequest(client, value)
          })
          client.on('close', () => {
            client.off("message")
            client.off("close")
            this.clientPool.delete(client.clientId);
          });
      })
    } catch (e) {
      console.error("socketService", e.message)
    }
  }
  async startVpn(network:string,  ipv6: boolean, changed:(status: number)=>Promise<void>){
    let net = JSON.parse(network) as Network
    libzerotier.StartNetwork(net.networkId, async (s, fd)=>{
        let status = s;
        let socketFd = fd
        console.log("StartNetwork ", status, socketFd)
        const vn = JSON.parse(libzerotier.GetVirtualNetworkConfig(net.networkId)) as VirtualNetworkConfig
        await changed(vn.status)
        if (vn.status == 1 && !this.vpnStarted){
          this.vpnStarted = true;
          if (vn.assignedAddresses.length > 0) {
            const vpnConfig = new VpnConfig(vn.assignedAddresses[0].address, vn.assignedAddresses[0].port)
            vn.routes.forEach(d => {
              const ss = d.split("/")
              vpnConfig.routes.push(new RouteInfo(ss[0], parseInt(ss[1])))
            })
            VpnService.addDnsService(net.networkConfig, vpnConfig, ipv6)
            VpnService.StartVpn(this.context, socketFd, vpnConfig,).then((tunFd: number)=>{
              libzerotier.UpdateTunnelConfig(net.networkId, tunFd)
            })
          }
        }

    })
  }
  async stopVpn(networkId:string){
    this.vpnStarted = false;
    await libzerotier.LeaveNetwork(networkId)
    VpnService.stopVpn()
  }
}
function sleepTime(timeout = 100): Promise<void>{
  return new Promise((resolve)=>{
    setTimeout(resolve, timeout)
  })
}