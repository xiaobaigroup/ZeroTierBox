//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,

#include "TunTapAdapter.h"


TunTapAdapter::TunTapAdapter(ZeroTierOneService* service, int64_t networkId):service(service),
    networkId(networkId), 
    node(nullptr), 
    routeMap(), 
    arpTable(nullptr),
    ndpTable(nullptr), 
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

void TunTapAdapter::start(int fd) {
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
                handleIPv4Packet(utils::voidPtrToVector(readData, ret));
            } else if (ipVersion == 6) {
                handleIPv6Packet(utils::voidPtrToVector(readData, ret));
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
void TunTapAdapter::onVirtualNetworkFrame(int64_t networkId, int64_t srcMac, int64_t destMac, int etherType, int vlanId, const void* frameData, unsigned int frameSize)
{
    std::vector<uint8_t> package = utils::voidPtrToVector(frameData, frameSize);
//        std::cout << TUN_TAP_ADAPTER_TAG << " Got Virtual Network Frame. "
//                  << " Network ID: " << utils::networkIdToString(networkId)
//                  << " Source MAC: " << utils::macAddressToString(srcMac)
//                  << " Dest MAC: " << utils::macAddressToString(destMac)
//                  << " Ether type: " << utils::etherTypeToString(etherType)
//                  << " VLAN ID: " << vlanId << " Frame Length: " << frameData.size() << std::endl;

    if (etherType == ARP_PACKET) {
        std::cout << TUN_TAP_ADAPTER_TAG << " Got ARP Packet" << std::endl;
        
        ARPReplyData* arpReply = arpTable->processARPPacket(utils::voidPtrToVector(frameData, frameSize));
        if (arpReply->DestMac != 0 && !arpReply->DestAddress.empty()) {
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
                    std::cerr << TUN_TAP_ADAPTER_TAG << " Error sending ARP packet: " << result << std::endl;
                    return;
                }
                std::cout << TUN_TAP_ADAPTER_TAG << " ARP Reply Sent!" << std::endl;
            }
        }
    }
    else if (etherType == IPV4_PACKET) {
        std::cout << TUN_TAP_ADAPTER_TAG << " Got IPv4 packet. Length: " << frameSize << " Bytes" << std::endl;
        try {
            std::string sourceIP = utils::getSourceIP(utils::voidPtrToVector(frameData, frameSize));
            if (!sourceIP.empty()) {
                if (isIPv4Multicast(sourceIP)) {
                    auto result = node->MulticastSubscribe(networkId, multicastAddressToMAC(sourceIP), 0);
                    if (result != ZT_RESULT_OK) {
                        std::cerr << "Error when calling multicastSubscribe: " << static_cast<int>(result) << std::endl;
                    }
                } else {
                    arpTable->setAddress(sourceIP, srcMac);
                }
            }
            write(tun_fd, frameData, frameSize);
            // this.out.write(frameData); // 需要实现数据写入 VPN Socket
        } catch (const std::exception& e) {
            std::cerr << "Error writing data to vpn socket: " << e.what() << std::endl;
        }
    }
    else if (etherType == IPV6_PACKET) {
        std::cout << TUN_TAP_ADAPTER_TAG << " Got IPv6 packet. Length: " << frameSize << " Bytes" << std::endl;
        try {
            std::string sourceIP = utils::getSourceIP(utils::voidPtrToVector(frameData, frameSize));
            if (!sourceIP.empty()) {
                if (isIPv6Multicast(sourceIP)) {
                    auto result = node->MulticastSubscribe(networkId, multicastAddressToMAC(sourceIP), 0);
                    if (result != ZT_RESULT_OK) {
                        std::cerr << "Error when calling multicastSubscribe: " << static_cast<int>(result) << std::endl;
                    }
                } else {
                    ndpTable->setAddress(sourceIP, srcMac);
                }
            }
             write(tun_fd, frameData, frameSize);
        } catch (const std::exception& e) {
            std::cerr << "Error writing data to vpn socket: " << e.what() << std::endl;
        }
    } else {
        //std::cerr << TUN_TAP_ADAPTER_TAG << " Unknown Packet Type Received: 0x" << std::hex << (frameData[12] << 8 | frameData[13]) << std::endl;
    }
   
}

void TunTapAdapter::handleIPv4Packet(std::vector<uint8_t> packetData) {
    std::string destIP = utils::getDestinationIP(packetData);
    std::string sourceIP = utils::getSourceIP(packetData);
    
    ZT_VirtualNetworkConfig* virtualNetworkConfig = service->getVirtualNetworkConfig(networkId);
    if (virtualNetworkConfig == nullptr) {
        //log.Println(TunTapAdapterTag, "has no network config yet")
        return;
    } else if (destIP.empty()) {
        //log.Println(TunTapAdapterTag, "destAddress is null")
        return;
    } else if (sourceIP.empty()) {
        //log.Println(TunTapAdapterTag, "sourceAddress is null")
        return;
    }
    bool isMulticast  = false;
    if (isIPv4Multicast(destIP)) {
        int result = node->MulticastSubscribe(networkId, multicastAddressToMAC(destIP), 0);
        if (result != 0) {
            std::cout << "Error when calling multicastSubscribe\n";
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
        std::cout << "Couldn't determine local address\n";
        return;
    }
    int64_t destMac = 0;
    int64_t localMac = virtualNetworkConfig->mac;
    std::vector<int64_t> nextDeadline(1);
    if (isMulticast || arpTable->HasMacForAddress(destIP)) {
        destMac = (isMulticast ? multicastAddressToMAC(destIP) : arpTable->getMacForAddress(destIP));
        int result = node->ProcessVirtualNetworkFrame(0, networkId, localMac, destMac, IPV4_PACKET, 0, packetData, nextDeadline.data());
        if (result != 0) {
            std::cout << "Error calling processVirtualNetworkFrame\n";
        } else {
            std::cout << "Packet sent to ZT\n";
        }
        service->setNextBackgroundTaskDeadline(nextDeadline[0]);
    } else {
        destMac = utils::BROADCAST_MAC_ADDRESS;
        packetData = arpTable->GetRequestPacket(localMac, localV4Address, destIP);
        int result = node->ProcessVirtualNetworkFrame(0, networkId, localMac, destMac,ARP_PACKET, 0, packetData, nextDeadline.data());
        if (result != 0) {
            std::cout << "Error sending ARP packet\n";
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
    //std::lock_guard<std::mutex> lock(routeMutex);  // Ensure thread safety
    for (auto& routeEntry : routeMap) {
        if (routeEntry.first->belongsToRoute(destAddress)) {
            return routeEntry.first;
        }
    }
    return nullptr;
}

