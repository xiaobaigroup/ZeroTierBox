package sdk

import (
	"fmt"
)

// VirtualNetworkConfigOperation 枚举类型
type VirtualNetworkConfigOperation int

// 使用 const 和 iota 来模拟 Java 中的 VirtualNetworkConfigOperation 枚举
const (
	VIRTUAL_NETWORK_CONFIG_OPERATION_UP            VirtualNetworkConfigOperation = iota + 1 // 1
	VIRTUAL_NETWORK_CONFIG_OPERATION_CONFIG_UPDATE                                          // 2
	VIRTUAL_NETWORK_CONFIG_OPERATION_DOWN                                                   // 3
	VIRTUAL_NETWORK_CONFIG_OPERATION_DESTROY                                                // 4
)

// 获取 VirtualNetworkConfigOperation 对应的字符串描述
func (v VirtualNetworkConfigOperation) String() string {
	switch v {
	case VIRTUAL_NETWORK_CONFIG_OPERATION_UP:
		return "VIRTUAL_NETWORK_CONFIG_OPERATION_UP"
	case VIRTUAL_NETWORK_CONFIG_OPERATION_CONFIG_UPDATE:
		return "VIRTUAL_NETWORK_CONFIG_OPERATION_CONFIG_UPDATE"
	case VIRTUAL_NETWORK_CONFIG_OPERATION_DOWN:
		return "VIRTUAL_NETWORK_CONFIG_OPERATION_DOWN"
	case VIRTUAL_NETWORK_CONFIG_OPERATION_DESTROY:
		return "VIRTUAL_NETWORK_CONFIG_OPERATION_DESTROY"
	default:
		return fmt.Sprintf("Unknown(%d)", v)
	}
}

// 从整数获取对应的 VirtualNetworkConfigOperation 枚举值
func (v VirtualNetworkConfigOperation) FromInt(id int) VirtualNetworkConfigOperation {
	switch id {
	case 1:
		return VIRTUAL_NETWORK_CONFIG_OPERATION_UP
	case 2:
		return VIRTUAL_NETWORK_CONFIG_OPERATION_CONFIG_UPDATE
	case 3:
		return VIRTUAL_NETWORK_CONFIG_OPERATION_DOWN
	case 4:
		return VIRTUAL_NETWORK_CONFIG_OPERATION_DESTROY
	default:
		return 0
	}
}
