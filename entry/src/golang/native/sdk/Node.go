package sdk

import (
	"unsafe"
)

type Version struct {
	major    int
	minor    int
	revision int
}
type NodeStatus struct {
	Address int64

	PublicIdentity string

	SecretIdentity string

	Online bool
}
type Node struct {
	nodeId                       int64
	inited                       bool
	ztRef                        unsafe.Pointer
	dataStoreGetListener         DataStoreGetListener
	dataStorePutListener         DataStorePutListener
	packetSender                 PacketSender
	eventListener                EventListener
	virtualNetworkFrameListener  VirtualNetworkFrameListener
	virtualNetworkConfigListener VirtualNetworkConfigListener
	pathChecker                  PathChecker
}

func MakeNode(id int64) *Node {
	return &Node{
		nodeId: id,
		inited: false,
	}
}

func (n *Node) NodeInit(
	dataStoreGetListener DataStoreGetListener,
	dataStorePutListener DataStorePutListener,
	packetSender PacketSender,
	eventListener EventListener,
	virtualNetworkFrameListener VirtualNetworkFrameListener,
	virtualNetworkConfigListener VirtualNetworkConfigListener,
	pathChecker PathChecker) ResultCode {
	n.dataStoreGetListener = dataStoreGetListener
	n.dataStorePutListener = dataStorePutListener
	n.packetSender = packetSender
	n.eventListener = eventListener
	n.virtualNetworkConfigListener = virtualNetworkConfigListener
	n.virtualNetworkFrameListener = virtualNetworkFrameListener
	n.pathChecker = pathChecker
	return RESULT_OK.FromInt(Zt_Init(n))
}

func (n *Node) IsInited() bool {
	nodeMapMutex.Lock()
	defer nodeMapMutex.Unlock()
	if nodeMap[n.nodeId] == nil {
		return false
	}
	return n.inited
}
func (n *Node) Close() {
	n.inited = false
}
