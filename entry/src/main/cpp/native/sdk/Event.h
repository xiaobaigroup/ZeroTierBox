//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_EVENT_H
#define ZEROTIERBOX_EVENT_H
#include <iostream>
#include <string>

// 定义枚举类型
enum Event {
    EVENT_UP = 0,
    EVENT_OFFLINE = 1,
    EVENT_ONLINE = 2,
    EVENT_DOWN = 3,
    EVENT_FATAL_ERROR_IDENTITY_COLLISION = 4,
    EVENT_TRACE = 5,
    EVENT_USER_MESSAGE = 6,
    EVENT_REMOTE_TRACE = 7
};

// 将 Event 转换为字符串
std::string toString(Event e) {
    switch (e) {
        case EVENT_UP:
            return "EVENT_UP";
        case EVENT_OFFLINE:
            return "EVENT_OFFLINE";
        case EVENT_ONLINE:
            return "EVENT_ONLINE";
        case EVENT_DOWN:
            return "EVENT_DOWN";
        case EVENT_FATAL_ERROR_IDENTITY_COLLISION:
            return "EVENT_FATAL_ERROR_IDENTITY_COLLISION";
        case EVENT_TRACE:
            return "EVENT_TRACE";
        case EVENT_USER_MESSAGE:
            return "EVENT_USER_MESSAGE";
        case EVENT_REMOTE_TRACE:
            return "EVENT_REMOTE_TRACE";
        default:
            return "Unknown(" + std::to_string(e) + ")";
    }
}

// 根据整数值获取对应的 Event 枚举值
Event fromInt(int id) {
    switch (id) {
        case 0:
            return EVENT_UP;
        case 1:
            return EVENT_OFFLINE;
        case 2:
            return EVENT_ONLINE;
        case 3:
            return EVENT_DOWN;
        case 4:
            return EVENT_FATAL_ERROR_IDENTITY_COLLISION;
        case 5:
            return EVENT_TRACE;
        case 6:
            return EVENT_USER_MESSAGE;
        case 7:
            return EVENT_REMOTE_TRACE;
        default:
            return EVENT_UP;  // 默认返回 EVENT_UP
    }
}
#endif //ZEROTIERBOX_EVENT_H
