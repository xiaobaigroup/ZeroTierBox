package utils

import (
	"fmt"
	"net"
	"testing"
)

// 测试 Add 函数
func TestAdd(t *testing.T) {
	ip := net.ParseIP("2001:db8::1")
	t.Logf("IPv6 to Multicast: %d\n", Ipv6ToMulticastAddress(ip))

	ipv4 := net.ParseIP("192.168.1.1")
	mask := addressToNetmask(ipv4.To4(), 24)

	t.Log("IPv4 Netmask (CIDR 24):", mask)

	ip, dr, _ := net.ParseCIDR("192.168.1.1/24")
	t.Log("IPv4 Netmask (CIDR 24):", dr.Mask)
	result := ip
	expected := "192.168.1.1"
	res := fmt.Sprintf("moons.d/%.16x.moon", uint64(1234567890123456789))
	t.Log("test string:", res)
	if result.String() == expected {
		t.Errorf("Add(2, 3) = %s; want %s", result, expected)
	}
}
