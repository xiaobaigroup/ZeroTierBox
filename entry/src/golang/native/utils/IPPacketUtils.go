package utils

import (
	"log"
	"net"
)

func GetSourceIP(bArr []byte) net.IP {
	ipVersion := GetIPVersion(bArr)
	if ipVersion == 4 {
		sourceIP := make([]byte, 4)
		// IPv4 source IP starts at byte 12
		copy(sourceIP, bArr[12:16])
		return net.IP(sourceIP)
	} else if ipVersion == 6 {
		sourceIP := make([]byte, 16)
		// IPv6 source IP starts at byte 8
		copy(sourceIP, bArr[8:24])
		return net.IP(sourceIP)
	}
	log.Println("Unknown IP version")
	return nil
}

func GetDestIP(bArr []byte) net.IP {
	ipVersion := GetIPVersion(bArr)
	if ipVersion == 4 {
		destIp := make([]byte, 4)
		// IPv4 source IP starts at byte 12
		copy(destIp, bArr[16:20])
		return net.IP(destIp)
	} else if ipVersion == 6 {
		destIp := make([]byte, 16)
		// IPv6 source IP starts at byte 8
		copy(destIp, bArr[24:40])
		return net.IP(destIp)
	}
	log.Println("Unknown IP version")
	return nil
}
func GetIPVersion(bArr []byte) byte {
	return bArr[0] >> 4
}

func CalculateCheckSum(data []byte, len int) uint16 {
	var sum uint32
	// 遍历每个 16-bit 字段
	for i := 0; i < len; i += 2 {
		// 组合两个字节为一个 16-bit 的 word
		word := uint32(data[i])<<8 | uint32(data[i+1])
		sum += word
		// 如果有溢出，处理进位
		if sum > 0xFFFF {
			sum -= 0xFFFF
		}
	}

	// 取反并返回 16 位校验和
	return uint16(^sum & 0xFFFF)
}
func ModifyIpPacket(ipPacket []byte, srcIp, destIp []byte) []byte {
	// 确保 IP 包的长度足够
	if len(ipPacket) < 20 {
		panic("IP packet is too short")
	}

	// 修改源 IP 地址（IP 头的 12 到 15 字节）
	copy(ipPacket[12:16], srcIp)
	copy(ipPacket[16:20], destIp)

	// 清空校验和字段（IP 头的 10 到 11 字节）
	ipPacket[10] = 0
	ipPacket[11] = 0

	// 重新计算校验和
	checksum := CalculateCheckSum(ipPacket, 20)

	// 将计算出的校验和填充到校验和字段
	ipPacket[10] = byte(checksum >> 8)
	ipPacket[11] = byte(checksum & 0xFF)

	return ipPacket
}

func CalculateChecksum(bArr []byte, j uint32, start int, end int) uint32 {
	i3 := end - start
	for i := start; i < end; i += 2 {
		// Add 16 bits (2 bytes)
		val := uint32(bArr[i])<<8 | uint32(bArr[i+1])
		j += val
		// Handle overflow by wrapping around
		if j > 0xFFFF {
			j = (j & 0xFFFF) + 1
		}
		i3 -= 2
	}
	// If there is a remaining byte (odd length)
	if i3 > 0 {
		j += uint32(bArr[start]) << 8
		if j > 0xFFFF {
			j = (j & 0xFFFF) + 1
		}
	}
	// Return the inverted checksum
	return ^j & 0xFFFF
}
