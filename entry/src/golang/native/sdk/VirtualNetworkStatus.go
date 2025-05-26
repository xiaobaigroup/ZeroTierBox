package sdk

import (
	"errors"
	"fmt"
)

// 定义枚举常量
type VirtualNetworkStatus int

const (
	// 状态定义
	NETWORK_STATUS_REQUESTING_CONFIGURATION VirtualNetworkStatus = iota // 0
	NETWORK_STATUS_OK                                                   // 1
	NETWORK_STATUS_ACCESS_DENIED                                        // 2
	NETWORK_STATUS_NOT_FOUND                                            // 3
	NETWORK_STATUS_PORT_ERROR                                           // 4
	NETWORK_STATUS_CLIENT_TOO_OLD                                       // 5
	NETWORK_STATUS_AUTHENTICATION_REQUIRED                              // 6
)

// 将枚举值转换为字符串
func (v VirtualNetworkStatus) String() string {
	switch v {
	case NETWORK_STATUS_REQUESTING_CONFIGURATION:
		return "NETWORK_STATUS_REQUESTING_CONFIGURATION"
	case NETWORK_STATUS_OK:
		return "NETWORK_STATUS_OK"
	case NETWORK_STATUS_ACCESS_DENIED:
		return "NETWORK_STATUS_ACCESS_DENIED"
	case NETWORK_STATUS_NOT_FOUND:
		return "NETWORK_STATUS_NOT_FOUND"
	case NETWORK_STATUS_PORT_ERROR:
		return "NETWORK_STATUS_PORT_ERROR"
	case NETWORK_STATUS_CLIENT_TOO_OLD:
		return "NETWORK_STATUS_CLIENT_TOO_OLD"
	case NETWORK_STATUS_AUTHENTICATION_REQUIRED:
		return "NETWORK_STATUS_AUTHENTICATION_REQUIRED"
	default:
		return "Unknown"
	}
}

// 根据整数值返回对应的枚举类型
func (v VirtualNetworkStatus) FromInt(id int) (VirtualNetworkStatus, error) {
	switch id {
	case 0:
		return NETWORK_STATUS_REQUESTING_CONFIGURATION, nil
	case 1:
		return NETWORK_STATUS_OK, nil
	case 2:
		return NETWORK_STATUS_ACCESS_DENIED, nil
	case 3:
		return NETWORK_STATUS_NOT_FOUND, nil
	case 4:
		return NETWORK_STATUS_PORT_ERROR, nil
	case 5:
		return NETWORK_STATUS_CLIENT_TOO_OLD, nil
	case 6:
		return NETWORK_STATUS_AUTHENTICATION_REQUIRED, nil
	default:
		return 0, errors.New("Unhandled value: " + fmt.Sprintf("%d", id))
	}
}
