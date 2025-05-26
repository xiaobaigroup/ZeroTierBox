package sdk

import (
	"fmt"
	"net"
	"strings"
)

type VirtualNetworkConfig struct {
	Nwid              int64                  `json:"nwid"`
	Mac               int64                  `json:"mac"`
	Name              string                 `json:"name"`
	Status            VirtualNetworkStatus   `json:"status"`
	Type              VirtualNetworkType     `json:"type"`
	Mtu               int                    `json:"mtu"`
	Dhcp              bool                   `json:"dhcp"`
	Bridge            bool                   `json:"bridge"`
	BroadcastEnabled  bool                   `json:"broadcastEnabled"`
	PortError         int                    `json:"portError"`
	NetconfRevision   int64                  `json:"netconfRevision"`
	AssignedAddresses []*AssignedAddress     `json:"assignedAddresses"`
	Routes            []*VirtualNetworkRoute `json:"routes"`
	Dns               *VirtualNetworkDNS     `json:"dns"`
}
type VirtualNetworkRoute struct {
	/**
	 * Target network / netmask bits (in port field) or NULL or 0.0.0.0/0 for default
	 */
	Target *AssignedAddress `json:"target"`
	/**
	 * Gateway IP address (port ignored) or NULL (family == 0) for LAN-local (no gateway)
	 */
	Via    *AssignedAddress `json:"via"`
	Flags  int              `json:"flags"`
	Metric int              `json:"metric"`
}

func (r *VirtualNetworkRoute) String() string {
	return fmt.Sprintln("VirtualNetworkRoute(, , ,)", r.Target, r.Via, r.Flags, r.Metric)
}

type VirtualNetworkDNS struct {
	Domain      string             `json:"domain"`
	Server_addr []*AssignedAddress `json:"server_addr"`
}

type AssignedAddress struct {
	Address net.IP `json:"address"`
	Port    int    `json:"port"`
}

func (vnc *VirtualNetworkConfig) String() string {
	addresses := []string{}
	for _, addr := range vnc.AssignedAddresses {
		addresses = append(addresses, addr.Address.String())
	}
	routes := ""
	return fmt.Sprintf("VirtualNetworkConfig(%d, %d, %s, %v, %v, %d, %v, %v, %v, %d, %d, [%s], [%s], %v)",
		vnc.Nwid, vnc.Mac, vnc.Name, vnc.Status, vnc.Type, vnc.Mtu, vnc.Dhcp, vnc.Bridge,
		vnc.BroadcastEnabled, vnc.PortError, vnc.NetconfRevision, strings.Join(addresses, ", "), routes, vnc.Dns)
}

// Equals 比较两个虚拟网络配置是否相等
func (vnc *VirtualNetworkConfig) Equals(other *VirtualNetworkConfig) bool {
	if other == nil || vnc == nil {
		return false
	}

	// 检查字段是否相等
	if vnc.Nwid != other.Nwid || vnc.Mac != other.Mac || vnc.Name != other.Name ||
		vnc.Status != other.Status || vnc.Type != other.Type || vnc.Mtu != other.Mtu ||
		vnc.Dhcp != other.Dhcp || vnc.Bridge != other.Bridge || vnc.BroadcastEnabled != other.BroadcastEnabled ||
		vnc.PortError != other.PortError || vnc.NetconfRevision != other.NetconfRevision {
		return false
	}

	// // 比较 IP 地址
	// if !compareAddressLists(vnc.AssignedAddresses, other.AssignedAddresses) {
	// 	return false
	// }

	// // 比较路由
	// if !compareStringSlices(vnc.Routes, other.Routes) {
	// 	return false
	// }

	// 比较 DNS
	if vnc.Dns == nil && other.Dns != nil {
		return false
	}

	return true
}
