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
#include <netdb.h>
#include <thread>
#include "Node.h"
#include "ARPTable.h"
#include "NDPTable.h"
#include "Route.h"
#include "Interface.h"
class ZeroTierOneService;

#define ARP_PACKET 2054
#define IPV4_PACKET 2048
#define IPV6_PACKET 34525

#define TUN_TAP_ADAPTER_TAG "TunTapAdapter"

inline bool isIPv4Multicast(const std::string& ipAddress) {
    // Convert string IP to binary format (network byte order)
    struct in_addr addr;
    if (inet_pton(AF_INET, ipAddress.c_str(), &addr) != 1) {
        std::cerr << "Invalid IPv4 address format.\n";
        return false;
    }

    // Get the first byte from the address (using bitwise AND to check multicast range)
    uint8_t firstByte = (addr.s_addr >> 24) & 0xFF;
    
    // Check if the first byte is in the multicast range (224 - 239)
    return (firstByte >= 224 && firstByte <= 239);
}

inline bool isIPv6Multicast(const std::string& ipAddress) {
    // IPv6 多播地址的第一个字节是 0xFF
     struct in6_addr addr;

    // 将字符串 IP 地址转换为 in6_addr 结构
    if (inet_pton(AF_INET6, ipAddress.c_str(), &addr) != 1) {
        std::cerr << "Invalid IPv6 address format." << std::endl;
        return false;
    }
    // 检查是否为多播地址（前缀 FF00::/8）
    return (addr.s6_addr[0] == 0xFF);

}

inline bool isNeighborSolicitation(const uint8_t* packetData, size_t length) {
    // 检查 IPv6 下一个头部是 ICMPv6 (58)
    // 检查 ICMPv6 类型是邻居请求 (135 = 255-121+1)
    return (length > 40) && 
           (packetData[6] == 58) && 
           (packetData[40] == 135);
}

inline bool isNeighborAdvertisement(const uint8_t* packetData, size_t length) {
    // 检查 IPv6 下一个头部是 ICMPv6 (58)
    // 检查 ICMPv6 类型是邻居通告 (136 = 255-120+1)
    return (length > 40) && 
           (packetData[6] == 58) && 
           (packetData[40] == 136);
}

inline int64_t multicastAddressToMAC(const std::string& ipAddress) {
    struct in_addr ipv4Addr;
    struct in6_addr ipv6Addr;

    // Try converting to IPv4
    if (inet_pton(AF_INET, ipAddress.c_str(), &ipv4Addr) == 1) {
        // IPv4 Address
        uint8_t address[4];
        memcpy(address, &ipv4Addr, sizeof(ipv4Addr));

        // Create IPv4 Multicast MAC: 01:00:5E:xx:xx:xx
        std::array<uint8_t, 6> mac = {0, 0, 0x1, 0, 0x5E, static_cast<uint8_t>(address[1] & 0x7F)};
        mac[5] = address[2];
        mac[4] = address[3];

        // Convert MAC to int64_t
        int64_t macLong = 0;
        for (size_t i = 0; i < mac.size(); i++) {
            macLong |= static_cast<int64_t>(mac[i]) << (8 * (5 - i)); // Big endian conversion
        }
        return macLong;
    } 
    
    // Try converting to IPv6
    else if (inet_pton(AF_INET6, ipAddress.c_str(), &ipv6Addr) == 1) {
        // IPv6 Address
        uint8_t address[16];
        memcpy(address, &ipv6Addr, sizeof(ipv6Addr));

        // Create IPv6 Multicast MAC: 33:33:xx:xx:xx:xx
        std::array<uint8_t, 6> mac = {0x33, 0x33, address[12], address[13], address[14], address[15]};

        // Convert MAC to int64_t
        int64_t macLong = 0;
        for (size_t i = 0; i < mac.size(); i++) {
            macLong |= static_cast<int64_t>(mac[i]) << (8 * (5 - i)); // Big endian conversion
        }
        return macLong;
    }

    // If the address is neither IPv4 nor IPv6, return 0
    return 0;
}


class TunTapAdapter: public VirtualNetworkFrameListener {
public:
    TunTapAdapter(ZeroTierOneService* service, int64_t networkId, Node* node);
private:
    ZeroTierOneService* service;
    int64_t networkId;
    Node* node;
    std::map<Route*, int64_t> routeMap;
    ARPTable* arpTable;
    NDPTable* ndpTable;
    bool interrupted;
    int tun_fd;
    std::thread receiveThread;
public:
    void close();
    void start(int fd);
    void onVirtualNetworkFrame(int64_t networkId, int64_t srcMac, int64_t destMac, int etherType, int vlanId, const void* frameData, unsigned int frameSize)  override ;
    void handleIPv4Packet(std::vector<uint8_t> packetData);
    void handleIPv6Packet(std::vector<uint8_t> packetData);
    Route* routeForDestination(const std::string& destAddress);
    void clearRouteMap();
    void addRouteAndNetwork(Route* route, uint64_t netid);
};


#endif //ZEROTIERBOX_TUNTAPADAPTER_H
