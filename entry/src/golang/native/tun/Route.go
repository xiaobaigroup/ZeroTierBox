package tun

import (
	"net"

	"github.com/xiaobai/zeroTier/native/utils"
)

type Route struct {
	Address net.IP
	Prefix  int
	Gateway net.IP
}

func (r *Route) BelongsToRoute(ip net.IP) bool {
	return r.Address.Equal(utils.AddressToRoute(ip, r.Prefix))
}
