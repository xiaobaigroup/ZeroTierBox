package sdk

/*
#include <stdlib.h>
#cgo LDFLAGS: -L${SRCDIR} -lZeroTierOneNAPI
#include <string.h>
#include <zt_node.h>
*/
import "C"
import (
	"fmt"
	"log"
	"net"
	"sync"
	"unsafe"

	"github.com/xiaobai/zeroTier/native/utils"
)

type Status struct {
	address        int64
	publicIdentity []byte
	secretIdentity []byte
	online         int
	_              [4]byte
}
type PhysicalPath struct {
	lastSend    uint64
	lastReceive uint64
	Address     *AssignedAddress `json:"address"`
	Perferred   bool             `json:"perferred"`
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
type Peer struct {
	/**
	 * ZeroTier address (40 bits)
	 */
	Address string `json:"address"`

	/**
	 * Remote major version or -1 if not known
	 */
	VersionMajor int `json:"versionMajor"`

	/**
	 * Remote minor version or -1 if not known
	 */
	VersionMinor int `json:"versionMinor"`

	/**
	 * Remote revision or -1 if not known
	 */
	VersionRev int `json:"versionRev"`

	/**
	 * Last measured latency in milliseconds or -1 if unknown
	 */
	Latency int `json:"latency"`

	Role int `json:"role"`

	/**
	 * Whether a multi-link bond has formed
	 */
	isBonded bool

	bondingPolicy  int
	numAliveLinks  int
	numTotalLinks  int
	customBondName string
	PathCount      int
	Paths          []PhysicalPath `json:"paths"`
}

var nodeMap map[int64]*Node = make(map[int64]*Node)
var nodeMapMutex sync.Mutex

func Zt_Init(node *Node) int {
	nodeMap[node.nodeId] = node
	nodeId := C.int64_t(node.nodeId)
	cPointer := C.malloc(C.size_t(unsafe.Sizeof(*node)))
	*(*Node)(unsafe.Pointer(cPointer)) = *node

	ret := C.node_1init(nodeId, cPointer)
	if ret != nil {
		node.finishInitializing(ret)
		return 0
	}
	fmt.Println("zt_init end", ret)
	return 1
}

func findZTNode(nodeId int64) unsafe.Pointer {
	nodeMapMutex.Lock()
	defer nodeMapMutex.Unlock()
	if nodeMap[nodeId] != nil {
		ztNode := nodeMap[nodeId].ztRef
		return ztNode
	}
	return nil
}
func findNode(nodeId int64) *Node {
	ztNode := nodeMap[nodeId]
	return ztNode
}

func (n *Node) finishInitializing(node unsafe.Pointer) bool {
	nodeMapMutex.Lock()
	defer nodeMapMutex.Unlock()
	n.ztRef = node

	if nodeMap[n.nodeId] == nil {
		log.Printf("Cannot finish initializing; node is already in map")
		return false
	}

	n.inited = true
	return true
}
func (n *Node) Address() int64 {
	node := findZTNode(n.nodeId)
	address := C.ZT_Node_address(node)
	return int64(address)
}
func (n *Node) Status() *NodeStatus {
	node := findZTNode(n.nodeId)
	nStatus := C.ZT_NodeStatus{}
	C.ZT_Node_status(node, &nStatus)
	return &NodeStatus{
		Online:         int(nStatus.online) != 0,
		Address:        int64(uint64(nStatus.address)),
		PublicIdentity: C.GoString(nStatus.publicIdentity),
		SecretIdentity: C.GoString(nStatus.secretIdentity),
	}
}
func (n *Node) Version() *Version {
	var major = 0
	var minor = 0
	var revision = 0

	majorPtr := (*C.int)(unsafe.Pointer(&major))
	minorPtr := (*C.int)(unsafe.Pointer(&minor))
	revisionPtr := (*C.int)(unsafe.Pointer(&revision))
	C.ZT_version(majorPtr, minorPtr, revisionPtr)
	return &Version{
		major:    major,
		minor:    minor,
		revision: revision,
	}
}
func (n *Node) Peers() []Peer {
	node := findZTNode(n.nodeId)
	if node == nil {
		return make([]Peer, 0)
	}
	peerList := C.ZT_Node_peers(node)
	count := int(peerList.peerCount)
	peers := (*[256]C.ZT_Peer)(unsafe.Pointer(peerList.peers))[:]
	array := make([]Peer, count)
	for i := 0; i < count; i++ {
		zp := peers[i]
		pathCount := int(zp.pathCount)
		paths := make([]PhysicalPath, pathCount)
		for j := 0; j < pathCount; j++ {
			ip := newInetAddress(&zp.paths[j].address)
			paths[j] = PhysicalPath{
				Address:     ip,
				lastSend:    uint64(zp.paths[j].lastSend),
				lastReceive: uint64(zp.paths[j].lastReceive),
				Perferred:   int(zp.paths[j].preferred) != 0,
			}
		}

		array[i] = Peer{
			Address:      utils.AddressToHex(int64(zp.address)),
			VersionMajor: int(zp.versionMajor),
			VersionMinor: int(zp.versionMinor),
			VersionRev:   int(zp.versionRev),
			Role:         int(zp.role),
			Latency:      int(zp.latency),
			PathCount:    pathCount,
			Paths:        paths,
		}
	}

	return array
}

func ip6ZoneToString(zone uint32) string {
	if zone == 0 {
		return ""
	}
	if ifi, err := net.InterfaceByIndex(int(zone)); err == nil {
		return ifi.Name
	}
	return fmt.Sprintf("%d", zone)
}
func (n *Node) Join(nwid int64) ResultCode {
	node := findZTNode(n.nodeId)
	rc := C.ZT_Node_join(node, C.uint64_t(nwid), nil, nil)
	return RESULT_OK.FromInt(int(rc))
}
func (n *Node) Leave(nwid int64) ResultCode {
	node := findZTNode(n.nodeId)
	rc := C.ZT_Node_leave(node, C.uint64_t(nwid), nil, nil)
	return RESULT_OK.FromInt(int(rc))
}
func (n *Node) MulticastSubscribe(newid, multicastGroup int64, multicastAdi int64) ResultCode {
	node := findZTNode(n.nodeId)
	rc := C.ZT_Node_multicastSubscribe(node, nil, C.uint64_t(newid), C.uint64_t(multicastGroup), C.ulong(multicastAdi))
	return RESULT_OK.FromInt(int(rc))
}
func (n *Node) MulticastUnsubscribe(newid, multicastGroup, multicastAdi int64) ResultCode {
	node := findZTNode(n.nodeId)
	rc := C.ZT_Node_multicastUnsubscribe(node, C.uint64_t(newid), C.uint64_t(multicastGroup), C.ulong(multicastAdi))
	return RESULT_OK.FromInt(int(rc))
}
func (n *Node) NetworkConfigs() []*VirtualNetworkConfig {
	node := findZTNode(n.nodeId)
	networkList := C.ZT_Node_networks(node)
	if networkList == nil {
		return make([]*VirtualNetworkConfig, 0)
	}
	netList := make([]*VirtualNetworkConfig, int(networkList.networkCount))
	for i := 0; i < int(networkList.networkCount); i++ {
		config := C.getVirtualNetworkConfig(networkList.networks, C.int(i))
		netList[i] = makeVirtualNetworkConfig(&config)
	}
	return netList
}
func (n *Node) ProcessVirtualNetworkFrame(
	now int64,
	nwid int64,
	sourceMac int64,
	destMac int64,
	etherType int,
	vlanId int,
	frameData []byte,
	out_nextBackgroundTaskDeadline []int64) ResultCode {
	node := findZTNode(n.nodeId)
	nbtd_len := len(out_nextBackgroundTaskDeadline)
	if nbtd_len < 1 {
		// array for next background task length has 0 elements!
		return RESULT_FATAL_ERROR_INTERNAL
	}
	//
	// need local copy of frameData because arbitrary code may run in ZT_Node_processVirtualNetworkFrame and no other JNI work may happen between GetPrimitiveArrayCritical / ReleasePrimitiveArrayCritical
	//
	nextBackgroundTaskDeadline := 0
	ptr := (*C.int64_t)(unsafe.Pointer(&nextBackgroundTaskDeadline))
	rc := C.ZT_Node_processVirtualNetworkFrame(
		node,
		nil,
		C.int64_t(now),
		C.uint64_t(nwid),
		C.uint64_t(sourceMac),
		C.uint64_t(destMac),
		C.uint(etherType),
		C.uint(vlanId),
		unsafe.Pointer(&frameData[0]),
		C.uint(len(frameData)),
		ptr)
	if int(rc) == int(RESULT_OK) {
		out_nextBackgroundTaskDeadline[0] = int64(nextBackgroundTaskDeadline)
	}
	// 模拟设置任务的下一个截止时间
	return RESULT_OK
}
func (n *Node) NetworkConfig(nwid int64) *VirtualNetworkConfig {
	node := findZTNode(n.nodeId)
	vnetConfig := C.ZT_Node_networkConfig(node, C.uint64_t(nwid))
	if vnetConfig == nil {
		log.Printf("vnetConfig == NULL")
		return nil
	}
	vnet := makeVirtualNetworkConfig(vnetConfig)
	C.ZT_Node_freeQueryResult(node, unsafe.Pointer(vnetConfig))
	return vnet
}
func (n *Node) Orbit(in_moonWorldId, in_moonSeed int64) ResultCode {
	node := findZTNode(n.nodeId)
	rc := C.ZT_Node_orbit(node, nil, C.uint64_t(in_moonWorldId), C.uint64_t(in_moonSeed))
	return RESULT_OK.FromInt(int(rc))
}
func (n *Node) Deorbit(in_moonWorldId int64) ResultCode {
	node := findZTNode(n.nodeId)
	rc := C.ZT_Node_deorbit(node, nil, C.uint64_t(in_moonWorldId))
	return RESULT_OK.FromInt(int(rc))
}

func (n *Node) ProcessWirePacket(
	now, localSocket int64,
	in_remoteAddress AssignedAddress,
	packetData []byte,
	out_nextBackgroundTaskDeadline []int64) ResultCode {
	node := findZTNode(n.nodeId)
	nbtd_len := len(out_nextBackgroundTaskDeadline)
	if nbtd_len < 1 {
		log.Printf("nbtd_len < 1")
		return RESULT_FATAL_ERROR_INTERNAL
	}
	var family int
	if in_remoteAddress.Address.To16() != nil {
		family = 16
	} else {
		family = 4
	}
	remoteAddress := C.fromSocketAddressObject(C.int(in_remoteAddress.Port), C.CString(in_remoteAddress.Address.String()), C.int(family))

	var nextBackgroundTaskDeadline int64 = 0
	ptr := (*C.int64_t)(unsafe.Pointer(&nextBackgroundTaskDeadline))
	cBytes := C.CBytes(packetData)
	rc := C.ZT_Node_processWirePacket(
		node,
		nil,
		C.int64_t(now),
		C.int64_t(localSocket),
		&remoteAddress,
		unsafe.Pointer(cBytes),
		C.uint(len(packetData)),
		ptr)

	if int(rc) != int(RESULT_OK) {
		log.Printf("ZT_Node_processWirePacket returned: %d", rc)
	}
	out_nextBackgroundTaskDeadline[0] = nextBackgroundTaskDeadline

	return RESULT_OK
}
func (n *Node) ProcessBackgroundTasks(now int64, out_nextBackgroundTaskDeadline []int64) ResultCode {
	node := findZTNode(n.nodeId)
	nbtd_len := len(out_nextBackgroundTaskDeadline)
	var nextBackgroundTaskDeadline int64 = 0
	if nbtd_len < 1 {
		log.Printf("ZT_Node nbtd_len < 1")
		// array for next background task length has 0 elements!
		return RESULT_FATAL_ERROR_INTERNAL
	}
	ptr := (*C.int64_t)(unsafe.Pointer(&nextBackgroundTaskDeadline))
	rc := C.ZT_Node_processBackgroundTasks(node, nil, C.int64_t(now), ptr)

	if int(rc) != int(RESULT_OK) {
		log.Printf("ZT_Node_processBackgroundTasks returned: %d", rc)
	}
	out_nextBackgroundTaskDeadline[0] = nextBackgroundTaskDeadline
	return RESULT_OK
}

//export StateGetFunctionGo
func StateGetFunctionGo(node *C.ZT_Node, userData, threadData unsafe.Pointer,
	stateType C.enum_ZT_StateObjectType, id C.uint64_t,
	buffer unsafe.Pointer, bufferLength C.uint) C.int {
	ref := (*Node)(userData)
	ref = findNode(ref.nodeId)
	var res string
	switch stateType {
	case C.ZT_STATE_OBJECT_IDENTITY_PUBLIC:
		res = fmt.Sprintf("identity.public")
	case C.ZT_STATE_OBJECT_IDENTITY_SECRET:
		res = fmt.Sprintf("identity.secret")
	case C.ZT_STATE_OBJECT_PLANET:
		res = fmt.Sprintf("planet")
	case C.ZT_STATE_OBJECT_MOON:
		res = fmt.Sprintf("moons.d/%.16x.moon", uint64(id))
	case C.ZT_STATE_OBJECT_NETWORK_CONFIG:
		res = fmt.Sprintf("networks.d/%.16x.conf", uint64(id))
	case C.ZT_STATE_OBJECT_PEER:
		res = fmt.Sprintf("peers.d/%.10x", uint64(id))
	case C.ZT_STATE_OBJECT_NULL:
		return -100
	default:
		return -100
	}
	if len(res) <= 0 {
		fmt.Printf("StateGetFunctionGo error: %d", len(res))
		return -101
	}
	fmt.Println("read file: ", id)
	bytes := make([]byte, int64(bufferLength))
	retval := ref.dataStoreGetListener.OnDataStoreGet(res, bytes)
	if retval > 0 {
		if retval > int64(bufferLength) {
			fmt.Printf("retval > bufferLength. retval: %d, bufferLength: %u", retval, bufferLength)
			return -107
		}
		C.memcpy(buffer, unsafe.Pointer(&bytes[0]), C.size_t(retval))
		bytes = nil
	}
	return C.int(retval)
}

//export StatePutFunctionGo
func StatePutFunctionGo(node *C.ZT_Node, userData, threadData unsafe.Pointer,
	stateType C.enum_ZT_StateObjectType, id C.uint64_t,
	buffer unsafe.Pointer, bufferLength C.int) {
	ref := (*Node)(userData)
	ref = findNode(ref.nodeId)
	var res string
	switch stateType {
	case C.ZT_STATE_OBJECT_IDENTITY_PUBLIC:
		res = fmt.Sprintf("identity.public")
	case C.ZT_STATE_OBJECT_IDENTITY_SECRET:
		res = fmt.Sprintf("identity.secret")
	case C.ZT_STATE_OBJECT_PLANET:
		res = fmt.Sprintf("planet")
	case C.ZT_STATE_OBJECT_MOON:
		res = fmt.Sprintf("moons.d/%.16x.moon", uint64(id))
	case C.ZT_STATE_OBJECT_NETWORK_CONFIG:
		res = fmt.Sprintf("networks.d/%.16x.conf", uint64(id))
	case C.ZT_STATE_OBJECT_PEER:
		res = fmt.Sprintf("peers.d/%.10x", uint64(id))
	case C.ZT_STATE_OBJECT_NULL:
		return
	default:
		fmt.Println("Unknown state type")
	}
	if len(res) <= 0 {
		fmt.Printf("StatePutFunctionGo error: %d", len(res))
		return
	}
	if int(bufferLength) >= 0 {
		fmt.Println("Write file: ", id)
		bytes := C.GoBytes(buffer, bufferLength)
		ref.dataStorePutListener.OnDataStorePut(res, bytes, true)
	} else {
		retval := ref.dataStorePutListener.OnDelete(res)
		if retval != 0 {
			fmt.Printf("onDelete error: %d", retval)
		}
	}
}

//export EventCallbackGo
func EventCallbackGo(node *C.ZT_Node, userData, threadData unsafe.Pointer,
	event C.enum_ZT_Event, data unsafe.Pointer) {
	fmt.Println("EventCallbackGo: ")
	ref := (*Node)(userData)
	ref = findNode(ref.nodeId)
	if ref.ztRef == nil && event != C.ZT_EVENT_UP {
		fmt.Println("Nodes not equal. ref->node ")
		return
	}
	e := EVENT_UP.FromInt(int(event))

	switch event {
	case C.ZT_EVENT_UP:
		ref.eventListener.OnEvent(e)
	case C.ZT_EVENT_OFFLINE:
		ref.eventListener.OnEvent(e)
	case C.ZT_EVENT_ONLINE:
		ref.eventListener.OnEvent(e)
	case C.ZT_EVENT_DOWN:
		ref.eventListener.OnEvent(e)
	case C.ZT_EVENT_FATAL_ERROR_IDENTITY_COLLISION:
		ref.eventListener.OnEvent(e)
	case C.ZT_EVENT_TRACE:
		byteSlice := *(*[]byte)(data)
		ref.eventListener.OnTrace(string(byteSlice))
	case C.ZT_EVENT_USER_MESSAGE:
	case C.ZT_EVENT_REMOTE_TRACE:
	default:
		fmt.Println("Unknown state type")
	}
}

//export VirtualNetworkConfigFunctionCallbackGo
func VirtualNetworkConfigFunctionCallbackGo(
	node *C.ZT_Node, userData, threadData unsafe.Pointer,
	nwid C.uint64_t, nuptr *unsafe.Pointer, operation C.enum_ZT_VirtualNetworkConfigOperation,
	config *C.ZT_VirtualNetworkConfig) C.int {

	ref := (*Node)(userData)
	ref = findNode(ref.nodeId)
	nc := makeVirtualNetworkConfig(config)
	op := VirtualNetworkConfigOperation.FromInt(0, int(operation))

	ref.virtualNetworkConfigListener.OnNetworkConfigurationUpdated(int64(nwid), op, nc)
	return 0
}

//export VirtualNetworkFrameFunctionCallbackGo
func VirtualNetworkFrameFunctionCallbackGo(
	node *C.ZT_Node, userData, threadData unsafe.Pointer,
	nwid C.uint64_t, nuptr *unsafe.Pointer,
	sourceMac, destMac C.uint64_t,
	etherType, vlanid C.uint,
	frameData unsafe.Pointer, frameLength C.int) {
	ref := (*Node)(userData)
	ref = findNode(ref.nodeId)
	bytes := C.GoBytes(frameData, frameLength)
	ref.virtualNetworkFrameListener.OnVirtualNetworkFrame(
		int64(nwid),
		int64(sourceMac),
		int64(destMac),
		int64(etherType),
		int64(vlanid),
		bytes)
}

//export WirePacketSendFunctionGo
func WirePacketSendFunctionGo(
	node *C.ZT_Node, userData, threadData unsafe.Pointer,
	localSocket C.int64_t, remoteAddress *C.struct_sockaddr_storage,
	buffer unsafe.Pointer, bufferSize, ttl C.uint) C.int {
	ref := (*Node)(userData)
	ref = findNode(ref.nodeId)
	bytes := C.GoBytes(buffer, C.int(bufferSize))
	if ref.packetSender != nil {
		return C.int(ref.packetSender.OnSendPacketRequested(
			int64(localSocket), newInetAddress(remoteAddress), bytes, 0))
	} else {
		fmt.Println("WirePacketSendFunctionGo faile")
		return -1
	}

}

//export PathCheckFunctionGo
func PathCheckFunctionGo(
	node *C.ZT_Node, userData, threadData unsafe.Pointer,
	address C.uint64_t, localSocket C.int64_t,
	remoteAddress *C.struct_sockaddr_storage) C.int {

	ref := (*Node)(userData)
	ref = findNode(ref.nodeId)
	ret := ref.pathChecker.OnPathCheck(int64(address), int64(localSocket), newInetAddress(remoteAddress))
	if ret {
		return 1
	} else {
		return 1
	}
}

//export PathLookupFunctionGo
func PathLookupFunctionGo(
	node *C.ZT_Node, userData, threadData unsafe.Pointer,
	address C.uint64_t, ss_family C.int,
	result *C.struct_sockaddr_storage) *C.CAssignedAddress {
	ref := (*Node)(userData)
	ref = findNode(ref.nodeId)
	if ref.pathChecker == nil {
		return nil
	}
	log.Println("PathLookupFunctionGo", address, ss_family)
	ref.pathChecker.OnPathLookup(int64(address), int(ss_family))

	return &C.CAssignedAddress{}
}

func makeVirtualNetworkConfig(config *C.ZT_VirtualNetworkConfig) *VirtualNetworkConfig {
	status, _ := VirtualNetworkStatus.FromInt(1, int(config.status))
	cType, _ := VirtualNetworkType.FromInt(1, int(config._type))
	address := make([]*AssignedAddress, int(config.assignedAddressCount))
	routers := make([]*VirtualNetworkRoute, int(config.routeCount))

	for i := 0; i < int(config.assignedAddressCount); i++ {
		address[i] = newInetAddress(&config.assignedAddresses[i])
	}
	for i := 0; i < int(config.routeCount); i++ {
		route := config.routes[i]
		routers[i] = &VirtualNetworkRoute{
			Target: newInetAddress(&route.target),
			Via:    newInetAddress(&route.via),
			Flags:  int(route.flags),
			Metric: int(route.metric),
		}
	}
	dnsList := make([]*AssignedAddress, 0)
	for i := 0; i < int(C.ZT_MAX_DNS_SERVERS); i++ { //NOLINT
		dns := newInetAddress(&config.dns.server_addr[i])
		if dns != nil {
			dnsList = append(dnsList, dns)
		}
	}
	dns := &VirtualNetworkDNS{
		Domain:      C.GoString(&config.dns.domain[0]),
		Server_addr: dnsList,
	}
	return &VirtualNetworkConfig{
		Nwid:              int64(config.nwid),
		Mac:               int64(config.mac),
		Name:              C.GoString(&config.name[0]),
		Status:            status,
		Type:              cType,
		Mtu:               int(config.mtu),
		Dhcp:              config.dhcp != 0,
		Bridge:            config.bridge != 0,
		BroadcastEnabled:  config.broadcastEnabled != 0,
		PortError:         int(config.portError),
		NetconfRevision:   int64(config.netconfRevision),
		AssignedAddresses: address,
		Routes:            routers,
		Dns:               dns,
	}
}
func newInetAddress(addr *C.struct_sockaddr_storage) *AssignedAddress {
	bytes := C.addressBytes(addr)
	if bytes == nil {
		return nil
	}
	goBytes := C.GoBytes(unsafe.Pointer(bytes), C.addressLenght(addr))
	port := int(C.addressPort(addr))
	return &AssignedAddress{
		Address: goBytes,
		Port:    port,
	}
}
