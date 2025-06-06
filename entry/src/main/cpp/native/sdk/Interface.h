//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_INTERFACE_H
#define ZEROTIERBOX_INTERFACE_H
#include <iostream>
#include <vector>
#include <string>

// Forward declarations
class AssignedAddress;
class VirtualNetworkConfig;
class Event;
class VirtualNetworkConfigOperation;

// DataStoreGetListener 抽象类
class DataStoreGetListener {
public:
    virtual ~DataStoreGetListener() {}
    virtual int64_t OnDataStoreGet(const std::string &name, std::vector<uint8_t> &outBuffer) = 0;
};

// DataStorePutListener 抽象类
class DataStorePutListener {
public:
    virtual ~DataStorePutListener() {}
    virtual int OnDataStorePut(const std::string &name, const std::vector<uint8_t> &buffer, bool secure) = 0;
    virtual int OnDelete(const std::string &name) = 0;
};

// VirtualNetworkFrameListener 抽象类
class VirtualNetworkFrameListener {
public:
    virtual ~VirtualNetworkFrameListener() {}
    virtual void OnVirtualNetworkFrame(int64_t nwid, int64_t srcMac, int64_t destMac, int64_t etherType,
                                        int64_t vlanId, const std::vector<uint8_t> &frameData) = 0;
};

// EventListener 抽象类
class EventListener {
public:
    virtual ~EventListener() {}
    virtual void OnEvent(const Event &event) = 0;
    virtual void OnTrace(const std::string &message) = 0;
};

// VirtualNetworkConfigListener 抽象类
class VirtualNetworkConfigListener {
public:
    virtual ~VirtualNetworkConfigListener() {}
    virtual int OnNetworkConfigurationUpdated(int64_t nwid, VirtualNetworkConfigOperation op,
                                               const VirtualNetworkConfig *config) = 0;
};

// PathChecker 抽象类
class PathChecker {
public:
    virtual ~PathChecker() {}
    virtual bool OnPathCheck(int64_t ztAddress, int64_t localSocket, const AssignedAddress *remoteAddress) = 0;
    virtual AssignedAddress *OnPathLookup(int64_t ztAddress, int ssFamily) = 0;
};

// PacketSender 抽象类
class PacketSender {
public:
    virtual ~PacketSender() {}
    virtual int OnSendPacketRequested(int64_t localSocket, const AssignedAddress *remoteAddr,
                                      const std::vector<uint8_t> &packetData, int ttl) = 0;
};

#endif //ZEROTIERBOX_INTERFACE_H
