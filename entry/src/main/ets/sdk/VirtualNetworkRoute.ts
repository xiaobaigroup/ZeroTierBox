
export class VirtualNetworkRoute {
  // 成员变量
  private target: InetSocketAddress;
  private via: InetSocketAddress;
  private flags: number;
  private metric: number;

  // 构造函数
  constructor(target: InetSocketAddress, via: InetSocketAddress, flags: number, metric: number) {
    this.target = target;
    this.via = via;
    this.flags = flags;
    this.metric = metric;
  }
}