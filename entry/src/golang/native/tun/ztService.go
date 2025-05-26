package tun

import (
	"bytes"
	"encoding/binary"
	"encoding/json"
	"fmt"
	"log"
	"net"
	"net/http"
	"reflect"
	"time"

	"github.com/xiaobai/zeroTier/native/bridge.go"
	"github.com/xiaobai/zeroTier/native/sdk"
	"github.com/xiaobai/zeroTier/native/utils"
)

const (
	ZeroTierTag string = "ZT1_Service"
)

type Response struct {
	Message string `json:"message"`
}

func helloHandler(w http.ResponseWriter, r *http.Request) {
	// 设置响应头为 JSON 类型
	w.Header().Set("Content-Type", "application/json")

	// 创建一个响应对象
	response := Response{
		Message: "Hello, World!",
	}

	// 将响应对象转换为 JSON 并写入响应
	err := json.NewEncoder(w).Encode(response)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
	}
}
func startHttp() {
	http.HandleFunc("/", helloHandler) // 设置路由
	port := "8080"
	fmt.Printf("Starting server at http://localhost:%s\n", port)
	// 启动 HTTP 服务器
	if err := http.ListenAndServe(":"+port, nil); err != nil {
		fmt.Println("Error starting server:", err)
	}
}

type ZeroTierOneService struct {
	virtualNetworkConfigMap    map[int64]*sdk.VirtualNetworkConfig
	nextBackgroundTaskDeadline int64
	udpCom                     *UdpConn
	tunTapAdapter              *TunTapAdapter
	node                       *sdk.Node
	dataStore                  *DataStore
	interrupted                bool
	disableIPv6                bool
	isRouteViaZeroTier         bool
}

func MakeZeroTierService() *ZeroTierOneService {
	return &ZeroTierOneService{
		virtualNetworkConfigMap: make(map[int64]*sdk.VirtualNetworkConfig),
		interrupted:             false,
		disableIPv6:             false,
		isRouteViaZeroTier:      false,
		dataStore: &DataStore{
			fileDir:      "/data/storage/el2/base/haps/entry/files",
			customPlanet: false,
		},
	}
}
func (z *ZeroTierOneService) GetNode() *sdk.Node {
	return z.node
}

// func handler(w http.ResponseWriter, r *http.Request) {
// 	// 设置响应头
// 	w.Header().Set("Content-Type", "text/plain")
// 	// 向客户端写入响应
// 	fmt.Fprintf(w, "Hello, World!")
// }

func (z *ZeroTierOneService) Start(networkId int64) int {

	addr, err := net.ResolveUDPAddr("udp", ":9994")

	conn, err := net.ListenUDP("udp", addr)
	if err != nil {
		log.Panic(ZeroTierTag, "Start", err)
	}

	file, err := conn.File()
	if err != nil {
		log.Panic(ZeroTierTag, "Start", err)
	}
	defer file.Close()
	fd := file.Fd()
	if z.node == nil {
		z.node = sdk.MakeNode(time.Now().UnixMilli())
		z.udpCom = &UdpConn{
			interrupted: false,
			fd:          int(fd),
			udp:         conn,
			ztService:   z,
			node:        z.node,
		}
		z.tunTapAdapter = MakeTunTapAdapter(z, networkId, z.node)
		result := z.node.NodeInit(z.dataStore, z.dataStore, z.udpCom, z, z.tunTapAdapter, z, nil)
		if result == sdk.RESULT_OK {
			log.Println(ZeroTierTag, "ZeroTierOne Node Initialized")
		} else {
			log.Println(ZeroTierTag, "Error starting ZT1 Node: ", result)
			return 2
		}
		address := z.node.Address()
		go z.udpCom.Start()

		//TODO js calbackl save node
		go func() {
			log.Println(ZeroTierTag, "ZeroTierOne Service Started")
			log.Println(ZeroTierTag, "This Node Address: ", utils.AddressToString(address))
			for !z.interrupted {
				newDeadline := make([]int64, 1)
				var taskDeadline = z.nextBackgroundTaskDeadline
				var currentTime = time.Now().UnixMilli()
				var cmp int64 = taskDeadline - currentTime
				if cmp <= 0 {
					log.Println(ZeroTierTag, "ProcessBackgroundTasks: ", cmp)
					taskResult := z.node.ProcessBackgroundTasks(currentTime, newDeadline)
					if taskResult != sdk.RESULT_OK {
						log.Println(ZeroTierTag, "Error on processBackgroundTasks: ", taskResult)
						z.Shutdown()
					}
					z.nextBackgroundTaskDeadline = newDeadline[0]
				}
				if cmp > 0 {
					time.Sleep(time.Duration(cmp) * time.Millisecond)
				} else {
					time.Sleep(100 * time.Millisecond)
				}

			}
			log.Println(ZeroTierTag, "ZeroTierOne Service Ended")
		}()
	}
	z.joinNetwork(networkId)
	return 0
}

