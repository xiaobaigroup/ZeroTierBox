//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_NDPTABLE_H
#define ZEROTIERBOX_NDPTABLE_H
#include <iostream>
#include <map>
#include <string>
#include <vector>
#include <mutex>
#include <thread>
#include <chrono>
#include <arpa/inet.h>
#include <netinet/in.h>
#include <cstring>
#include <iomanip>
#include <ARPEntry.h>
#define REQUEST 1
#define REPLY 2

class NDPTable {
private:
    std::map<int64_t, ARPEntry> entriesMap;
    std::map<std::string, int64_t> inetAddressToMacAddress;
    std::map<std::string, ARPEntry> ipEntriesMap;
    std::map<int64_t, std::string> macAddressToInetAddress;
    std::mutex mutex;
    bool running;
    std::thread timeoutThread;

public:
    NDPTable() : running(true) {
        timeoutThread = std::thread(&NDPTable::handleTimeouts, this);
    }

    ~NDPTable() {
        running = false;
        if (timeoutThread.joinable()) {
            timeoutThread.join();
        }
    }
    void Stop(){
        running = false;
    }

    void handleTimeouts() {
        while (running) {
            std::this_thread::sleep_for(std::chrono::seconds(1));
            // Handle timeouts here (e.g., clean up stale entries)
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

    void updateNDPEntryTime(int64_t mac) {
        std::lock_guard<std::mutex> lock(mutex);
        ARPEntry* arpEntry = &entriesMap[mac];
        if (arpEntry) {
            arpEntry->UpdateTime();
        }
    }

    void updateNDPEntryTimeByIp(const std::string& ip) {
        std::lock_guard<std::mutex> lock(mutex);
        ARPEntry* arpEntry = &ipEntriesMap[ip];
        if (arpEntry) {
            arpEntry->UpdateTime();
        }
    }

    int64_t GetMacForAddress(const std::string& ip) {
        std::lock_guard<std::mutex> lock(mutex);
        auto it = inetAddressToMacAddress.find(ip);
        if (it != inetAddressToMacAddress.end()) {
            updateNDPEntryTime(it->second);
            return it->second;
        }
        return 0;
    }

    std::vector<uint8_t> getARPPacket(int packetType, int64_t srcMac, int64_t dstMac, const std::string& srcIP, const std::string& dstIP) {
        std::vector<uint8_t> packet(28, 0);

        packet[0] = 0; packet[1] = 1;
        packet[2] = 8; packet[3] = 0;
        packet[4] = 6; packet[5] = 4;
        packet[6] = 0; packet[7] = static_cast<uint8_t>(packetType);

        std::vector<uint8_t> srcMacBytes = longToBytes(srcMac);
        std::copy(srcMacBytes.begin() + 2, srcMacBytes.end(), packet.begin() + 8);

        struct in_addr srcIpAddr;
        inet_pton(AF_INET, srcIP.c_str(), &srcIpAddr);
        std::memcpy(&packet[14], &srcIpAddr.s_addr, 4);

        std::vector<uint8_t> dstMacBytes = longToBytes(dstMac);
        std::copy(dstMacBytes.begin() + 2, dstMacBytes.end(), packet.begin() + 18);

        struct in_addr dstIpAddr;
        inet_pton(AF_INET, dstIP.c_str(), &dstIpAddr);
        std::memcpy(&packet[24], &dstIpAddr.s_addr, 4);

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

        struct in_addr srcIpAddr;
        inet_pton(AF_INET, std::string(rawSrcIP.begin(), rawSrcIP.end()).c_str(), &srcIpAddr);
        std::string srcIP(inet_ntoa(srcIpAddr));

        struct in_addr dstIpAddr;
        inet_pton(AF_INET, std::string(rawDstIP.begin(), rawDstIP.end()).c_str(), &dstIpAddr);
        std::string dstIP(inet_ntoa(dstIpAddr));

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

    std::vector<uint8_t> getNeighborSolicitationPacket(const std::string& inetAddress, const std::string& inetAddress2, int64_t j) {
        std::vector<uint8_t> bArr(72, 0);

        struct in_addr addr1, addr2;
        inet_pton(AF_INET, inetAddress.c_str(), &addr1);
        inet_pton(AF_INET, inetAddress2.c_str(), &addr2);

        std::memcpy(&bArr[0], &addr1.s_addr, 4);
        std::memcpy(&bArr[16], &addr2.s_addr, 4);

        uint32_t value = 32;
        std::memcpy(&bArr[32], &value, 4);

        bArr[39] = 58;
        bArr[40] = 255 - 121 + 1;

        std::memcpy(&bArr[48], &addr2.s_addr, 4);

        std::vector<uint8_t> longBytes = longToBytes(j);
        std::memcpy(&bArr[66], &longBytes[2], 6);

        uint16_t checksum = calculateChecksum(bArr);
        std::memcpy(&bArr[42], &checksum, 2);

        for (int i = 0; i < 40; i++) {
            bArr[i] = 0;
        }

        bArr[0] = 96;
        uint16_t len = 32;
        std::memcpy(&bArr[4], &len, 2);

        bArr[6] = 58;
        bArr[7] = 255 - 1 + 1;

        std::memcpy(&bArr[8], &addr1.s_addr, 4);
        std::memcpy(&bArr[24], &addr2.s_addr, 4);

        return bArr;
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

    static uint16_t calculateChecksum(const std::vector<uint8_t>& buffer) {
        uint32_t sum = 0;
        for (size_t i = 0; i < buffer.size(); i += 2) {
            uint16_t word = (buffer[i] << 8) | buffer[i + 1];
            sum += word;
            if (sum > 0xFFFF) {
                sum = (sum & 0xFFFF) + 1;
            }
        }
        return ~sum;
    }
};

//int main() {
//    NDPTable ndpTable;
//
//    std::string ip = "192.168.1.1";
//    int64_t mac = 0x112233445566;
//    ndpTable.setAddress(ip, mac);
//
//    std::cout << "MAC for IP " << ip << ": " << std::hex << ndpTable.GetMacForAddress(ip) << std::dec << std::endl;
//
//    return 0;
//}
#endif //ZEROTIERBOX_NDPTABLE_H
