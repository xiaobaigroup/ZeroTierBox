package tun

import (
	"encoding/binary"
	"log"
	"net"
	"sync"
	"time"

	"github.com/xiaobai/zeroTier/native/utils"
)

type NDPTable struct {
	entriesMap              map[int64]*ARPEntry
	inetAddressToMacAddress map[string]int64
	ipEntriesMap            map[string]*ARPEntry
	macAddressToInetAddress map[int64]net.IP
	mutex                   sync.Mutex
	timeoutTicker           *time.Ticker
	running                 bool
}

func NewNDPTable() *NDPTable {
	arpTable := &NDPTable{
		entriesMap:              make(map[int64]*ARPEntry),
		inetAddressToMacAddress: make(map[string]int64),
		macAddressToInetAddress: make(map[int64]net.IP),
		ipEntriesMap:            make(map[string]*ARPEntry),
		timeoutTicker:           time.NewTicker(time.Second), // check every second
		running:                 true,
	}
	return arpTable
}
func (t *NDPTable) handleTimeouts() {

}

func (t *NDPTable) setAddress(ip net.IP, j int64) {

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
func (t *NDPTable) updateNDPEntryTime(j int64) {
	t.mutex.Lock()
	defer t.mutex.Unlock()
	arpEntry := t.entriesMap[j]

	if arpEntry != nil {
		arpEntry.UpdateTime()
	}
}
func (t *NDPTable) updateNDPEntryTimeByIp(ip net.IP) {
	t.mutex.Lock()
	defer t.mutex.Unlock()
	arpEntry := t.ipEntriesMap[ip.String()]
	if arpEntry != nil {
		arpEntry.UpdateTime()
	}
}
func (t *NDPTable) GetMacForAddress(ip net.IP) int64 {
	t.mutex.Lock()
	defer t.mutex.Unlock()

	mac, exists := t.inetAddressToMacAddress[ip.String()]
	if exists {
		t.updateNDPEntryTime(mac)
	}
	return mac
}
func (t *NDPTable) GetRequestPacket(mac int64, srcIP, dstIP net.IP) []byte {
	return t.getARPPacket(REQUEST, mac, 0, srcIP, dstIP)
}
func (t *NDPTable) getARPPacket(packetType int, srcMac, dstMac int64, srcIP, dstIP net.IP) []byte {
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

func (t *NDPTable) processARPPacket(packetData []byte) *ARPReplyData {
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

func (t *NDPTable) HasMacForAddress(ip net.IP) bool {
	t.mutex.Lock()
	defer t.mutex.Unlock()

	_, exists := t.inetAddressToMacAddress[ip.String()]
	return exists
}
func (t *NDPTable) getNeighborSolicitationPacket(inetAddress, inetAddress2 net.IP, j int64) []byte {
	bArr := make([]byte, 72)

	// 将 inetAddress 拷贝到 bArr[0:16]
	copy(bArr[0:16], inetAddress)

	// 将 inetAddress2 拷贝到 bArr[16:32]
	copy(bArr[16:32], inetAddress2)

	// 将整数 32 写入 bArr[32:36]
	binary.BigEndian.PutUint32(bArr[32:36], 32)

	// 设置 bArr[39] 和 bArr[40]
	bArr[39] = 58
	// -121
	bArr[40] = byte(255 - 121 + 1)

	// 将 inetAddress2 拷贝到 bArr[48:64]
	copy(bArr[48:64], inetAddress2)

	// 将 long 类型的 j 转换为字节，并写入 bArr[64:72]
	longBytes := make([]byte, 8)
	binary.BigEndian.PutUint64(longBytes, uint64(j))
	copy(bArr[66:72], longBytes[2:8]) // 从 longBytes 中复制第 3 到第 8 字节

	// 计算校验和并将其写入 bArr[42:44]
	checksum := utils.CalculateChecksum(bArr, 0, 0, 72)
	binary.BigEndian.PutUint16(bArr[42:44], uint16(checksum))

	// 设置 bArr[0:40] 为 0
	for i := 0; i < 40; i++ {
		bArr[i] = 0
	}

	// 设置 bArr[0] 和 bArr[4:6]
	bArr[0] = 96
	binary.BigEndian.PutUint16(bArr[4:6], 32)

	// 设置 bArr[6] 和 bArr[7]
	bArr[6] = 58
	// -1
	bArr[7] = byte(255 - 1 + 1)

	// 将 inetAddress 拷贝到 bArr[8:24]
	copy(bArr[8:24], inetAddress)

	// 将 inetAddress2 拷贝到 bArr[24:40]
	copy(bArr[24:40], inetAddress2)

	return bArr
}
func (t *NDPTable) Stop() {
	t.running = false
}

// func main() {
// 	arpTable := NewARPTable()
// 	defer arpTable.timeoutTicker.Stop()

// 	// Example usage
// 	ip := net.ParseIP("192.168.1.1")
// 	mac := int64(0x112233445566)
// 	arpTable.setAddress(ip, mac)

// 	//fmt.Println("MAC for IP:", arpTable.getMacForAddress(ip))
// }