/**
* 加入 ZT 网络
 */
func (z *ZeroTierOneService) joinNetwork(networkId int64) {
	if z.node == nil {
		log.Println(ZeroTierTag, "Can't join network if ZeroTier isn't running")
		return
	}
	// 连接到新网络
	var result = z.node.Join(networkId)
	// TODO
	if result != sdk.RESULT_OK {
		// z.eventBus.post(new ErrorEvent(result));
		return
	}
	// 连接后事件
	// this.eventBus.post(new AfterJoinNetworkEvent());
}
func (z *ZeroTierOneService) LeaveNetwork(networkId int64) {
	if z.node == nil {
		log.Println(ZeroTierTag, "Can't leave network if ZeroTier isn't running")
		return
	}
	var result = z.node.Leave(networkId)
	if result != sdk.RESULT_OK {
		bridge.SendEvent(bridge.OnEvent, map[string]string{
			"type":   "ErrorEvent",
			"result": result.String(),
		})
		return
	}

	var networkConfigs = z.node.NetworkConfigs()
	if networkConfigs != nil && len(networkConfigs) != 0 {
		return
	}
	z.stopZeroTier()
}

func (s *ZeroTierOneService) OnEvent(e sdk.Event) {
	log.Println(ZeroTierTag, "Event: "+e.String())
	if s.node.IsInited() {
		status, _ := json.Marshal(s.node.Status())
		version, _ := json.Marshal(s.node.Version())
		log.Println(ZeroTierTag, "status: ", string(status))
		bridge.SendEvent(bridge.OnEvent, map[string]any{
			"type":    "NodeStatusEvent",
			"status":  string(status),
			"verison": string(version),
		})
	}
}
func (s *ZeroTierOneService) OnTrace(trace string) {
	log.Println(ZeroTierTag, "Trace: ", trace)
}
func (s *ZeroTierOneService) GetVirtualNetworkConfig(j int64) *sdk.VirtualNetworkConfig {
	return s.virtualNetworkConfigMap[j]
}
func (s *ZeroTierOneService) SetVirtualNetworkConfig(j int64, virtualNetworkConfig *sdk.VirtualNetworkConfig) *sdk.VirtualNetworkConfig {
	s.virtualNetworkConfigMap[j] = virtualNetworkConfig
	return virtualNetworkConfig
}
func (s *ZeroTierOneService) clearVirtualNetworkConfig(j int64) {
	delete(s.virtualNetworkConfigMap, j)
}

func (s *ZeroTierOneService) SetNextBackgroundTaskDeadline(j int64) {
	s.nextBackgroundTaskDeadline = j
}
func (s *ZeroTierOneService) Shutdown() {
	s.stopZeroTier()
}
func (s *ZeroTierOneService) stopZeroTier() {
	s.interrupted = true
	if s.udpCom != nil {
		s.udpCom.Close()
		s.udpCom = nil
	}
	if s.node != nil {
		s.node.Close()
		s.node = nil
	}
	if s.tunTapAdapter != nil {
		s.tunTapAdapter.Close()
	}

}
func (s *ZeroTierOneService) OnNetworkConfigurationUpdated(networkId int64, op sdk.VirtualNetworkConfigOperation, config *sdk.VirtualNetworkConfig) int {
	log.Println(ZeroTierTag, "Virtual Network Config Operation: ", op.String())

	switch op {
	case sdk.VIRTUAL_NETWORK_CONFIG_OPERATION_UP:
		log.Println(ZeroTierTag, "Network Type:", config.Type, " Network Status: ", config.Status, " Network Name: ", config.Name, config.Status)
		// 将网络配置的更新交给第一次 Update
		break
	case sdk.VIRTUAL_NETWORK_CONFIG_OPERATION_CONFIG_UPDATE:
		log.Println(ZeroTierTag, "Network Config Update!")
		old := s.GetVirtualNetworkConfig(networkId)
		s.SetVirtualNetworkConfig(networkId, config)
		tunConfig := s.GetTunnelConfig(networkId)
		jsonData, _ := json.Marshal(tunConfig)
		bridge.SendEvent(bridge.OnNetworkUpdated, map[string]any{
			"udpFd":         s.udpCom.fd,
			"changed":       !reflect.DeepEqual(old, config),
			"networkName":   config.Name,
			"networkStatus": int(config.Status),
			"tunnelConfig":  string(jsonData),
		})
		break
	case sdk.VIRTUAL_NETWORK_CONFIG_OPERATION_DOWN:
	case sdk.VIRTUAL_NETWORK_CONFIG_OPERATION_DESTROY:
		log.Println(ZeroTierTag, "Network Down!")
		s.clearVirtualNetworkConfig(networkId)
		break
	}
	return 0

}

