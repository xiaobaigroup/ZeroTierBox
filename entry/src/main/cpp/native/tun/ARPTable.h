//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_ARPTABLE_H
#define ZEROTIERBOX_ARPTABLE_H
#include <iostream>
#include <map>
#include <string>
#include <ctime>
#include <mutex>
#include <thread>
#include <vector>
#include <arpa/inet.h>
#include <netinet/in.h>
#include <ARPEntry.h>

#define ENTRY_TIMEOUT 12000
#define REPLY 2
#define REQUEST 1


// ARP Table class
class ARPTable {
private:
    std::map<int64_t, ARPEntry> entriesMap;
    std::map<std::string, int64_t> inetAddressToMacAddress;
    std::map<std::string, ARPEntry> ipEntriesMap;
    std::map<int64_t, std::string> macAddressToInetAddress;
    std::mutex mutex;
    bool running;
    std::thread timeoutThread;

public:
    ARPTable() : running(true) {
        timeoutThread = std::thread(&ARPTable::handleTimeouts, this);
    }

    ~ARPTable() {
        running = false;
        if (timeoutThread.joinable()) {
            timeoutThread.join();
        }
    }

    void Stop() {
        running = false;
    }

    void handleTimeouts() {
        while (running) {
            std::this_thread::sleep_for(std::chrono::seconds(1));
            // Handle timeout logic
        }
    }

    void setAddress(const std::string& ip, int64_t mac) {
        std::lock_guard<std::mutex> lock(mutex);
        ARPEntry arpEntry = {
            .Mac = mac,
            .Address = ip
        };
        entriesMap[mac] = arpEntry;
        inetAddressToMacAddress[ip] = mac;
        macAddressToInetAddress[mac] = ip;
        ipEntriesMap[ip] = arpEntry;
    }

    void updateArpEntryTime(int64_t mac) {
        std::lock_guard<std::mutex> lock(mutex);
        ARPEntry* arpEntry = &entriesMap[mac];
        if (arpEntry != nullptr) {
            arpEntry->UpdateTime();
        }
    }

    void updateArpEntryTimeByIp(const std::string& ip) {
        std::lock_guard<std::mutex> lock(mutex);
        ARPEntry* arpEntry = &ipEntriesMap[ip];
        if (arpEntry) {
            arpEntry->UpdateTime();
        }
    }

    int64_t getMacForAddress(const std::string& ip) {
        std::lock_guard<std::mutex> lock(mutex);
        auto it = inetAddressToMacAddress.find(ip);
        if (it != inetAddressToMacAddress.end()) {
            updateArpEntryTime(it->second);
            return it->second;
        }
        return 0;
    }

    std::vector<uint8_t> GetRequestPacket(int64_t mac, const std::string& srcIP, const std::string& dstIP) {
        return getARPPacket(REQUEST, mac, 0, srcIP, dstIP);
    }

    std::vector<uint8_t> GetReplyPacket(int64_t mac1, int64_t mac2, const std::string& ip1, const std::string& ip2) {
        return getARPPacket(REPLY, mac1, mac2, ip1, ip2);
    }

    std::vector<uint8_t> getARPPacket(int packetType, int64_t srcMac, int64_t dstMac, const std::string& srcIP, const std::string& dstIP) {
        std::vector<uint8_t> packet(28, 0);

        packet[0] = 0; packet[1] = 1;
        packet[2] = 8; packet[3] = 0;
        packet[4] = 6; packet[5] = 4;
        packet[6] = 0; packet[7] = static_cast<uint8_t>(packetType);

        std::vector<uint8_t> srcMacBytes = longToBytes(srcMac);
        std::copy(srcMacBytes.begin() + 2, srcMacBytes.end(), packet.begin() + 8);

        inet_pton(AF_INET, srcIP.c_str(), &packet[14]);

        std::vector<uint8_t> dstMacBytes = longToBytes(dstMac);
        std::copy(dstMacBytes.begin() + 2, dstMacBytes.end(), packet.begin() + 18);

        inet_pton(AF_INET, dstIP.c_str(), &packet[24]);

        return packet;
    }

    ARPReplyData* processARPPacket(const std::vector<uint8_t>& packetData) {
        std::cout << "Processing ARP packet" << std::endl;

        std::vector<uint8_t> rawSrcMac(packetData.begin() + 8, packetData.begin() + 14);
        std::vector<uint8_t> rawSrcIP(packetData.begin() + 14, packetData.begin() + 18);
        std::vector<uint8_t> rawDstMac(packetData.begin() + 18, packetData.begin() + 24);
        std::vector<uint8_t> rawDstIP(packetData.begin() + 24, packetData.begin() + 28);

        int64_t srcMac = bytesToLong(rawSrcMac);
        int64_t dstMac = bytesToLong(rawDstMac);

        std::string srcIP(inet_ntoa(*reinterpret_cast<struct in_addr*>(rawSrcIP.data())));
        std::string dstIP(inet_ntoa(*reinterpret_cast<struct in_addr*>(rawDstIP.data())));

        if (srcMac != 0 && !srcIP.empty()) {
            setAddress(srcIP, srcMac);
        }
        if (dstMac != 0 && !dstIP.empty()) {
            setAddress(dstIP, dstMac);
        }

        int packetType = packetData[7];
        if (packetType == REQUEST) {
            std::cout << "Reply needed" << std::endl;
            return new ARPReplyData(srcMac, srcIP);
        }

        return nullptr;
    }

    static int64_t bytesToLong(const std::vector<uint8_t>& bytes) {
        int64_t result = 0;
        for (size_t i = 0; i < bytes.size(); ++i) {
            result = (result << 8) | bytes[i];
        }
        return result;
    }

    static std::vector<uint8_t> longToBytes(int64_t value) {
        std::vector<uint8_t> bytes(8);
        for (int i = 7; i >= 0; --i) {
            bytes[i] = static_cast<uint8_t>(value & 0xFF);
            value >>= 8;
        }
        return bytes;
    }

    bool HasMacForAddress(const std::string& ip) {
        std::lock_guard<std::mutex> lock(mutex);
        return inetAddressToMacAddress.find(ip) != inetAddressToMacAddress.end();
    }
};

// Example usage
//int main() {
//    ARPTable arpTable;
//
//    std::string ip = "192.168.1.1";
//    int64_t mac = 0x112233445566;
//    arpTable.setAddress(ip, mac);
//
//    std::string queryIP = "192.168.1.1";
//    int64_t macForIP = arpTable.getMacForAddress(queryIP);
//
//    std::cout << "MAC for IP " << queryIP << ": " << std::hex << macForIP << std::dec << std::endl;
//
//    return 0;
//}

#endif //ZEROTIERBOX_ARPTABLE_H
