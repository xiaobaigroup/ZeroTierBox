package tun

import (
	"log"
	"net"
	"time"

	"github.com/xiaobai/zeroTier/native/sdk"
)

const (
	UdpConnTAG = "UdpCom"
)

type UdpConn struct {
	fd          int
	udp         *net.UDPConn
	ztService   *ZeroTierOneService
	interrupted bool
}

func (u *UdpConn) OnSendPacketRequested(j int64, inetSocketAddress *sdk.AssignedAddress, bArr []byte, i int) int {
	if u.udp == nil {
		log.Println(UdpConnTAG, "Attempted to send packet on a null socket")
		return -1
	}
	//DatagramPacket datagramPacket = new DatagramPacket(bArr, bArr.length, inetSocketAddress);
	log.Println(UdpConnTAG, "Sent", len(bArr), "bytes to", inetSocketAddress.Address, inetSocketAddress.Port)
	serverAddress := net.UDPAddr{
		IP:   inetSocketAddress.Address,
		Port: inetSocketAddress.Port,
	}
	u.udp.WriteToUDP(bArr, &serverAddress)
	return 0
}

func (u *UdpConn) Start() {
	log.Println(UdpConnTAG, "UDP Listen Started.")
	defer u.udp.Close()
	jArr := make([]int64, 1)
	bArr := make([]byte, 16384)
	for !u.interrupted {
		jArr[0] = 0
		n, remoteAddr, err := u.udp.ReadFromUDP(bArr)
		if err != nil {
			log.Println(UdpConnTAG, "ReadFromUDP Error", remoteAddr, err)
		}
		if n > 0 {
			bArr2 := bArr[:n]
			log.Println(UdpConnTAG, "Got", n, "Bytes From: ", remoteAddr)
			if u.ztService.GetNode() != nil {
				processWirePacket := u.ztService.GetNode().ProcessWirePacket(time.Now().UnixMilli(), -1, sdk.AssignedAddress{
					Address: remoteAddr.IP,
					Port:    remoteAddr.Port,
				}, bArr2, jArr)
				if processWirePacket != sdk.RESULT_OK {
					log.Println(UdpConnTAG, "processWirePacket returned: "+processWirePacket.String())
					u.ztService.Shutdown()
					break
				}
			} else {
				u.ztService.Shutdown()
				break
			}

			log.Println(UdpConnTAG, "setDealine", jArr[0])
			u.ztService.SetNextBackgroundTaskDeadline(jArr[0])
		} else {
			log.Println(UdpConnTAG, "Got 0")
		}
	}
	log.Println(UdpConnTAG, "UDP Listen Thread Ended.")
}
func (u *UdpConn) Close() {
	u.interrupted = true
	if u.udp != nil {
		u.udp.Close()
	}
}
