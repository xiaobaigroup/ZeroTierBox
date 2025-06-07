//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_INTERFACE_H
#define ZEROTIERBOX_INTERFACE_H
#include "ZeroTierOne.h"
#include <vector>
#include <string>

class AssignedAddress;
class VirtualNetworkConfig;
class Event;
class VirtualNetworkConfigOperation;

// DataStoreGetListener 抽象类
class DataStoreGetListener {
public:
    virtual ~DataStoreGetListener() {}
    virtual int64_t OnDataStoreGet(const std::string &name, void * buffer, unsigned int bufferLength) = 0;
};

// DataStorePutListener 抽象类
class DataStorePutListener {
public:
    virtual ~DataStorePutListener() {}
    virtual int OnDataStorePut(const std::string &name, const void *buffer, int bufferLength, bool secure) = 0;
    virtual int OnDelete(const std::string &name) = 0;
};

// VirtualNetworkFrameListener 抽象类
class VirtualNetworkFrameListener {
public:
    virtual ~VirtualNetworkFrameListener() {}
    virtual void onVirtualNetworkFrame(
        int64_t networkId, 
        int64_t srcMac, 
        int64_t destMac, 
        int etherType, 
        int vlanId,
        const void * frameData,
        unsigned int frameSize
    ) = 0;
};

// EventListener 抽象类
class EventListener {
public:
    virtual ~EventListener() {}
    virtual void OnEvent(const ZT_Event &event) = 0;
    virtual void OnTrace(const std::string &message) = 0;
};

// VirtualNetworkConfigListener 抽象类
class VirtualNetworkConfigListener {
public:
    virtual ~VirtualNetworkConfigListener() {}
    virtual int OnNetworkConfigurationUpdated(
        int64_t nwid, 
        enum ZT_VirtualNetworkConfigOperation op,
        const ZT_VirtualNetworkConfig *config) = 0;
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
    virtual int OnSendPacketRequested(
        int64_t localSocket, 
        const struct sockaddr_storage *remoteAddr,
        const void* packetData,
        unsigned int packetLength,
        unsigned int ttl
        ) = 0;
};

#endif //ZEROTIERBOX_INTERFACE_H
