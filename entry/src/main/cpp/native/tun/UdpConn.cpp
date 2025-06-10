//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#include "ARPEntry.h"
#include <hilog/log.h>
#include <iostream>
#include <unistd.h>
#include <UdpConn.h>
#include <ztService.h>

#undef LOG_TAG
#define LOG_TAG  "UdpConn"

UdpConn::UdpConn(ZeroTierOneService* ztService): ztService(ztService), node(nullptr), interrupted(false) {
    // Create a UDP socket
    fd = socket(AF_INET, SOCK_DGRAM, 0);
    if (fd < 0) {
        OH_LOG_ERROR(LOG_APP, "Error creating socket!");
        exit(1);
    }
    // Set up the server address
    memset(&serverAddr, 0, sizeof(serverAddr));
    serverAddr.sin_family = AF_INET;
    serverAddr.sin_addr.s_addr = INADDR_ANY;
    serverAddr.sin_port = htons(9994); // Choose a random port
}
  
int UdpConn::OnSendPacketRequested(int64_t localSocket, const struct sockaddr_storage* remoteAddr,
                                   const void* packetData,unsigned int packetLength, unsigned int ttl) {
    if (fd < 0) {
        OH_LOG_ERROR(LOG_APP, "Attempted to send packet on a null socket");
        return -1;
    }
    std::string remote = utils::getIPString(*remoteAddr);
    int  port = utils::getPort(*remoteAddr);
    OH_LOG_INFO(LOG_APP, "Sent %{public}d Bytes to: %{public}s: %{public}d", packetLength, remote.c_str(), port);
  
    struct sockaddr_in remoteAddr1;
    remoteAddr1.sin_family = AF_INET; // 确保 sin_family 是 AF_INET
    remoteAddr1.sin_port = htons(port); // 设置目标端口
    inet_pton(AF_INET, remote.c_str(), &remoteAddr1.sin_addr); // 设置目标 IP 地址

    int sentBytes = sendto(fd, packetData, packetLength, 0, reinterpret_cast<struct sockaddr*>(&remoteAddr1), sizeof(remoteAddr1));
    if (sentBytes < 0) {
        OH_LOG_ERROR(LOG_APP, "Error sending UDP packet! %{public}s", strerror(errno));
        return -1;
    }
    return 0;
}

void UdpConn::start() {
    std::cout << "UDP Listen Started." << std::endl;

    // Bind socket
    if (bind(fd, (struct sockaddr*)&serverAddr, sizeof(serverAddr)) < 0) {
        OH_LOG_ERROR(LOG_APP, "Bind failed!");
        return;
    }

    listenThread = std::thread([this]() {
        char buffer[16384];
        struct sockaddr_in remoteAddr;
        socklen_t addrLen = sizeof(remoteAddr);
        long jArr[1] = {0};

        while (!interrupted.load()) {
            int n = recvfrom(fd, buffer, sizeof(buffer), 0, (struct sockaddr*)&remoteAddr, &addrLen);
            if (n < 0) {
                OH_LOG_ERROR(LOG_APP, "Error receiving UDP packet!");
                continue;
            }
            std::string remoteAddress = inet_ntoa(remoteAddr.sin_addr);
            int remotePort = ntohs(remoteAddr.sin_port);
            OH_LOG_INFO(LOG_APP, "Got %{public}d Bytes From: %{public}s : %{public}d", n, remoteAddress.c_str(), remotePort);
            if (node != nullptr) {
                sockaddr_storage addr_storage;
                struct sockaddr_in *addr_in = (struct sockaddr_in *)&addr_storage;
                if (inet_pton(AF_INET, remoteAddress.c_str(), &addr_in->sin_addr) == 1) {
                    addr_in->sin_family = AF_INET;
                    addr_in->sin_port = htons(remotePort); // Set the port for IPv4
                }
                struct sockaddr_in6 *addr_in6 = (struct sockaddr_in6 *)&addr_storage;
                if (inet_pton(AF_INET6, remoteAddress.c_str(), &addr_in6->sin6_addr) == 1) {
                    addr_in6->sin6_family = AF_INET6;
                    addr_in6->sin6_port = htons(remotePort); // Set the port for IPv6
                }
                int processWirePacket = node-> ProcessWirePacket(
                    GetCurrentTimeMillis(), -1, &addr_storage, buffer, n, jArr
                );
                if (processWirePacket != 0) {
                    OH_LOG_ERROR(LOG_APP, "processWirePacket returned error code: %{public}d", processWirePacket);
                    node->Close();
                    break;
                }
            } else {
                node->Close();
                break;
            }
            //OH_LOG_INFO(LOG_APP, "setDeadline : %{public}ld", jArr[0]);
            ztService->setNextBackgroundTaskDeadline(jArr[0]);
        }
        OH_LOG_INFO(LOG_APP, "UDP Listen Thread Ended.");
    });
}

void UdpConn::close() {
    interrupted.store(true);
    if (listenThread.joinable()) {
        listenThread.join();
    }
    if (fd >= 0) {
        ::close(fd);
    }
}

