//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_VIRTUALNETWORKTYPE_H
#define ZEROTIERBOX_VIRTUALNETWORKTYPE_H
#include <iostream>
#include <string>
#include <stdexcept>

// 定义枚举类型
enum VirtualNetworkType {
    NETWORK_TYPE_PRIVATE = 0,
    NETWORK_TYPE_PUBLIC
};

// 将枚举值转换为字符串
std::string toString(VirtualNetworkType type) {
    switch (type) {
        case NETWORK_TYPE_PRIVATE:
            return "NETWORK_TYPE_PRIVATE";
        case NETWORK_TYPE_PUBLIC:
            return "NETWORK_TYPE_PUBLIC";
        default:
            return "Unknown";
    }
}

// 根据整数值返回对应的枚举类型
VirtualNetworkType fromInt(int id) {
    switch (id) {
        case 0:
            return NETWORK_TYPE_PRIVATE;
        case 1:
            return NETWORK_TYPE_PUBLIC;
        default:
            throw std::invalid_argument("Unhandled value: " + std::to_string(id));
    }
}

#endif //ZEROTIERBOX_VIRTUALNETWORKTYPE_H
