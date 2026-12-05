package tun

import (
	"fmt"
	"io"
	"log"
	"net"
	"os"
	"sync"
	"time"

	"github.com/xiaobai/zeroTier/native/sdk"
	"github.com/xiaobai/zeroTier/native/utils"
)

const (
	ARP_PACKET       = 2054
	IPV4_PACKET      = 2048
	IPV6_PACKET      = 34525
	TunTapAdapterTag = "TunTapAdapter"
)

type TunTapAdapter struct {
	networkId   int64
	ztService   *ZeroTierOneService
	node        *sdk.Node
	routeMap    map[*Route]int64
	arpTable    *ARPTable
	ndpTable    *NDPTable
	interrupted bool
	// tun device
	device io.ReadWriteCloser
	mutex  sync.Mutex
}

func MakeTunTapAdapter(ztService *ZeroTierOneService, networkId int64, node *sdk.Node) *TunTapAdapter {
	return &TunTapAdapter{
		ztService:   ztService,
		networkId:   networkId,
		node:        node,
		routeMap:    make(map[*Route]int64),
		interrupted: false,
	}
}
func (t *TunTapAdapter) Close() {
	t.interrupted = true
	if t.device != nil {
		t.device.Close()
	}
}
func (t *TunTapAdapter) start(fd int) {

	t.device = os.NewFile(uintptr(fd), "dev/tun")
	defer func() {
		t.ndpTable.Stop()
		t.arpTable.Stop()
		t.ndpTable = nil
		t.arpTable = nil
	}()
	if t.arpTable == nil {
		t.arpTable = NewARPTable()
	}
	if t.ndpTable == nil {
		t.ndpTable = NewNDPTable()
	}
	log.Println(TunTapAdapterTag, "TUN Receive Thread Started")
	buffer := make([]byte, 32767)
	for !t.interrupted {
		noDataBeenRead := true
		readCount, err := t.device.Read(buffer)
		if err != nil {
			log.Println(TunTapAdapterTag, "读取TUN设备数据失败. ", err.Error())
			time.Sleep(1000 * time.Millisecond)
			continue
		}
		if readCount > 0 {
			log.Println(TunTapAdapterTag, "Sending packet to ZeroTier. ", readCount, " bytes.")
			readData := buffer[:readCount]
			iPVersion := utils.GetIPVersion(readData)
			if iPVersion == 4 {
				t.handleIPv4Packet(readData)
			} else if iPVersion == 6 {
				t.handleIPv6Packet(readData)
			} else {
				log.Println(TunTapAdapterTag, "Unknown IP version")
			}
			noDataBeenRead = false
		}

		if noDataBeenRead {
			time.Sleep(10 * time.Millisecond)
		}
	}
	log.Println(TunTapAdapterTag, "TUN Receive Thread end")
}
func (t *TunTapAdapter) ClearRouteMap() {

}
func (t *TunTapAdapter) OnVirtualNetworkFrame(networkId, srcMac, destMac, etherType, vlanId int64, frameData []byte) {
	log.Println(TunTapAdapterTag, "Got Virtual Network Frame. "+
		" Network ID: "+utils.NetworkIdToString(networkId)+
		" Source MAC: "+utils.MacAddressToString(srcMac)+
		" Dest MAC: "+utils.MacAddressToString(destMac)+
		" Ether type: "+utils.EtherTypeToString(etherType)+
		" VLAN ID: ", vlanId, " Frame Length: ", len(frameData))

	if etherType == ARP_PACKET {
		log.Println(TunTapAdapterTag, "Got ARP Packet")
		var arpReply = t.arpTable.processARPPacket(frameData)
		if arpReply != nil && arpReply.DestMac != 0 && len(arpReply.DestAddress) != 0 {
			var networkConfig = t.node.NetworkConfig(networkId)
			var localV4Address net.IP
			for _, address := range networkConfig.AssignedAddresses {
				if address.Address.To4() != nil { // 判断是否是 IPv4 地址
					localV4Address = address.Address
					break
				}
			}
			// 构造并返回 ARP 应答
			if localV4Address != nil {
				var nextDeadline = make([]int64, 1)
				var packetData = t.arpTable.getReplyPacket(
					networkConfig.Mac, arpReply.DestMac,
					localV4Address, arpReply.DestAddress)
				var result = t.node.ProcessVirtualNetworkFrame(time.Now().UnixMilli(), networkId,
					networkConfig.Mac, srcMac, ARP_PACKET, 0,
					packetData, nextDeadline)
				if result != sdk.RESULT_OK {
					log.Println(TunTapAdapterTag, "Error sending ARP packet: "+result.String())
					return
				}
				log.Println(TunTapAdapterTag, "ARP Reply Sent!")
				t.ztService.SetNextBackgroundTaskDeadline(nextDeadline[0])
			}
		}
	} else if etherType == IPV4_PACKET {
		log.Println(TunTapAdapterTag, "Got IPv4 packet. Length: ", len(frameData), " Bytes")
		var sourceIP = utils.GetSourceIP(frameData)
		if sourceIP != nil {
			multipart := isIPv4Multicast(sourceIP)
			if multipart {
				var result = t.node.MulticastSubscribe(t.networkId, multicastAddressToMAC(sourceIP), 0)
				if result != sdk.RESULT_OK {
					log.Println(TunTapAdapterTag, "Error when calling multicastSubscribe: "+result.String())
				}
			} else {
				t.arpTable.setAddress(sourceIP, srcMac)
			}
		}
		src := utils.GetSourceIP(frameData)
		dest := utils.GetDestIP(frameData)

		if frameData[9] == 1 {
			log.Println(TunTapAdapterTag, "Wirte ICMP packet. ", src, dest)
			if _, err := t.device.Write(frameData); err != nil {
				log.Println(TunTapAdapterTag, "Write ICMP packet to tun failed. ", err.Error())
			}
		} else {
			log.Println(TunTapAdapterTag, "Wirte Ipv4 packet. ", src, dest)

			t.device.Write(frameData)
			if dest.String() == "172.24.156.208" {
				utils.ModifyIpPacket(frameData, dest, src)
				t.handleIPv4Packet(frameData)
			}
		}

	} else if etherType == IPV6_PACKET {
		log.Println(TunTapAdapterTag, "Got IPv6 packet. Length:  ", len(frameData), " Bytes")
		sourceIP := utils.GetSourceIP(frameData)
		if sourceIP != nil {
			if isIPv6Multicast(sourceIP) {
				var result = t.node.MulticastSubscribe(t.networkId, multicastAddressToMAC(sourceIP), 0)
				if result != sdk.RESULT_OK {
					log.Println(TunTapAdapterTag, "Error when calling multicastSubscribe: "+result.String())
				}
			} else {
				t.ndpTable.setAddress(sourceIP, srcMac)
			}
		}

		t.device.Write(frameData)
	} else if len(frameData) >= 14 {
		log.Println(TunTapAdapterTag, "Unknown Packet Type Received: 0x"+fmt.Sprintf("%02X%02X", frameData[12], frameData[13]))
	} else {
		log.Println(TunTapAdapterTag, "Unknown Packet Received.  Packet Length: %d", len(frameData))
	}
}
func (t *TunTapAdapter) handleIPv4Packet(packetData []byte) {

	destIP := utils.GetDestIP(packetData)
	sourceIP := utils.GetSourceIP(packetData)

	virtualNetworkConfig := t.ztService.GetVirtualNetworkConfig(t.networkId)
	if virtualNetworkConfig == nil {
		log.Println(TunTapAdapterTag, "has no network config yet")
		return
	} else if destIP == nil {
		log.Println(TunTapAdapterTag, "destAddress is null")
		return
	} else if sourceIP == nil {
		log.Println(TunTapAdapterTag, "sourceAddress is null")
		return
	}
	var isMulticast bool
	if isIPv4Multicast(destIP) {
		var result = t.node.MulticastSubscribe(t.networkId, multicastAddressToMAC(destIP), 0)
		if result != sdk.RESULT_OK {
			log.Println(TunTapAdapterTag, "Error when calling multicastSubscribe: "+result.String())
		}
		isMulticast = true
	} else {
		isMulticast = false
	}
	route := t.routeForDestination(destIP)
	var gateway net.IP
	if route != nil {
		gateway = route.Address
	}
	// 查找当前节点的 v4 地址
	var ztAddresses = virtualNetworkConfig.AssignedAddresses
	var localV4Address net.IP
	var cidr int
	for _, address := range ztAddresses {
		if address.Address.To4() != nil { // 判断是否是 IPv4 地址
			localV4Address = address.Address
			cidr = address.Port
			break
		}
	}
	var destRoute = utils.AddressToRouteNo0Route(destIP, cidr)
	var sourceRoute = utils.AddressToRouteNo0Route(sourceIP, cidr)
	if gateway != nil && !destRoute.Equal(sourceRoute) {
		destIP = gateway
	}
	if localV4Address == nil {
		log.Printf(TunTapAdapterTag, "Couldn't determine local address")
		return
	}
	var destMac int64
	localMac := virtualNetworkConfig.Mac
	nextDeadline := make([]int64, 1)
	if isMulticast || t.arpTable.HasMacForAddress(destIP) {

		// 已确定目标 MAC，直接发送
		if isIPv4Multicast(destIP) {
			destMac = multicastAddressToMAC(destIP)
		} else {
			destMac = t.arpTable.getMacForAddress(destIP)
		}
		log.Println(TunTapAdapterTag, "Packet sent to  ", destMac)
		result := t.node.ProcessVirtualNetworkFrame(0, t.networkId, localMac, destMac, IPV4_PACKET, 0, packetData, nextDeadline)
		if result != sdk.RESULT_OK {
			log.Println(TunTapAdapterTag, "Error calling processVirtualNetworkFrame: ", result)
			return
		}
		log.Println(TunTapAdapterTag, "Packet sent to ZT")
		t.ztService.SetNextBackgroundTaskDeadline(nextDeadline[0])
	} else {
		// 目标 MAC 未知，进行 ARP 查询
		log.Println(TunTapAdapterTag, "Unknown dest MAC address. Need to look it up. ", destIP)
		destMac = utils.BROADCAST_MAC_ADDRESS
		packetData = t.arpTable.GetRequestPacket(localMac, localV4Address, destIP)

		result := t.node.ProcessVirtualNetworkFrame(0, t.networkId, localMac, destMac, ARP_PACKET, 0, packetData, nextDeadline)
		if result != sdk.RESULT_OK {
			log.Printf(TunTapAdapterTag, "Error sending ARP packet: ", result)
			return
		}
		log.Println(TunTapAdapterTag, "ARP Request Sent!")
		t.ztService.SetNextBackgroundTaskDeadline(nextDeadline[0])
	}
}
func (t *TunTapAdapter) handleIPv6Packet(packetData []byte) {
	destIP := utils.GetDestIP(packetData)
	sourceIP := utils.GetSourceIP(packetData)
	virtualNetworkConfig := t.ztService.GetVirtualNetworkConfig(t.networkId)
	if virtualNetworkConfig == nil {
		log.Printf(TunTapAdapterTag, "has no network config yet")
		return
	} else if destIP == nil {
		log.Printf(TunTapAdapterTag, "destAddress is null")
		return
	} else if sourceIP == nil {
		log.Printf(TunTapAdapterTag, "sourceAddress is null")
		return
	}
	if isIPv6Multicast(destIP) {
		var result = t.node.MulticastSubscribe(t.networkId, multicastAddressToMAC(destIP), 0)
		if result != sdk.RESULT_OK {
			log.Printf(TunTapAdapterTag, "Error when calling multicastSubscribe: "+result.String())
		}
	}
	route := t.routeForDestination(destIP)
	var gateway net.IP
	if route != nil {
		gateway = route.Address
	}
	var ztAddresses = virtualNetworkConfig.AssignedAddresses
	var localV4Address net.IP
	var cidr int
	for _, address := range ztAddresses {
		if address.Address.To16() != nil { // 判断是否是 IPv4 地址
			localV4Address = address.Address
			cidr = address.Port
			break
		}
	}

	var destRoute = utils.AddressToRouteNo0Route(destIP, cidr)
	var sourceRoute = utils.AddressToRouteNo0Route(sourceIP, cidr)
	if gateway != nil && !destRoute.Equal(sourceRoute) {
		destIP = gateway
	}
	if localV4Address == nil {
		log.Print(TunTapAdapterTag, "Couldn't determine local address")
		return
	}

	localMac := virtualNetworkConfig.Mac
	nextDeadline := make([]int64, 1)
	var sendNSPacket = false
	// 确定目标 MAC 地址
	var destMac int64
	if isNeighborSolicitation(packetData) {
		// 收到本地 NS 报文，根据 NDP 表记录确定是否广播查询
		if t.ndpTable.HasMacForAddress(destIP) {
			destMac = t.ndpTable.GetMacForAddress(destIP)
		} else {
			destMac = utils.Ipv6ToMulticastAddress(destIP)
		}

	} else if isIPv6Multicast(destIP) {
		// 多播报文
		destMac = multicastAddressToMAC(destIP)
	} else if isNeighborAdvertisement(packetData) {
		// 收到本地 NA 报文
		if t.ndpTable.HasMacForAddress(destIP) {
			destMac = t.ndpTable.GetMacForAddress(destIP)
		} else {
			// 目标 MAC 未知，不发送数据包
			destMac = 0
		}
		sendNSPacket = true
	} else {
		// 收到普通数据包，根据 NDP 表记录确定是否发送 NS 请求
		if t.ndpTable.HasMacForAddress(destIP) {
			// 目标地址 MAC 已知
			destMac = t.ndpTable.GetMacForAddress(destIP)
		} else {
			destMac = 0
			sendNSPacket = true
		}
	}
	// 发送数据包
	if destMac != 0 {
		var result = t.node.ProcessVirtualNetworkFrame(time.Now().UnixMilli(), t.networkId, localMac, destMac, IPV6_PACKET, 0, packetData, nextDeadline)
		if result != sdk.RESULT_OK {
			log.Println(TunTapAdapterTag, "Error calling processVirtualNetworkFrame: "+result.String())
		} else {
			log.Println(TunTapAdapterTag, "Packet sent to ZT")
			t.ztService.SetNextBackgroundTaskDeadline(nextDeadline[0])
		}
	}
	// 发送 NS 请求
	if sendNSPacket {
		if destMac == 0 {
			destMac = utils.Ipv6ToMulticastAddress(destIP)
		}
		log.Println(TunTapAdapterTag, "Sending Neighbor Solicitation")
		packetData = t.ndpTable.getNeighborSolicitationPacket(sourceIP, destIP, localMac)
		var result = t.node.ProcessVirtualNetworkFrame(time.Now().UnixMilli(), t.networkId, localMac, destMac, IPV6_PACKET, 0, packetData, nextDeadline)
		if result != sdk.RESULT_OK {
			log.Println(TunTapAdapterTag, "Error calling processVirtualNetworkFrame: "+result.String())
		} else {
			log.Println(TunTapAdapterTag, "Neighbor Solicitation sent to ZT")
			t.ztService.SetNextBackgroundTaskDeadline(nextDeadline[0])
		}
	}

}
func (t *TunTapAdapter) routeForDestination(destAddress net.IP) *Route {
	// r.mu.Lock()
	// defer r.mu.Unlock()
	for route := range t.routeMap {
		if route.BelongsToRoute(destAddress) {
			return route
		}
	}
	return nil
}
func (t *TunTapAdapter) AddRouteAndNetwork(route *Route, networkId int64) {
	t.mutex.Lock()
	defer t.mutex.Unlock()
	t.routeMap[route] = networkId
}