func (z *ZeroTierOneService) UpdateTunnelConfig(tunFd int, networkId int64) bool {
	virtualNetworkConfig := z.GetVirtualNetworkConfig(networkId)
	if virtualNetworkConfig == nil {
		return false
	}
	z.tunTapAdapter.ClearRouteMap()
	// 配置 VPN js
	log.Println(ZeroTierTag, "Configuring VpnService.Builder")
	var assignedAddresses = virtualNetworkConfig.AssignedAddresses
	log.Println(ZeroTierTag, "address length: ", len(assignedAddresses))

	go z.tunTapAdapter.start(tunFd)
	return true
}

type LinkAddress struct {
	Address string `json:"address"`
	Family  int    `json:"family"` // 1: ipv4 2 ipv6
}
type LinkAddressWithPrefix struct {
	Address      LinkAddress `json:"address"`
	PrefixLength int         `json:"prefixLength"`
}
type RouteInfo struct {
	Destination    LinkAddressWithPrefix `json:"destination"`
	Interface      string                `json:"interface"`
	Gateway        *LinkAddress          `json:"gateway"`
	HasGateway     bool                  `json:"hasGateway"`
	IsDefaultRoute bool                  `json:"isDefaultRoute"`
}

func MakeRouteInfo(destination LinkAddressWithPrefix) *RouteInfo {
	return &RouteInfo{
		Destination: destination,
		Interface:   "",
		Gateway: &LinkAddress{
			Address: "",
			Family:  1,
		},
		HasGateway:     false,
		IsDefaultRoute: false,
	}
}

type TunelConfig struct {
	Mtu                 int                      `json:"mtu"`
	Addresses           []*LinkAddressWithPrefix `json:"addresses"`
	Routes              []*RouteInfo             `json:"routes"`
	DnsAddresses        []string                 `json:"dnsAddresses"`
	TrustedApplications []string                 `json:"trustedApplications"`
	BlockedApplications []string                 `json:"blockedApplications"`
}

