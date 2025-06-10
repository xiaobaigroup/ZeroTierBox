//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_UTILS_H
#define ZEROTIERBOX_UTILS_H
#include <arpa/inet.h>
#include <cstdint>
#include <sstream>
#include <string>

namespace utils {
    inline std::vector<uint8_t> ipStringToBytes(const std::string& ipString) {
         // 尝试解析为IPv4
        {
            std::vector<uint8_t> bytes(4);
            if (inet_pton(AF_INET, ipString.c_str(), bytes.data()) == 1) {
                return bytes;
            }
        }
    
        // 尝试解析为IPv6
        {
            std::vector<uint8_t> bytes(16);
            if (inet_pton(AF_INET6, ipString.c_str(), bytes.data()) == 1) {
                return bytes;
            }
        }
    
        throw std::runtime_error("Invalid IP address format");
    }
    inline std::vector<uint8_t> voidPtrToVector(const void* data, size_t length) {
        if (!data || length == 0) return {};
        
        const uint8_t* bytePtr = static_cast<const uint8_t*>(data);
        return std::vector<uint8_t>(bytePtr, bytePtr + length);
    }
    inline std::string AddressToHex(int64_t address) {
        std::stringstream ss;
        ss << std::hex << address;
        return ss.str();
    }

    inline int getIPVersion(char * bytes){
        return bytes[0] >> 4;
    }

    // 获取IP版本号
    inline uint8_t getIPVersion(const std::vector<uint8_t>& packet) {
        if (packet.empty()) {
            throw std::runtime_error("Empty packet");
        }
        return packet[0] >> 4;
    }
    inline std::string getIPString(const struct sockaddr_storage& storage) {
        char ipStr[INET6_ADDRSTRLEN];  // Buffer to hold IP string
    
        if (storage.ss_family == AF_INET) {  // IPv4
            struct sockaddr_in* addr = (struct sockaddr_in*)&storage;
            inet_ntop(AF_INET, &(addr->sin_addr), ipStr, sizeof(ipStr));
            return std::string(ipStr);
        } else if (storage.ss_family == AF_INET6) {  // IPv6
            struct sockaddr_in6* addr = (struct sockaddr_in6*)&storage;
            inet_ntop(AF_INET6, &(addr->sin6_addr), ipStr, sizeof(ipStr));
            return std::string(ipStr);
        } else {
            return "";  // Unknown address family
        }
    }
    inline uint16_t getPort(const struct sockaddr_storage& storage) {
        if (storage.ss_family == AF_INET) {  // IPv4
            struct sockaddr_in* addr = (struct sockaddr_in*)&storage;
            return ntohs(addr->sin_port);  // Convert port from network byte order to host byte order
        } else if (storage.ss_family == AF_INET6) {  // IPv6
            struct sockaddr_in6* addr = (struct sockaddr_in6*)&storage;
            return ntohs(addr->sin6_port);  // Convert port from network byte order to host byte order
        } else {
            return 0;  // Unknown address family
        }
    }
    // Helper function to convert IPv4 byte array to string
    inline std::string ipv4ToString(const std::vector<uint8_t>& ip) {
        std::ostringstream oss;
        for (size_t i = 0; i < ip.size(); ++i) {
            if (i > 0) oss << ".";
            oss << static_cast<int>(ip[i]);
        }
        return oss.str();
    }
    
