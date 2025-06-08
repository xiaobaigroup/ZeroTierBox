//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_UDPCONN_H
#define ZEROTIERBOX_UDPCONN_H

#include "ARPEntry.h"
#include <thread>
#include <Node.h>
#include "Interface.h"
class ZeroTierOneService;

class UdpConn: public PacketSender {
public:
    UdpConn(ZeroTierOneService* ztService);
    ZeroTierOneService* ztService;
    int fd;
    struct sockaddr_in serverAddr;
    Node* node;
    std::atomic<bool> interrupted;
    std::thread listenThread;
    int OnSendPacketRequested(int64_t localSocket, const struct sockaddr_storage* remoteAddr,
                                       const void* packetData,unsigned int packetLength, unsigned int ttl) override;
    void start();
    void close();
};

#endif //ZEROTIERBOX_UDPCONN_H
