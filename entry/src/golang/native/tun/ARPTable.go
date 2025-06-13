package tun

import (
	"bytes"
	"encoding/binary"
	"log"
	"net"
	"sync"
	"time"
)

const (
	ENTRY_TIMEOUT int64 = 12000
	REPLY               = 2
	REQUEST             = 1
)

type ARPTable struct {
	entriesMap              map[int64]*ARPEntry
	inetAddressToMacAddress map[string]int64
	ipEntriesMap            map[string]*ARPEntry
	macAddressToInetAddress map[int64]net.IP
	mutex                   sync.Mutex
	timeoutTicker           *time.Ticker
	running                 bool
}

func NewARPTable() *ARPTable {
	arpTable := &ARPTable{
		entriesMap:              make(map[int64]*ARPEntry),
		inetAddressToMacAddress: make(map[string]int64),
		macAddressToInetAddress: make(map[int64]net.IP),
		ipEntriesMap:            make(map[string]*ARPEntry),
		timeoutTicker:           time.NewTicker(time.Second), // check every second
		running:                 true,
	}
	go arpTable.handleTimeouts()
	return arpTable
}
func (t *ARPTable) Stop() {
	t.running = false
}
func (t *ARPTable) handleTimeouts() {

}

func (t *ARPTable) setAddress(ip net.IP, j int64) {
	t.mutex.Lock()
	defer t.mutex.Unlock()
	arpEntry := &ARPEntry{
		Mac:     j,
		Address: ip,
		Time:    time.Now().UnixMilli(),
	}
	t.entriesMap[j] = arpEntry
	t.inetAddressToMacAddress[ip.String()] = j
	t.macAddressToInetAddress[j] = ip
	t.ipEntriesMap[ip.String()] = arpEntry
}
func (t *ARPTable) updateArpEntryTime(j int64) {

	arpEntry := t.entriesMap[j]

	if arpEntry != nil {
		arpEntry.UpdateTime()
	}
}
func (t *ARPTable) updateArpEntryTimeByIp(ip net.IP) {

	arpEntry := t.ipEntriesMap[ip.String()]
	if arpEntry != nil {
		arpEntry.UpdateTime()
	}
}
func (t *ARPTable) getMacForAddress(ip net.IP) int64 {

	mac, exists := t.inetAddressToMacAddress[ip.String()]
	if exists {
		t.updateArpEntryTime(mac)
	}
	return mac
}
func (t *ARPTable) GetRequestPacket(mac int64, srcIP, dstIP net.IP) []byte {
	return t.getARPPacket(REQUEST, mac, 0, srcIP, dstIP)
}
func (t *ARPTable) getReplyPacket(j, j2 int64, inetAddress, inetAddress2 net.IP) []byte {
	return t.getARPPacket(2, j, j2, inetAddress, inetAddress2)
}
func (t *ARPTable) getARPPacket(packetType int, srcMac, dstMac int64, srcIP, dstIP net.IP) []byte {
	packet := make([]byte, 28)
	packet[0] = 0
	packet[1] = 1
	packet[2] = 8
	packet[3] = 0
	packet[4] = 6
	packet[5] = 4
	packet[6] = 0
	packet[7] = byte(packetType)

	// Source MAC
	copy(packet[8:14], longToBytes(srcMac)[2:])

	// Source IP
	copy(packet[14:18], srcIP.To4())

	// Destination MAC
	copy(packet[18:24], longToBytes(dstMac)[2:])

	// Destination IP
	copy(packet[24:28], dstIP.To4())

	return packet
}

func (t *ARPTable) processARPPacket(packetData []byte) *ARPReplyData {
	log.Println("Processing ARP packet")

	// Extract addresses and MACs
	rawSrcMac := packetData[8:14]
	rawSrcIP := packetData[14:18]
	rawDstMac := packetData[18:24]
	rawDstIP := packetData[24:28]

	srcMac := bytesToLong(rawSrcMac)
	dstMac := bytesToLong(rawDstMac)

	// Parse IPs
	srcIP := net.IP(rawSrcIP)
	dstIP := net.IP(rawDstIP)

	// Update ARP table
	if srcMac != 0 && srcIP != nil {
		t.setAddress(srcIP, srcMac)
	}
	if dstMac != 0 && dstIP != nil {
		t.setAddress(dstIP, dstMac)
	}

	// Check ARP packet type (request or reply)
	packetType := packetData[7]
	if packetType == REQUEST {
		// ARP Request, return a reply
		log.Println("Reply needed")
		return &ARPReplyData{DestMac: srcMac, DestAddress: srcIP}
	}

	return nil
}

func bytesToLong(b []byte) int64 {
	return int64(binary.BigEndian.Uint64(append([]byte{0, 0}, b...)))
}
func longToBytes(j int64) []byte {
	// 创建一个 8 字节的字节缓冲区
	buf := new(bytes.Buffer)
	// 使用 BigEndian 将 long 转换为字节数组并写入缓冲区
	binary.Write(buf, binary.BigEndian, j)
	return buf.Bytes()
}

func (t *ARPTable) HasMacForAddress(ip net.IP) bool {
	t.mutex.Lock()
	defer t.mutex.Unlock()

	_, exists := t.inetAddressToMacAddress[ip.String()]

	log.Print(ZeroTierTag, "HasMacForAddress", exists, t.inetAddressToMacAddress)
	return exists
}

func main() {
	arpTable := NewARPTable()
	defer arpTable.timeoutTicker.Stop()

	// Example usage
	ip := net.ParseIP("192.168.1.1")
	mac := int64(0x112233445566)
	arpTable.setAddress(ip, mac)

	//fmt.Println("MAC for IP:", arpTable.getMacForAddress(ip))
}
