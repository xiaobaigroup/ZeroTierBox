//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,

#include "TunTapAdapter.h"
#include "ztService.h"
#undef LOG_TAG
#define LOG_TAG  "TunTapAdapter"
#include <netinet/ip.h>
#include <arpa/inet.h>



std::string ipHeaderToString(const struct iphdr* ipHeader) {
    std::stringstream ss;
    
    ss << "===== IP 数据包头 =====" << "\n";
    ss << "版本: " << (unsigned int)ipHeader->version << "\n";
    ss << "头部长度: " << (unsigned int)ipHeader->ihl * 4 << " 字节" << "\n";
    ss << "服务类型: " << (unsigned int)ipHeader->tos << "\n";
    ss << "总长度: " << ntohs(ipHeader->tot_len) << " 字节" << "\n";
    ss << "标识: " << ntohs(ipHeader->id) << "\n";
    ss << "生存时间(TTL): " << (unsigned int)ipHeader->ttl << "\n";
    ss << "协议: " << (unsigned int)ipHeader->protocol << "\n";
    ss << "校验和: " << ntohs(ipHeader->check) << "\n";
    struct in_addr src, dst;
    src.s_addr = ipHeader->saddr;
    dst.s_addr = ipHeader->daddr;
    ss << "源IP地址: " << inet_ntoa(src) << "\n";
    ss << "目的IP地址: " << inet_ntoa(dst) << "\n";
    return ss.str();
}
std::string ipPacketToString(const u_char* packet, int length) {
    std::stringstream ss;
    const struct iphdr* ipHeader = (struct iphdr*)packet;
    
    ss << ipHeaderToString(ipHeader);
    
    int headerLength = ipHeader->ihl * 4;
    int payloadLength = length - headerLength;
    const u_char* payload = packet + headerLength;
    
    ss << "\n负载数据 (" << payloadLength << " 字节):" << "\n";
    
    // 以16进制格式添加负载数据
    for(int i = 0; i < payloadLength; i++) {
        ss << std::hex << std::setw(2) << std::setfill('0') 
           << (int)payload[i] << " ";
        
        if((i + 1) % 16 == 0) ss << "\n";
    }
    ss << std::dec << "\n";
    
    return ss.str();
}


TunTapAdapter::TunTapAdapter(ZeroTierOneService* service, int64_t networkId, Node* node):service(service),
    networkId(networkId), 
    node(node), 
    routeMap(), 
    arpTable(nullptr),
    ndpTable(nullptr), 
    interrupted(false),
    tun_fd(-1)
    {
    }

