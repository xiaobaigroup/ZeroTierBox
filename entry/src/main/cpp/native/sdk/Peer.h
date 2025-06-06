//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_PEER_H
#define ZEROTIERBOX_PEER_H
#include "utils.h"
#include <ZeroTierOne.h>
#include <cstdint>

struct Peer {
    std::string address;
    int versionMajor;
    int versionMinor;
    int versionRev;
    int latency;

    Peer(ZT_Peer zp) {
        address = utils::AddressToHex(int64_t(zp.address));
        versionMajor = zp.versionMajor;
        versionMinor = zp.versionMinor;
        versionRev = zp.versionRev;
        latency = zp.latency;
    }
};

#endif //ZEROTIERBOX_PEER_H
