package utils

import (
	"encoding/binary"
	"math/big"
	"net"
)

// 常量定义
const BROADCAST_MAC_ADDRESS = 0xffffffffffff

// 获取指定CIDR的子网掩码
func addressToNetmask(address net.IP, cidr int) []byte {
	length := len(address)
	subnetLength := length*8 - cidr
	fullMasked := make([]byte, length)
	for i := 0; i < length; i++ {
		fullMasked[i] = 0xFF
	}

	if length == 4 { // IPv4地址
		netmask := make([]byte, 4)
		mask := binary.BigEndian.Uint32(fullMasked)
		mask >>= uint(subnetLength)
		mask <<= uint(subnetLength)
		binary.BigEndian.PutUint32(netmask, mask)
		return netmask
	} else { // IPv6地址
		if cidr == 0 {
			return make([]byte, length) // CIDR为0时返回全零的子网掩码
		}
		shiftedAddress := new(big.Int).SetBytes(fullMasked)
		shiftedAddress.Rsh(shiftedAddress, uint(subnetLength))
		shiftedAddress.Lsh(shiftedAddress, uint(subnetLength))
		shiftedBytes := shiftedAddress.Bytes()

		if len(shiftedBytes) == length {
			return shiftedBytes
		}
		// 高位为0时补充前缀零
		netmask := make([]byte, length)
		offset := length - len(shiftedBytes)
		copy(netmask[offset:], shiftedBytes)
		return netmask
	}
}

// 获取对应的网络前缀
func AddressToRoute(address net.IP, cidr int) net.IP {
	if cidr == 0 {
		// 如果CIDR为0，返回全零的地址
		if len(address) == 4 {
			return net.IPv4(0, 0, 0, 0)
		} else if len(address) == 16 {
			return net.IP(make([]byte, 16))
		}
	}
	return AddressToRouteNo0Route(address, cidr)
}

// 获取对应的网络前缀（不为0的情况）
func AddressToRouteNo0Route(address net.IP, cidr int) net.IP {
	netmask := addressToNetmask(address, cidr)
	rawAddress := make([]byte, len(netmask))
	for i := 0; i < len(netmask); i++ {
		rawAddress[i] = address[i] & netmask[i]
	}
	return net.IP(rawAddress)
}

// 将IPv6地址转为多播地址
func Ipv6ToMulticastAddress(address net.IP) int64 {
	if len(address) != 16 {
		return 0
	}
	return int64(binary.BigEndian.Uint64(append([]byte{0, 0, 51, 51, 0xFF}, address[13:]...)))
}