    // Helper function to convert IPv6 byte array to string
    inline std::string ipv6ToString(const std::vector<uint8_t>& ip) {
        std::ostringstream oss;
        for (size_t i = 0; i < ip.size(); i += 2) {
            if (i > 0) oss << ":";
            oss << std::hex << (static_cast<int>(ip[i]) << 8 | static_cast<int>(ip[i+1]));
        }
        return oss.str();
    }
    // 获取源IP地址
    inline std::string getSourceIP(const std::vector<uint8_t>& bArr) {
        int ipVersion = getIPVersion(bArr);
        
        if (ipVersion == 4) {
            // IPv4: Extract the source IP from bytes 12-15
            if (bArr.size() < 16) {
                throw std::invalid_argument("Byte array is too small for IPv4 address.");
            }
            std::vector<uint8_t> ipv4Addr(bArr.begin() + 12, bArr.begin() + 16);
            return ipv4ToString(ipv4Addr);
        } else if (ipVersion == 6) {
            // IPv6: Extract the source IP from bytes 8-23
            if (bArr.size() < 24) {
                throw std::invalid_argument("Byte array is too small for IPv6 address.");
            }
            std::vector<uint8_t> ipv6Addr(bArr.begin() + 8, bArr.begin() + 24);
            return ipv6ToString(ipv6Addr);
        } else {
            throw std::invalid_argument("Unknown IP version.");
        }
      
    }
   
    // 获取目的IP地址
    inline std::string getDestinationIP(const std::vector<uint8_t>& packet) {
        const uint8_t version = getIPVersion(packet);
        if (version == 4) {
            // IPv4: Destination IP starts from byte 16 to byte 19
            if (packet.size() < 20) throw std::runtime_error("IPv4 packet too short");
            std::vector<uint8_t> destinationIP(packet.begin() + 16, packet.begin() + 20);
            return ipv4ToString(destinationIP);  // Convert to string
        } else if (version == 6) {
            // IPv6: Destination IP starts from byte 24 to byte 39
            if (packet.size() < 40) throw std::runtime_error("IPv6 packet too short");
            std::vector<uint8_t> destinationIP(packet.begin() + 24, packet.begin() + 40);
            return ipv6ToString(destinationIP);  // Convert to string
        }
        throw std::runtime_error("Unknown IP version");
    }
    // 计算校验和
    inline uint16_t calculateChecksum(const std::vector<uint8_t>& data) {
        uint32_t sum = 0;
        const size_t len = data.size();
        
        // 处理16-bit words
        for (size_t i = 0; i + 1 < len; i += 2) {
            sum += (data[i] << 8) | data[i + 1];
            if (sum > 0xFFFF) {
                sum -= 0xFFFF;
            }
        }
        
        // 处理奇数长度的情况
        if (len % 2 != 0) {
            sum += data[len - 1] << 8;
            if (sum > 0xFFFF) {
                sum -= 0xFFFF;
            }
        }
        
        return static_cast<uint16_t>(~sum & 0xFFFF);
    }

    // 修改IP包并重新计算校验和
    inline void modifyIPPacket(std::vector<uint8_t>& ipPacket,
                       const std::vector<uint8_t>& srcIP,
                       const std::vector<uint8_t>& destIP) {
        if (ipPacket.size() < 20) {
            throw std::runtime_error("IP packet is too short");
        }
        
        const uint8_t version = getIPVersion(ipPacket);
        const size_t srcPos = (version == 4) ? 12 : 8;
        const size_t destPos = (version == 4) ? 16 : 24;
        const size_t ipLen = (version == 4) ? 4 : 16;
        
        // 检查IP地址长度
        if (srcIP.size() != ipLen || destIP.size() != ipLen) {
            throw std::runtime_error("Invalid IP address length");
        }
        
        // 修改源和目的IP
        std::copy(srcIP.begin(), srcIP.end(), ipPacket.begin() + srcPos);
        std::copy(destIP.begin(), destIP.end(), ipPacket.begin() + destPos);
        
        // IPv4需要重新计算校验和
        if (version == 4) {
            // 清零校验和字段
            ipPacket[10] = 0;
            ipPacket[11] = 0;
            
            // 重新计算校验和
            uint16_t checksum = calculateChecksum(
                std::vector<uint8_t>(ipPacket.begin(), ipPacket.begin() + 20));
            ipPacket[10] = checksum >> 8;
            ipPacket[11] = checksum & 0xFF;
        }
    }

