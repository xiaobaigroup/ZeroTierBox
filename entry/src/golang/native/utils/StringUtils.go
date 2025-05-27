package utils

import "fmt"

func MacAddressToString(mac int64) string {
	var macChars [6]uint8
	for i := 0; i < 6; i++ {
		macChars[i] = uint8(mac % 256)
		mac >>= 8
	}

	return fmt.Sprintf("%02x:%02x:%02x:%02x:%02x:%02x", macChars[5], macChars[4], macChars[3], macChars[2], macChars[1], macChars[0])
}
func NetworkIdToString(networkId int64) string {
	return fmt.Sprintf("%016x", networkId)
}
func AddressToHex(networkId int64) string {
	return fmt.Sprintf("%16x", networkId)
}
func AddressToString(address int64) string {
	return fmt.Sprintf("%010x", address)
}
func EtherTypeToString(etherType int64) string {
	return fmt.Sprintf("%04x", etherType)
}
