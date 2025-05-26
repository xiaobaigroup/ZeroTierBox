package sdk

type DataStoreGetListener interface {
	OnDataStoreGet(name string, outBuffer []byte) int64
}
type DataStorePutListener interface {
	// onDataStorePut 方法用于存储对象到数据存储中
	OnDataStorePut(name string, buffer []byte, secure bool) int

	// onDelete 方法用于删除数据存储中的对象
	OnDelete(name string) int
}
type VirtualNetworkFrameListener interface {
	OnVirtualNetworkFrame(
		nwid int64,
		srcMac int64,
		destMac int64,
		etherType int64,
		vlanId int64,
		frameData []byte)
}
type EventListener interface {
	// onEvent 方法用于处理事件
	OnEvent(event Event)

	// onTrace 方法用于处理追踪消息
	OnTrace(message string)
}

type VirtualNetworkConfigListener interface {
	OnNetworkConfigurationUpdated(
		nwid int64,
		op VirtualNetworkConfigOperation,
		config *VirtualNetworkConfig) int
}
type PathChecker interface {
	// onPathCheck 方法用于检查路径是否应当用于 ZeroTier 流量
	OnPathCheck(ztAddress int64, localSocket int64, remoteAddress *AssignedAddress) bool

	// onPathLookup 方法用于获取 ZeroTier 节点的物理地址
	OnPathLookup(ztAddress int64, ssFamily int) *AssignedAddress
}
type PacketSender interface {
	// onSendPacketRequested 方法用于发送 ZeroTier 包
	OnSendPacketRequested(localSocket int64, remoteAddr *AssignedAddress, packetData []byte, ttl int) int
}
