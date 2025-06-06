//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_ROUTE_H
#define ZEROTIERBOX_ROUTE_H
#include <iostream>
#include <string>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <bitset>

class Route {
public:
    std::string Address;
    int Prefix;
    std::string Gateway;

    Route(const std::string& address, int prefix, const std::string& gateway)
        : Address(address), Prefix(prefix), Gateway(gateway) {}
    // Function to check if an IP address belongs to the route
    bool BelongsToRoute(const std::string& ip) const {
        return AddressToRoute(ip, Prefix) == AddressToRoute(Address, Prefix);
    }

private:
    // Utility function to convert IP address to its network representation
    std::string AddressToRoute(const std::string& ip, int prefix) const {
        struct in_addr ipAddr;
        if (inet_pton(AF_INET, ip.c_str(), &ipAddr) != 1) {
            std::cerr << "Invalid IP address: " << ip << std::endl;
            return "";
        }

        // Convert IP to binary string
        std::bitset<32> ipBits(ipAddr.s_addr);

        // Create the mask from the prefix length
        std::bitset<32> mask(0xFFFFFFFF);
        mask >>= (32 - prefix); // Set the mask according to prefix length
        ipBits &= mask; // Apply the mask to the IP address

        // Convert back the result to IP format
        uint32_t networkAddr = ipBits.to_ulong();
        struct in_addr networkAddrStruct;
        networkAddrStruct.s_addr = htonl(networkAddr);

        return std::string(inet_ntoa(networkAddrStruct));
    }
};

//int main() {
//    Route route("192.168.1.0", 24, "192.168.1.1");
//
//    std::string ip = "192.168.1.100";
//    if (route.BelongsToRoute(ip)) {
//        std::cout << ip << " belongs to the route." << std::endl;
//    } else {
//        std::cout << ip << " does not belong to the route." << std::endl;
//    }
//
//    return 0;
//}
#endif //ZEROTIERBOX_ROUTE_H