void TunTapAdapter::close() {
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
void TunTapAdapter::clearRouteMap(){
    routeMap.clear();
}
void TunTapAdapter::start(int fd) {
    tun_fd = fd;
    if (!arpTable) {
        arpTable = new ARPTable();
    }
    if (!ndpTable) {
        ndpTable = new NDPTable();
    }

    std::thread([this]() {
        OH_LOG_INFO(LOG_APP, "TUN Receive Thread Started");
        char buffer[32767];
        while (!interrupted) {
            bool noDataRead = true;
            int readCount = read(tun_fd, buffer, sizeof(buffer));
            if (readCount < 0) {
                OH_LOG_ERROR(LOG_APP, "Failed to read from TUN device: ", strerror(errno));
                std::this_thread::sleep_for(std::chrono::milliseconds(1000));
                continue;
            }
            if (readCount > 0) {
                OH_LOG_INFO(LOG_APP, "Sending packet to ZeroTier. %{public}d bytes.", readCount);
                char* readData = buffer;
                // int ret = write(tun_fd, buffer, readCount);
                
                int ipVersion = utils::getIPVersion(readData);
                if (ipVersion == 4) {
                    handleIPv4Packet(utils::voidPtrToVector(readData, readCount));
                } else if (ipVersion == 6) {
                    handleIPv6Packet(utils::voidPtrToVector(readData, readCount));
                } else {
                    OH_LOG_ERROR(LOG_APP, "Unknown IP version.", readCount);
                }
                noDataRead = false;
            }
            if (noDataRead) {
                std::this_thread::sleep_for(std::chrono::milliseconds(10));
            }
        }
        OH_LOG_INFO(LOG_APP, "TUN Receive Thread Ended");
    }).detach();
  
}
void TunTapAdapter::onVirtualNetworkFrame(int64_t networkId, int64_t srcMac, int64_t destMac, int etherType, int vlanId, const void* frameData, unsigned int frameSize)
{
    std::vector<uint8_t> package = utils::voidPtrToVector(frameData, frameSize);
    OH_LOG_INFO(LOG_APP, 
        "Got Virtual Network Frame. Network ID: %{public}s Source MAC: %{public}s Dest MAC: %{public}s Ether type: %{public}d VLAN ID: %{public}d",
        utils::AddressToHex(networkId).c_str(), utils::AddressToHex(srcMac).c_str(), utils::AddressToHex(destMac).c_str(), etherType, frameSize
    ); 

    if (etherType == ARP_PACKET) {
        OH_LOG_INFO(LOG_APP, "Got ARP Packet");
        
        ARPReplyData* arpReply = arpTable->processARPPacket(utils::voidPtrToVector(frameData, frameSize));
        if (arpReply!= nullptr && arpReply->DestMac != 0 && !arpReply->DestAddress.empty()) {
            ZT_VirtualNetworkConfig* networkConfig = node->networkConfig(networkId);
            std::string localV4Address;
             for (int i = 0; i < networkConfig->assignedAddressCount; ++i){
                struct sockaddr_storage address = networkConfig->assignedAddresses[i];
                if (address.ss_family == AF_INET){
                    localV4Address = utils::getIPString(address);
                    break;
                }
            }
            if (!localV4Address.empty()) {
                std::vector<int64_t> nextDeadline(1);
                std::vector<uint8_t> packetData = arpTable->GetReplyPacket(networkConfig->mac, arpReply->DestMac, localV4Address, arpReply->DestAddress);
                ZT_ResultCode result = node->ProcessVirtualNetworkFrame(time(0), networkId, networkConfig->mac, srcMac, ARP_PACKET, 0, packetData, &nextDeadline[0]);
                if (result != ZT_RESULT_OK) {
                    OH_LOG_INFO(LOG_APP, "Error sending ARP packet: %{public}d", result);
                    return;
                }
                OH_LOG_INFO(LOG_APP, "ARP Reply Sent!");
            }
        }
    }
    else if (etherType == IPV4_PACKET) {
        OH_LOG_INFO(LOG_APP, "Got IPv4 packet. Length: %{public}d Bytes", frameSize);
        try {
            std::string sourceIP = utils::getSourceIP(package);
            std::string destIP = utils::getDestinationIP(package);
           
            if (!sourceIP.empty() && arpTable) {
                if (isIPv4Multicast(sourceIP)) {
                    auto result = node->MulticastSubscribe(networkId, multicastAddressToMAC(sourceIP), 0);
                    if (result != ZT_RESULT_OK) {
                        OH_LOG_ERROR(LOG_APP, "Error when calling multicastSubscribe: %{public}d", static_cast<int>(result));
                    }
                } else {
                    arpTable->setAddress(sourceIP, srcMac);
                }
            }
            std::string targetIp = "10.244.186.134";
            if(sourceIP.starts_with("10.244") && destIP.starts_with("10.244")){
                int i = 1;
            }
            if (package[9] == 1) {
                // ohos 无法通过tunfd转发 手动转发
                OH_LOG_ERROR(LOG_APP, "Wirte ICMP packet. %{public}s, %{public}s", sourceIP.c_str(), destIP.c_str());
                write(tun_fd, frameData, frameSize);
                utils::modifyIPPacket(package, utils::ipStringToBytes(destIP),  utils::ipStringToBytes(sourceIP));
                handleIPv4Packet(package);
            } else {
                std::string info = ipPacketToString((const u_char*)frameData, frameSize);
                OH_LOG_INFO(LOG_APP, "Wirte Ipv4 packet. %{public}s", info.c_str());
                write(tun_fd, frameData, frameSize);

            }
            
        } catch (const std::exception& e) {
             OH_LOG_ERROR(LOG_APP, "Error writing data to vpn socket: %{public}s ", e.what());
        }
    }
    else if (etherType == IPV6_PACKET) {
        OH_LOG_INFO(LOG_APP, "Got IPv6 packet. Length: %{public}d Bytes", frameSize);
        try {
            std::string sourceIP = utils::getSourceIP(utils::voidPtrToVector(frameData, frameSize));
            if (!sourceIP.empty()) {
                if (isIPv6Multicast(sourceIP)) {
                    auto result = node->MulticastSubscribe(networkId, multicastAddressToMAC(sourceIP), 0);
                    if (result != ZT_RESULT_OK) {
                         OH_LOG_ERROR(LOG_APP, "Error when calling multicastSubscribe: %{public}d", static_cast<int>(result));
                    }
                } else {
                    ndpTable->setAddress(sourceIP, srcMac);
                }
            }
             write(tun_fd, frameData, frameSize);
        } catch (const std::exception& e) {
           OH_LOG_ERROR(LOG_APP, "Error writing data to vpn socket: %{public}s ", e.what());
        }
    } else {
            OH_LOG_ERROR(LOG_APP, "Unknown Packet Type Received:  ");
        //std::cerr << TUN_TAP_ADAPTER_TAG << " Unknown Packet Type Received: 0x" << std::hex << (frameData[12] << 8 | frameData[13]) << std::endl;
    }
   
}

void TunTapAdapter::handleIPv4Packet(std::vector<uint8_t> packetData) {
    std::string destIP = utils::getDestinationIP(packetData);
    std::string sourceIP = utils::getSourceIP(packetData);
      OH_LOG_ERROR(LOG_APP, "handleIPv4Packet %{public}s  %{public}s", destIP.c_str(), sourceIP.c_str());

    ZT_VirtualNetworkConfig* virtualNetworkConfig = service->getVirtualNetworkConfig(networkId);
    if (virtualNetworkConfig == nullptr) {
        OH_LOG_ERROR(LOG_APP, "has no network config yet");
        return;
    } else if (destIP.empty()) {
        OH_LOG_ERROR(LOG_APP, "destAddress is null ");
        return;
    } else if (sourceIP.empty()) {
        OH_LOG_ERROR(LOG_APP, "sourceAddress is null ");
        return;
    }
    bool isMulticast  = false;
    if (isIPv4Multicast(destIP)) {
        int result = node->MulticastSubscribe(networkId, multicastAddressToMAC(destIP), 0);
        if (result != 0) {
            OH_LOG_ERROR(LOG_APP, "Error when calling multicastSubscribe");
        }
        isMulticast = true;
    } else {
        isMulticast = false;
    }
    Route* route = routeForDestination(destIP);
    std::string gateway = route ? route->Address : "";
    
    std::string localV4Address;
    int cidr = 0;
    for (int i = 0; i < virtualNetworkConfig->assignedAddressCount; ++i){
        struct sockaddr_storage address = virtualNetworkConfig->assignedAddresses[i];
        if (address.ss_family == AF_INET){
            localV4Address = utils::getIPString(address);
            cidr = utils::getPort(address);
            break;
        }
    }
    std::string destRoute = utils::addressToRouteNo0Route(destIP, cidr);
    std::string sourceRoute = utils::addressToRouteNo0Route(sourceIP, cidr);
    if (!gateway.empty() && destRoute != sourceRoute) {
        destIP = gateway;
    }
    if (localV4Address.empty()) {
        OH_LOG_ERROR(LOG_APP, "Couldn't determine local address");
        return;
    }
    int64_t destMac = 0;
    int64_t localMac = virtualNetworkConfig->mac;
    std::vector<int64_t> nextDeadline(1);
    if(sourceIP.starts_with("10.244") && destIP.starts_with("10.244")){
        int i = 1;
    }
    if (isMulticast || arpTable->HasMacForAddress(destIP)) {
        destMac = (isMulticast ? multicastAddressToMAC(destIP) : arpTable->getMacForAddress(destIP));
        int result = node->ProcessVirtualNetworkFrame(0, networkId, localMac, destMac, IPV4_PACKET, 0, packetData, nextDeadline.data());
        if (result != 0) {
            OH_LOG_ERROR(LOG_APP, "Error calling processVirtualNetworkFrame");
        } else {
            OH_LOG_INFO(LOG_APP, "Packet sent to ZT");
        }
        service->setNextBackgroundTaskDeadline(nextDeadline[0]);
    } else {
        destMac = utils::BROADCAST_MAC_ADDRESS;
        packetData = arpTable->GetRequestPacket(localMac, localV4Address, destIP);
        int result = node->ProcessVirtualNetworkFrame(0, networkId, localMac, destMac, ARP_PACKET, 0, packetData, nextDeadline.data());
        if (result != 0) {
          OH_LOG_ERROR(LOG_APP, "Error sending ARP packet");
        }
        service->setNextBackgroundTaskDeadline(nextDeadline[0]);
    }
}

void TunTapAdapter::handleIPv6Packet(std::vector<uint8_t> packetData) {
    std::string destIP = utils::getDestinationIP(packetData);
    std::string sourceIP = utils::getSourceIP(packetData);
//        ZT_VirtualNetworkConfig * virtualNetworkConfig = service->GetVirtualNetworkConfig(networkId);
//    
//        if (!virtualNetworkConfig) {
//            std::cout << "No network config yet\n";
//            return;
//        }
//    
//        if (destIP.empty()) {
//            std::cout << "Destination address is null\n";
//            return;
//        } else if (sourceIP.empty()) {
//            std::cout << "Source address is null\n";
//            return;
//        }
//    
//        if (utils::ipv6ToMulticastAddress(destIP)) {
//            int result = node->MulticastSubscribe(networkId, multicastAddressToMAC(destIP), 0);
//            if (result != 0) {
//                std::cout << "Error when calling multicastSubscribe\n";
//            }
//        }
//    
//        Route* route = routeForDestination(destIP);
//        std::string gateway = route ? route->Address : "";
//    
//        std::string localV4Address;
//        int cidr = 0;
//        for (const auto& address : virtualNetworkConfig->assignedAddresses) {
//            if (address.Address.size() == 16) {
//                localV4Address = address.Address;
//                cidr = address.Port;
//                break;
//            }
//        }
//    
//        Route* destRoute = utils::addressToRouteNo0Route(destIP, cidr);
//        Route* sourceRoute = utils::addressToRouteNo0Route(sourceIP, cidr);
//        if (!gateway.empty() && destRoute != sourceRoute) {
//            destIP = gateway;
//        }
//    
//        if (localV4Address.empty()) {
//            std::cout << "Couldn't determine local address\n";
//            return;
//        }
//    
//        int64_t destMac = 0;
//        int64_t localMac = virtualNetworkConfig->mac;
//        std::vector<int64_t> nextDeadline(1);
//        bool sendNSPacket = false;
//    
//        // Determine the destination MAC address
//        if (utils::isNeighborSolicitation(packetData)) {
//            destMac = ndpTable.asMacForAddress(destIP) ? ndpTable->GetMacForAddress(destIP) : utils::Ipv6ToMulticastAddress(destIP);
//        } else if (utils::isIPv6Multicast(destIP)) {
//            destMac = utils::multicastAddressToMAC(destIP);
//        } else if (utils::isNeighborAdvertisement(packetData)) {
//            destMac = ndpTable.HasMacForAddress(destIP) ? ndpTable->GetMacForAddress(destIP) : 0;
//            sendNSPacket = true;
//        } else {
//            destMac = ndpTable.HasMacForAddress(destIP) ? ndpTable-> GetMacForAddress(destIP) : 0;
//            sendNSPacket = destMac == 0;
//        }
//    
//        if (destMac != 0) {
//            int result = node->ProcessVirtualNetworkFrame(std::time(nullptr), networkId, localMac, destMac, 1, packetData, nextDeadline);
//            if (result != 0) {
//                std::cout << "Error calling processVirtualNetworkFrame\n";
//            } else {
//                std::cout << "Packet sent to ZT\n";
//            }
//        }
//    
//        if (sendNSPacket) {
//            destMac = destMac == 0 ? utils::Ipv6ToMulticastAddress(destIP) : destMac;
//            std::cout << "Sending Neighbor Solicitation\n";
//            packetData = ndpTable->getNeighborSolicitationPacket(sourceIP, destIP, localMac);
//            int result = node->ProcessVirtualNetworkFrame(std::time(nullptr), networkId, localMac, destMac, 1, packetData, nextDeadline);
//            if (result != 0) {
//                std::cout << "Error calling processVirtualNetworkFrame\n";
//            } else {
//                std::cout << "Neighbor Solicitation sent to ZT\n";
//            }
//        }
}
Route* TunTapAdapter::routeForDestination(const std::string& destAddress) {
   
    for (auto& routeEntry : routeMap) {
        if (routeEntry.first->belongsToRoute(destAddress)) {
            return routeEntry.first;
        }
    }
    return nullptr;
}
void TunTapAdapter::addRouteAndNetwork(Route* route, uint64_t netid) {
        //std::lock_guard<std::mutex> lock(routeMutex);  // Ensure thread safety
      routeMap[route] = netid;
}

