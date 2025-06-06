//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_VIRTUALNETWORKCONFIGOPERATION_H
#define ZEROTIERBOX_VIRTUALNETWORKCONFIGOPERATION_H
#include <iostream>
#include <string>

enum VirtualNetworkConfigOperation {
    VIRTUAL_NETWORK_CONFIG_OPERATION_UP = 1,
    VIRTUAL_NETWORK_CONFIG_OPERATION_CONFIG_UPDATE,
    VIRTUAL_NETWORK_CONFIG_OPERATION_DOWN,
    VIRTUAL_NETWORK_CONFIG_OPERATION_DESTROY
};

// 获取 VirtualNetworkConfigOperation 对应的字符串描述
std::string toString(VirtualNetworkConfigOperation op) {
    switch (op) {
        case VIRTUAL_NETWORK_CONFIG_OPERATION_UP:
            return "VIRTUAL_NETWORK_CONFIG_OPERATION_UP";
        case VIRTUAL_NETWORK_CONFIG_OPERATION_CONFIG_UPDATE:
            return "VIRTUAL_NETWORK_CONFIG_OPERATION_CONFIG_UPDATE";
        case VIRTUAL_NETWORK_CONFIG_OPERATION_DOWN:
            return "VIRTUAL_NETWORK_CONFIG_OPERATION_DOWN";
        case VIRTUAL_NETWORK_CONFIG_OPERATION_DESTROY:
            return "VIRTUAL_NETWORK_CONFIG_OPERATION_DESTROY";
        default:
            return "Unknown(" + std::to_string(op) + ")";
    }
}

// 从整数获取对应的 VirtualNetworkConfigOperation 枚举值
VirtualNetworkConfigOperation fromInt(int id) {
    switch (id) {
        case 1:
            return VIRTUAL_NETWORK_CONFIG_OPERATION_UP;
        case 2:
            return VIRTUAL_NETWORK_CONFIG_OPERATION_CONFIG_UPDATE;
        case 3:
            return VIRTUAL_NETWORK_CONFIG_OPERATION_DOWN;
        case 4:
            return VIRTUAL_NETWORK_CONFIG_OPERATION_DESTROY;
        default:
            return static_cast<VirtualNetworkConfigOperation>(0); // 返回一个无效值
    }
}

#endif //ZEROTIERBOX_VIRTUALNETWORKCONFIGOPERATION_H
