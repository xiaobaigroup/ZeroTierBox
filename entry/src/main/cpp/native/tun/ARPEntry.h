//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_ARPENTRY_H
#define ZEROTIERBOX_ARPENTRY_H
#include <string>
#include <netinet/in.h> // for IPv4/IPv6 address
#include <arpa/inet.h>  // for inet_ntop
#include <chrono>

static int64_t GetCurrentTimeMillis() {
    auto now = std::chrono::system_clock::now();
    auto epoch = now.time_since_epoch();
    auto timestamp = std::chrono::duration_cast<std::chrono::milliseconds>(epoch).count();
    return timestamp;
}


// ARP Entry structure (for IPv4)
struct ARPEntry {
    int64_t Mac;        // MAC address as a 64-bit integer
    std::string Address;  // IPv4 address as a string
    int64_t Time;      // Time of last update in milliseconds

    // Update the timestamp to current time in milliseconds
    void UpdateTime() {
        Time = GetCurrentTimeMillis();
    }
};

// ARP Reply Data structure
struct ARPReplyData {
    int64_t DestMac;    // Destination MAC address
    std::string DestAddress;  // Destination IP address (IPv4)

    ARPReplyData(int64_t mac, std::string ip) : DestMac(mac), DestAddress(ip) {}
};

// NDP Entry structure (for IPv6)
struct NDPEntry {
    int64_t Mac;        // MAC address as a 64-bit integer
    std::string Address;  // IPv6 address as a string
    int64_t Time;      // Time of last update in milliseconds

    // Update the timestamp to current time in milliseconds
    void UpdateTime() {
        Time = GetCurrentTimeMillis();
    }
};

// Function to convert sockaddr to string representation (IPv4 or IPv6)
inline std::string SockaddrToString(const sockaddr_storage &addr) {
    char str[INET6_ADDRSTRLEN];

    if (addr.ss_family == AF_INET) {  // IPv4
        struct sockaddr_in *ipv4 = (struct sockaddr_in *)&addr;
        inet_ntop(AF_INET, &ipv4->sin_addr, str, sizeof(str));
    } else if (addr.ss_family == AF_INET6) {  // IPv6
        struct sockaddr_in6 *ipv6 = (struct sockaddr_in6 *)&addr;
        inet_ntop(AF_INET6, &ipv6->sin6_addr, str, sizeof(str));
    } else {
        return "";
    }

    return std::string(str);
}
#endif //ZEROTIERBOX_ARPENTRY_H
