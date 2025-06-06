//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_RESULTCODE_H
#define ZEROTIERBOX_RESULTCODE_H
#include <iostream>
#include <string>
#include <stdexcept>

// 定义枚举类型
enum ResultCode {
    RESULT_OK = 0,
    RESULT_OK_IGNORED = 1,
    RESULT_FATAL_ERROR_OUT_OF_MEMORY = 100,
    RESULT_FATAL_ERROR_DATA_STORE_FAILED = 101,
    RESULT_FATAL_ERROR_INTERNAL = 102,
    RESULT_ERROR_NETWORK_NOT_FOUND = 1000,
    RESULT_ERROR_UNSUPPORTED_OPERATION = 1001,
    RESULT_ERROR_BAD_PARAMETER = 1002
};

// 将 ResultCode 转换为字符串
std::string toString(ResultCode code) {
    switch (code) {
        case RESULT_OK:
            return "RESULT_OK";
        case RESULT_OK_IGNORED:
            return "RESULT_OK_IGNORED";
        case RESULT_FATAL_ERROR_OUT_OF_MEMORY:
            return "RESULT_FATAL_ERROR_OUT_OF_MEMORY";
        case RESULT_FATAL_ERROR_DATA_STORE_FAILED:
            return "RESULT_FATAL_ERROR_DATA_STORE_FAILED";
        case RESULT_FATAL_ERROR_INTERNAL:
            return "RESULT_FATAL_ERROR_INTERNAL";
        case RESULT_ERROR_NETWORK_NOT_FOUND:
            return "RESULT_ERROR_NETWORK_NOT_FOUND";
        case RESULT_ERROR_UNSUPPORTED_OPERATION:
            return "RESULT_ERROR_UNSUPPORTED_OPERATION";
        case RESULT_ERROR_BAD_PARAMETER:
            return "RESULT_ERROR_BAD_PARAMETER";
        default:
            return "Unknown(" + std::to_string(code) + ")";
    }
}

// 根据整数值获取对应的 ResultCode
ResultCode fromInt(int id) {
    switch (id) {
        case 0:
            return RESULT_OK;
        case 1:
            return RESULT_OK_IGNORED;
        case 100:
            return RESULT_FATAL_ERROR_OUT_OF_MEMORY;
        case 101:
            return RESULT_FATAL_ERROR_DATA_STORE_FAILED;
        case 102:
            return RESULT_FATAL_ERROR_INTERNAL;
        case 1000:
            return RESULT_ERROR_NETWORK_NOT_FOUND;
        case 1001:
            return RESULT_ERROR_UNSUPPORTED_OPERATION;
        case 1002:
            return RESULT_ERROR_BAD_PARAMETER;
        default:
            return RESULT_OK; // Default to RESULT_OK for unhandled ids
    }
}

// 判断错误代码是否为致命错误
bool isFatal(ResultCode code) {
    return code >= 100 && code < 1000;
}

#endif //ZEROTIERBOX_RESULTCODE_H