func multicastAddressToMAC(inetAddress net.IP) int64 {
	// 检查是否是 IPv4 地址
	if len(inetAddress) == net.IPv4len {
		address := inetAddress.To4()
		// 构造 IPv4 多播 MAC 地址: 01:00:5E:xx:xx:xx
		// 将地址的第二、三、四字节拼接到 MAC 地址的后面
		mac := []byte{0, 0, 1, 0, 0x5E, address[1] & 0x7F, address[2], address[3]}
		// 转换为 uint64 类型
		var macLong int64
		for i, b := range mac {
			macLong |= int64(b) << (8 * (7 - i)) // 以大端方式拼接字节
		}
		return macLong
	} else if len(inetAddress) == net.IPv6len {
		// 构造 IPv6 多播 MAC 地址: 33:33:xx:xx:xx:xx
		address := inetAddress.To16()
		mac := []byte{0x33, 0x33, address[12], address[13], address[14], address[15]}
		// 转换为 uint64 类型
		var macLong int64
		for i, b := range mac {
			macLong |= int64(b) << (8 * (5 - i)) // 以大端方式拼接字节
		}
		return macLong
	}
	// 如果不是 IPv4 或 IPv6 地址，返回 0
	return 0
}

func isIPv4Multicast(inetAddress net.IP) bool {
	// IPv4 多播地址的第一个字节应当在 224 到 239 之间
	return (inetAddress[0] & 0xF0) == 0xE0
}
func isIPv6Multicast(inetAddress net.IP) bool {
	return (inetAddress[0] & 0xFF) == 0xFF
}
func isNeighborSolicitation(packetData []byte) bool {
	return packetData[6] == 58 && packetData[40] == 255-121+1
}
func isNeighborAdvertisement(packetData []byte) bool {
	return packetData[6] == 58 && packetData[40] == 255-120+1
}
