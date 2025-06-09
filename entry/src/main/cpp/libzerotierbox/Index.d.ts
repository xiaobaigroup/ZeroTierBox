
export const UpdateZeroTier: (file: string, route: boolean, ipv6: boolean, custom: boolean) => number;
export const StartNetwork: (netid: string, networkUpdated: (key:number, socketFd: number) =>void) => number;

export const LeaveNetwork: (netid: string) => Promise<boolean>;
export const GetVirtualNetworkConfig: (netid: string) => string;
export const GetNetworkConfigs: () => string;

export const GetPeers: () => string;
export const Orbit: (id: string, seed: string) => string;
export const GetNodeStatus: (nodeId: string) => string;
export const UpdateTunnelConfig: (netid: string, tunFd: number) => number;

export const OnEvent: (callback: (key:string, value: string) =>void) => void;
export const TestPromise: (callback: (key:string, value: string) =>void) => void;