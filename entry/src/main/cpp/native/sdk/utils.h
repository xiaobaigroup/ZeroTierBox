//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_UTILS_H
#define ZEROTIERBOX_UTILS_H
#include <cstdint>
#include <sstream>
#include <string>

namespace utils {
    std::string AddressToHex(int64_t address) {
        std::stringstream ss;
        ss << std::hex << address;
        return ss.str();
    }

    int getIPVersion(char * bytes){
        return bytes[0] >> 4;
    }
}

#endif //ZEROTIERBOX_UTILS_H
