package sdk

import (
	"errors"
	"fmt"
)

// 定义枚举常量
type VirtualNetworkType int

const (
	// 网络类型定义
	NETWORK_TYPE_PRIVATE VirtualNetworkType = iota // 0
	NETWORK_TYPE_PUBLIC                            // 1
)

// 将枚举值转换为字符串
func (v VirtualNetworkType) String() string {
	switch v {
	case NETWORK_TYPE_PRIVATE:
		return "NETWORK_TYPE_PRIVATE"
	case NETWORK_TYPE_PUBLIC:
		return "NETWORK_TYPE_PUBLIC"
	default:
		return "Unknown"
	}
}

// 根据整数值返回对应的枚举类型
func (v VirtualNetworkType) FromInt(id int) (VirtualNetworkType, error) {
	switch id {
	case 0:
		return NETWORK_TYPE_PRIVATE, nil
	case 1:
		return NETWORK_TYPE_PUBLIC, nil
	default:
		return 0, errors.New("Unhandled value: " + fmt.Sprintf("%d", id))
	}
}
