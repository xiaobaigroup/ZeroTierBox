package sdk

import "fmt"

type ResultCode int

const (
	// Operation completed normally
	RESULT_OK ResultCode = 0
	// Call produced no error but no action was taken
	RESULT_OK_IGNORED = 1
	// Fatal errors (>=100, <1000)
	RESULT_FATAL_ERROR_OUT_OF_MEMORY     = 100
	RESULT_FATAL_ERROR_DATA_STORE_FAILED = 101
	RESULT_FATAL_ERROR_INTERNAL          = 102
	// Non-fatal errors
	RESULT_ERROR_NETWORK_NOT_FOUND     = 1000
	RESULT_ERROR_UNSUPPORTED_OPERATION = 1001
	RESULT_ERROR_BAD_PARAMETER         = 1002
)

// ResultCodeToString 将 ResultCode 转换为字符串
func (code ResultCode) String() string {
	switch code {
	case RESULT_OK:
		return "RESULT_OK"
	case RESULT_OK_IGNORED:
		return "RESULT_OK_IGNORED"
	case RESULT_FATAL_ERROR_OUT_OF_MEMORY:
		return "RESULT_FATAL_ERROR_OUT_OF_MEMORY"
	case RESULT_FATAL_ERROR_DATA_STORE_FAILED:
		return "RESULT_FATAL_ERROR_DATA_STORE_FAILED"
	case RESULT_FATAL_ERROR_INTERNAL:
		return "RESULT_FATAL_ERROR_INTERNAL"
	case RESULT_ERROR_NETWORK_NOT_FOUND:
		return "RESULT_ERROR_NETWORK_NOT_FOUND"
	case RESULT_ERROR_UNSUPPORTED_OPERATION:
		return "RESULT_ERROR_UNSUPPORTED_OPERATION"
	case RESULT_ERROR_BAD_PARAMETER:
		return "RESULT_ERROR_BAD_PARAMETER"
	default:
		return fmt.Sprintf("Unknown(%d)", code)
	}
}

// FromInt 根据整数值获取对应的 ResultCode
func (r ResultCode) FromInt(id int) ResultCode {
	switch id {
	case 0:
		return RESULT_OK
	case 1:
		return RESULT_OK_IGNORED
	case 100:
		return RESULT_FATAL_ERROR_OUT_OF_MEMORY
	case 101:
		return RESULT_FATAL_ERROR_DATA_STORE_FAILED
	case 102:
		return RESULT_FATAL_ERROR_INTERNAL
	case 1000:
		return RESULT_ERROR_NETWORK_NOT_FOUND
	case 1001:
		return RESULT_ERROR_UNSUPPORTED_OPERATION
	case 1002:
		return RESULT_ERROR_BAD_PARAMETER
	}
	return RESULT_OK
}

// IsFatal 判断错误代码是否为致命错误
func (r ResultCode) IsFatal() bool {
	return r >= 100 && r < 1000
}
