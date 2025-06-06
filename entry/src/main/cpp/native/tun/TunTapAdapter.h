//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_TUNTAPADAPTER_H
#define ZEROTIERBOX_TUNTAPADAPTER_H
#include <cstdint>
#include <iostream>
#include <fstream>
#include <cstring>
#include <thread>
#include <chrono>
#include <unistd.h>
#include "Node.h"
#include "ARPTable.h"
#include "NDPTable.h"
#include "Route.h"
#include "ztService.h"

#define ARP_PACKET 2054
#define IPV4_PACKET 2048
#define IPV6_PACKET 34525

#define TUN_TAP_ADAPTER_TAG "TunTapAdapter"

class TunTapAdapter {
public:
    TunTapAdapter(ZeroTierOneService* service, int64_t networkId, Node* node)
        : ztService(service), networkId(networkId), node(node), interrupted(false), tun_fd(-1), arpTable(nullptr), ndpTable(nullptr) {
        routeMap.clear();
    }
private:
    int64_t networkId;
    ZeroTierOneService* ztService;
    Node* node;
    std::map<Route*, int64_t> routeMap;
    ARPTable* arpTable;
    NDPTable* ndpTable;
    bool interrupted;
    int tun_fd;
    std::thread receiveThread;

public:
    
    void close() {
        interrupted = true;
        if (tun_fd != -1) {
            ::close(tun_fd);
        }
        if (arpTable) {
            arpTable->Stop();
        }
        if (ndpTable) {
            ndpTable->Stop();
        }
    }

    void start(int fd) {
        tun_fd = fd;
        if (!arpTable) {
            arpTable = new ARPTable();
        }
        if (!ndpTable) {
            ndpTable = new NDPTable();
        }
        std::cout << TUN_TAP_ADAPTER_TAG << " TUN Receive Thread Started" << std::endl;
        
        char buffer[32767];
        while (!interrupted) {
            bool noDataRead = true;
            int readCount = read(tun_fd, buffer, sizeof(buffer));
            if (readCount < 0) {
                std::cerr << TUN_TAP_ADAPTER_TAG << " Failed to read from TUN device: " << strerror(errno) << std::endl;
                std::this_thread::sleep_for(std::chrono::milliseconds(1000));
                continue;
            }
            if (readCount > 0) {
                std::cout << TUN_TAP_ADAPTER_TAG << " Sending packet to ZeroTier. " << readCount << " bytes." << std::endl;
                char* readData = buffer;
                 int ret = write(tun_fd, buffer, readCount);
                
                int ipVersion = utils::getIPVersion(readData);
                if (ipVersion == 4) {
                    handleIPv4Packet(readData, readCount);
                } else if (ipVersion == 6) {
                    handleIPv6Packet(readData, readCount);
                } else {
                    std::cerr << TUN_TAP_ADAPTER_TAG << " Unknown IP version" << std::endl;
                }
                noDataRead = false;
            }

            if (noDataRead) {
                std::this_thread::sleep_for(std::chrono::milliseconds(10));
            }
        }
        std::cout << TUN_TAP_ADAPTER_TAG << " TUN Receive Thread Ended" << std::endl;
    }

    void onVirtualNetworkFrame(int64_t networkId, int64_t srcMac, int64_t destMac, int etherType, int vlanId, const std::vector<uint8_t>& frameData) {
//        std::cout << TUN_TAP_ADAPTER_TAG << " Got Virtual Network Frame. "
//                  << " Network ID: " << utils::networkIdToString(networkId)
//                  << " Source MAC: " << utils::macAddressToString(srcMac)
//                  << " Dest MAC: " << utils::macAddressToString(destMac)
//                  << " Ether type: " << utils::etherTypeToString(etherType)
//                  << " VLAN ID: " << vlanId << " Frame Length: " << frameData.size() << std::endl;

        if (etherType == ARP_PACKET) {
            std::cout << TUN_TAP_ADAPTER_TAG << " Got ARP Packet" << std::endl;
//            ARPReplyData* arpReply = arpTable->processARPPacket(frameData);
//            if (arpReply->DestMac != 0 && !arpReply->DestAddress.empty()) {
//                NetworkConfig networkConfig = node->networkConfig(networkId);
//                auto localV4Address = utils::getIPv4Address(networkConfig);
//                if (!localV4Address.empty()) {
//                    std::vector<uint8_t> replyPacket = arpTable->getReplyPacket(networkConfig.mac, arpReply.destMac, localV4Address, arpReply.destAddress);
//                    ProcessVirtualNetworkFrameResult result = node->processVirtualNetworkFrame(time(0), networkId, networkConfig.mac, srcMac, ARP_PACKET, 0, replyPacket);
//                    if (result != ProcessVirtualNetworkFrameResult::RESULT_OK) {
//                        std::cerr << TUN_TAP_ADAPTER_TAG << " Error sending ARP packet: " << result.toString() << std::endl;
//                        return;
//                    }
//                    std::cout << TUN_TAP_ADAPTER_TAG << " ARP Reply Sent!" << std::endl;
//                }
//            }
        }
        else if (etherType == IPV4_PACKET) {
            std::cout << TUN_TAP_ADAPTER_TAG << " Got IPv4 packet. Length: " << frameData.size() << " Bytes" << std::endl;
            handleIPv4Packet((void*)frameData.data(), frameData.size());
        }
        else if (etherType == IPV6_PACKET) {
            std::cout << TUN_TAP_ADAPTER_TAG << " Got IPv6 packet. Length: " << frameData.size() << " Bytes" << std::endl;
            handleIPv6Packet((void*)frameData.data(), frameData.size());
        } else {
            std::cerr << TUN_TAP_ADAPTER_TAG << " Unknown Packet Type Received: 0x" << std::hex << (frameData[12] << 8 | frameData[13]) << std::endl;
        }
       
    }

    void handleIPv4Packet(void* packetData, size_t length) {
        // Implement IPv4 handling logic here similar to the Go version
    }

    void handleIPv6Packet(void* packetData, size_t length) {
        // Implement IPv6 handling logic here similar to the Go version
    }

    // Helper methods like multicastAddressToMAC, isIPv4Multicast, etc., can be defined here
};

//int main() {
//    // Initialize ZeroTier service and node
//    ZeroTierOneService ztService;
//    Node node;
//
//    // Create TunTapAdapter instance
//    int64_t networkId = 123456;
//    TunTapAdapter tunAdapter(&ztService, networkId, &node);
//
//    // Simulate opening a TUN device (for example, fd = 3)
//    int tun_fd = open("/dev/net/tun", O_RDWR);
//    if (tun_fd < 0) {
//        std::cerr << "Failed to open TUN device" << std::endl;
//        return 1;
//    }
//
//    tunAdapter.start(tun_fd);
//    return 0;
//}
#endif //ZEROTIERBOX_TUNTAPADAPTER_H
