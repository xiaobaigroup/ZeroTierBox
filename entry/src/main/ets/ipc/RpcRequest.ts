
export interface RpcRequest {
  method: number;
  params: (string | number | boolean) [];
}

export interface RpcResult {
  result?: string | number | boolean ;
  error?: string;
}

export enum ZeroTierRpcType{
  StartNetwork = 0,
  StopNetWork = 1,
  NetworkConfigChanged = 2,
  GetNetworkConfig = 3,
  Orbit = 4,
  Deorbit = 5,
  GetPeers,
  GetNodeStatus,
  GetNetworkConfigs,
  OnEvent,
  UpdateZTConfig,
}