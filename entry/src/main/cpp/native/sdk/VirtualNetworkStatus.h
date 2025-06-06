//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_VIRTUALNETWORKSTATUS_H
#define ZEROTIERBOX_VIRTUALNETWORKSTATUS_H
#include <iostream>
#include <string>
#include <stdexcept>

// 定义枚举类型
enum VirtualNetworkStatus {
    NETWORK_STATUS_REQUESTING_CONFIGURATION = 0,
    NETWORK_STATUS_OK,
    NETWORK_STATUS_ACCESS_DENIED,
    NETWORK_STATUS_NOT_FOUND,
    NETWORK_STATUS_PORT_ERROR,
    NETWORK_STATUS_CLIENT_TOO_OLD,
    NETWORK_STATUS_AUTHENTICATION_REQUIRED
};

// 将枚举值转换为字符串
std::string toString(VirtualNetworkStatus status) {
    switch (status) {
        case NETWORK_STATUS_REQUESTING_CONFIGURATION:
            return "NETWORK_STATUS_REQUESTING_CONFIGURATION";
        case NETWORK_STATUS_OK:
            return "NETWORK_STATUS_OK";
        case NETWORK_STATUS_ACCESS_DENIED:
            return "NETWORK_STATUS_ACCESS_DENIED";
        case NETWORK_STATUS_NOT_FOUND:
            return "NETWORK_STATUS_NOT_FOUND";
        case NETWORK_STATUS_PORT_ERROR:
            return "NETWORK_STATUS_PORT_ERROR";
        case NETWORK_STATUS_CLIENT_TOO_OLD:
            return "NETWORK_STATUS_CLIENT_TOO_OLD";
        case NETWORK_STATUS_AUTHENTICATION_REQUIRED:
            return "NETWORK_STATUS_AUTHENTICATION_REQUIRED";
        default:
            return "Unknown";
    }
}

// 根据整数值返回对应的枚举类型
VirtualNetworkStatus fromInt(int id) {
    switch (id) {
        case 0:
            return NETWORK_STATUS_REQUESTING_CONFIGURATION;
        case 1:
            return NETWORK_STATUS_OK;
        case 2:
            return NETWORK_STATUS_ACCESS_DENIED;
        case 3:
            return NETWORK_STATUS_NOT_FOUND;
        case 4:
            return NETWORK_STATUS_PORT_ERROR;
        case 5:
            return NETWORK_STATUS_CLIENT_TOO_OLD;
        case 6:
            return NETWORK_STATUS_AUTHENTICATION_REQUIRED;
        default:
            throw std::invalid_argument("Unhandled value: " + std::to_string(id));
    }
}
#endif //ZEROTIERBOX_VIRTUALNETWORKSTATUS_H
