package tun

import (
	"net"
	"time"
)

/**
 * ARP 表项。记录 MAC 与 IPv4 地址的对应关系及记录时间
 */
type ARPEntry struct {
	Mac     int64
	Address net.IP
	Time    int64
}

/**
 * ARP 应答报文的所需数据。由于报文内容总是当前节点的 IP 与 MAC，因此仅记录应答报文目标的信息。
 */
type ARPReplyData struct {
	DestMac     int64
	DestAddress net.IP
}

/**
 * NDP 表项。记录 MAC 与 IPv6 地址的对应关系及记录时间
 */
type NDPEntry struct {
	Mac     int64
	Address net.IP
	Time    int64
}

func (a *ARPEntry) UpdateTime() {
	a.Time = time.Now().UnixMilli()
}

func (a *NDPEntry) UpdateTime() {
	a.Time = time.Now().UnixMilli()
}
