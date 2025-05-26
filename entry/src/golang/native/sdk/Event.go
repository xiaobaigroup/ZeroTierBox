package sdk

import (
	"fmt"
)

// Event 枚举类型
type Event int

// 使用 const 和 iota 来模拟 Java 中的 Event 枚举
const (
	EVENT_UP                             Event = iota // 0
	EVENT_OFFLINE                                     // 1
	EVENT_ONLINE                                      // 2
	EVENT_DOWN                                        // 3
	EVENT_FATAL_ERROR_IDENTITY_COLLISION              // 4
	EVENT_TRACE                                       // 5
	EVENT_USER_MESSAGE                                // 6
	EVENT_REMOTE_TRACE                                // 7
)

// 获取 Event 对应的字符串描述
func (e Event) String() string {
	switch e {
	case EVENT_UP:
		return "EVENT_UP"
	case EVENT_OFFLINE:
		return "EVENT_OFFLINE"
	case EVENT_ONLINE:
		return "EVENT_ONLINE"
	case EVENT_DOWN:
		return "EVENT_DOWN"
	case EVENT_FATAL_ERROR_IDENTITY_COLLISION:
		return "EVENT_FATAL_ERROR_IDENTITY_COLLISION"
	case EVENT_TRACE:
		return "EVENT_TRACE"
	case EVENT_USER_MESSAGE:
		return "EVENT_USER_MESSAGE"
	case EVENT_REMOTE_TRACE:
		return "EVENT_REMOTE_TRACE"
	default:
		return fmt.Sprintf("Unknown(%d)", e)
	}
}

// 从整数获取对应的 Event 枚举值
func (e Event) FromInt(id int) Event {
	switch id {
	case 0:
		return EVENT_UP
	case 1:
		return EVENT_OFFLINE
	case 2:
		return EVENT_ONLINE
	case 3:
		return EVENT_DOWN
	case 4:
		return EVENT_FATAL_ERROR_IDENTITY_COLLISION
	case 5:
		return EVENT_TRACE
	case 6:
		return EVENT_USER_MESSAGE
	case 7:
		return EVENT_REMOTE_TRACE
	default:
		return 0
	}
}