    // 带范围的校验和计算
    inline uint32_t calculateChecksumRange(const std::vector<uint8_t>& data,
                                   uint32_t initSum,
                                   size_t start,
                                   size_t end) {
        if (end > data.size() || start >= end) {
            throw std::out_of_range("Invalid range for checksum calculation");
        }
        
        uint32_t sum = initSum;
        size_t remaining = end - start;
        
        for (size_t i = start; i + 1 < end; i += 2) {
            sum += (data[i] << 8) | data[i + 1];
            if (sum > 0xFFFF) {
                sum = (sum & 0xFFFF) + 1;
            }
            remaining -= 2;
        }
        
        // 处理剩余字节
        if (remaining > 0) {
            sum += data[start] << 8;
            if (sum > 0xFFFF) {
                sum = (sum & 0xFFFF) + 1;
            }
        }
        
        return ~sum & 0xFFFF;
    }

    const uint64_t BROADCAST_MAC_ADDRESS = 0xffffffffffff;

    // Function to convert the IP address to subnet mask
    inline std::vector<uint8_t> addressToNetmask(const std::string& ipAddress, int cidr) {
        int length = (ipAddress.find(':') == std::string::npos) ? 4 : 16; // Check if it's IPv4 or IPv6
        int subnetLength = (length * 8) - cidr;
        std::vector<uint8_t> fullMasked(length, 0xFF);
    
        if (length == 4) {
            // IPv4 Address
            uint32_t mask = 0xFFFFFFFF;
            mask >>= subnetLength;
            mask <<= subnetLength;
    
            std::vector<uint8_t> netmask(4);
            netmask[0] = (mask >> 24) & 0xFF;
            netmask[1] = (mask >> 16) & 0xFF;
            netmask[2] = (mask >> 8) & 0xFF;
            netmask[3] = mask & 0xFF;
            return netmask;
        } else {
            // IPv6 Address
            if (cidr == 0) {
                return std::vector<uint8_t>(length, 0); // CIDR 0 means all zeros
            }
    
            // Create a vector to hold the shifted result
            std::vector<uint8_t> netmask(length, 0);
    
            int full_bits = length * 8;
            for (int i = 0; i < full_bits; ++i) {
                if (i < subnetLength) {
                    // Set the first subnetLength bits to 1 (network portion)
                    netmask[i / 8] |= (1 << (7 - (i % 8)));
                }
            }
    
            return netmask;
        }
    }
       // Function to get the network prefix (non-zero CIDR)
    inline std::string addressToRouteNo0Route(const std::string address, int cidr) {
        std::vector<uint8_t> netmask = addressToNetmask(address, cidr);
        std::vector<uint8_t> rawAddress(netmask.size());
        std::vector<uint8_t> ipBytes = utils::ipStringToBytes(address);
        for (size_t i = 0; i < netmask.size(); i++) {
            rawAddress[i] = static_cast<uint8_t>(ipBytes[i] & netmask[i]);
        }
        std::string route;
        for (const auto& byte : rawAddress) {
            route += std::to_string(byte) + ".";
        }
        route.pop_back();  // Remove the last dot
        return route;
    }

    // Function to get the network prefix
    inline std::string addressToRoute(const std::string& address, int cidr) {
        if (cidr == 0) {
            return std::string((address.find(':') == std::string::npos)? "0.0.0.0" : "::");
        }
        return addressToRouteNo0Route(address, cidr);
    }
    
    
    // Function to convert IPv6 address to multicast address
    inline uint64_t ipv6ToMulticastAddress(const std::string& ipv6Address) {
        std::vector<uint8_t> address(16);
        inet_pton(AF_INET6, ipv6Address.c_str(), &address[0]);
    
        // Check if address is IPv6
        if (address.size() != 16) {
            return 0;
        }
    
        // Convert to multicast MAC address 0x3333::FF:xx:xx:xx
        std::vector<uint8_t> mac = {0x33, 0x33, address[13], address[14], address[15]};
    
        uint64_t macLong = 0;
        for (size_t i = 0; i < mac.size(); ++i) {
            macLong |= static_cast<uint64_t>(mac[i]) << (8 * (5 - i));  // Big-endian order
        }
    
        return macLong;
    }


    
}

#endif //ZEROTIERBOX_UTILS_H