func (s *ZeroTierOneService) GetTunnelConfig(networkId int64) *TunelConfig {
	var tunConfig = &TunelConfig{}
	var virtualNetworkConfig = s.GetVirtualNetworkConfig(networkId)
	var assignedAddresses = virtualNetworkConfig.AssignedAddresses
	log.Println(ZeroTierTag, "AssignedAddresses length: ", len(assignedAddresses))
	// 遍历 ZT 网络中当前设备的 IP 地址，组播配置
	for _, vpnAddress := range assignedAddresses {
		log.Println(ZeroTierTag, "Adding VPN Address: ", vpnAddress.Address, " Mac: ", utils.MacAddressToString(virtualNetworkConfig.Mac))
		ipv4 := vpnAddress.Address.To4()
		ipv6 := vpnAddress.Address.To16()
		if !s.disableIPv6 || ipv6 == nil {
			var address = vpnAddress.Address
			var port = vpnAddress.Port
			var route = utils.AddressToRoute(address, port)
			if route == nil {
				log.Println(ZeroTierTag, "NULL route calculated!")
				continue
			}

			// 计算 VPN 地址相关的组播 MAC 与 ADI
			var multicastGroup int64
			var multicastAdi int64
			family := 1
			if ipv4 != nil {
				// IPv4
				multicastGroup = utils.BROADCAST_MAC_ADDRESS
				buf := bytes.NewReader(ipv4)
				var result int32
				binary.Read(buf, binary.BigEndian, &result)
				multicastAdi = int64(result)
				log.Println(ZeroTierTag, "ipv4 multicastAdi:", multicastAdi)
				family = 1
			} else {
				// IPv6
				buf := bytes.NewReader([]byte{0, 0, 0x33, 0x33, 0xFF, ipv6[13], ipv6[14], ipv6[15]})
				binary.Read(buf, binary.BigEndian, &multicastGroup)
				log.Println(ZeroTierTag, "ipv6 multicastAdi:", multicastAdi)
				multicastAdi = 0
				family = 2
			}
			// 订阅组播并添加至 TUN TAP 路由
			var result = s.node.MulticastSubscribe(networkId, multicastGroup, multicastAdi)
			if result != sdk.RESULT_OK {
				log.Println(ZeroTierTag, "Error joining multicast group")
			} else {
				log.Println(ZeroTierTag, "Joined multicast group")
			}
			vpnAddress := LinkAddressWithPrefix{Address: LinkAddress{Address: address.String(), Family: family}, PrefixLength: port}
			tunConfig.Addresses = append(tunConfig.Addresses, &vpnAddress)
			vpnRoute := LinkAddressWithPrefix{Address: LinkAddress{Address: route.String(), Family: family}, PrefixLength: port}
			tunConfig.Routes = append(tunConfig.Routes, MakeRouteInfo(vpnRoute))
			s.tunTapAdapter.AddRouteAndNetwork(&Route{
				Address: route,
				Prefix:  port,
			}, networkId)
		}

	}
	log.Println(ZeroTierTag, "Routes length: ", len(virtualNetworkConfig.Routes))
	// 遍历网络的路由规则，将网络负责路由的地址路由至 VPN
	var v4Loopback = net.ParseIP("0.0.0.0")
	var v6Loopback = net.ParseIP("::")
	if len(virtualNetworkConfig.Routes) > 0 {
		for _, routeConfig := range virtualNetworkConfig.Routes {
			var target = routeConfig.Target
			var via = routeConfig.Via
			var targetAddress = target.Address
			var targetPort = target.Port
			var viaAddress = utils.AddressToRoute(targetAddress, targetPort)

			var isIPv6Route = targetAddress.To16() != nil || viaAddress.To16() != nil
			var isDisabledV6Route = s.disableIPv6 && isIPv6Route
			var shouldRouteToZerotier = viaAddress != nil && s.isRouteViaZeroTier || !viaAddress.Equal(v4Loopback) && !viaAddress.Equal(v6Loopback)

			if !isDisabledV6Route && shouldRouteToZerotier {
				//builder.addRoute(viaAddress, targetPort);
				routeInfo := MakeRouteInfo(LinkAddressWithPrefix{Address: LinkAddress{Address: viaAddress.String(), Family: 1}, PrefixLength: targetPort})

				tunConfig.Routes = append(tunConfig.Routes, routeInfo)
				route := &Route{
					Address: viaAddress,
					Prefix:  targetPort,
				}
				if via != nil {
					route.Gateway = via.Address
				}
				s.tunTapAdapter.AddRouteAndNetwork(route, networkId)
			}
		}
	}
	// ohos no support
	// 	builder.setMetered(false);
	//builder.addRoute(InetAddress.getByName("224.0.0.0"), 4);
	tunConfig.Routes = append(tunConfig.Routes, MakeRouteInfo(LinkAddressWithPrefix{Address: LinkAddress{Address: "224.0.0.0", Family: 1}, PrefixLength: 4}))

	// 配置 MTU
	mtu := virtualNetworkConfig.Mtu
	log.Println(ZeroTierTag, "MTU from Network Config: ", mtu)
	if mtu == 0 {
		mtu = 2800
	}
	tunConfig.Mtu = mtu

	tunConfig.DnsAddresses = make([]string, 0)
	tunConfig.TrustedApplications = make([]string, 0)
	tunConfig.BlockedApplications = make([]string, 0)
	log.Println(ZeroTierTag, "MTU Set: ", mtu)
	return tunConfig
}
