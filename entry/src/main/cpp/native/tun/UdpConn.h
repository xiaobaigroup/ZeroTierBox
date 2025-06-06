//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_UDPCONN_H
#define ZEROTIERBOX_UDPCONN_H
#include "ARPEntry.h"
#include <iostream>
#include <thread>
#include <chrono>
#include <cstring>
#include <arpa/inet.h>
#include <unistd.h>
#include <vector>
#include <atomic>
#include <netinet/in.h>
#include "Node.h"

// Simulating the ZeroTier SDK's AssignedAddress structure
struct AssignedAddress {
    std::string Address;
    int Port;
};

class UdpConn {
private:
    int fd;
    struct sockaddr_in serverAddr;
    Node* node;
    std::atomic<bool> interrupted;
    std::thread listenThread;

public:
    UdpConn(Node* node) : node(node), interrupted(false) {
        // Create a UDP socket
        fd = socket(AF_INET, SOCK_DGRAM, 0);
        if (fd < 0) {
            std::cerr << "Error creating socket!" << std::endl;
            exit(1);
        }

        // Set up the server address
        memset(&serverAddr, 0, sizeof(serverAddr));
        serverAddr.sin_family = AF_INET;
        serverAddr.sin_addr.s_addr = INADDR_ANY;
        serverAddr.sin_port = htons(0); // Choose a random port
    }

    int OnSendPacketRequested(long j, const AssignedAddress& inetSocketAddress, const std::vector<char>& bArr, int i) {
        if (fd < 0) {
            std::cerr << "Attempted to send packet on a null socket" << std::endl;
            return -1;
        }

        std::cout << "Sent " << bArr.size() << " bytes to " << inetSocketAddress.Address << ":" << inetSocketAddress.Port << std::endl;

        struct sockaddr_in destAddr;
        memset(&destAddr, 0, sizeof(destAddr));
        destAddr.sin_family = AF_INET;
        destAddr.sin_port = htons(inetSocketAddress.Port);
        inet_pton(AF_INET, inetSocketAddress.Address.c_str(), &destAddr.sin_addr);

        ssize_t sentBytes = sendto(fd, bArr.data(), bArr.size(), 0, (struct sockaddr*)&destAddr, sizeof(destAddr));
        if (sentBytes < 0) {
            std::cerr << "Error sending UDP packet!" << std::endl;
            return -1;
        }
        return 0;
    }

    void Start() {
        std::cout << "UDP Listen Started." << std::endl;

        // Bind socket
        if (bind(fd, (struct sockaddr*)&serverAddr, sizeof(serverAddr)) < 0) {
            std::cerr << "Bind failed!" << std::endl;
            return;
        }

        listenThread = std::thread([this]() {
            char buffer[16384];
            struct sockaddr_in remoteAddr;
            socklen_t addrLen = sizeof(remoteAddr);
            long jArr[1] = {0};

            while (!interrupted.load()) {
                ssize_t n = recvfrom(fd, buffer, sizeof(buffer), 0, (struct sockaddr*)&remoteAddr, &addrLen);
                if (n < 0) {
                    std::cerr << "Error receiving UDP packet!" << std::endl;
                    continue;
                }

                std::string remoteAddress = inet_ntoa(remoteAddr.sin_addr);
                int remotePort = ntohs(remoteAddr.sin_port);

                std::cout << "Got " << n << " Bytes From: " << remoteAddress << ":" << remotePort << std::endl;
                if (node != nullptr) {
                    sockaddr_storage addr_storage;
                    std::memset(&addr_storage, 0, sizeof(addr_storage));
                    std::memcpy(&addr_storage, &remoteAddr, sizeof(remoteAddr));
                    int processWirePacket = node->ProcessWirePacket(
                        GetCurrentTimeMillis(), -1, &addr_storage, buffer, n, jArr
                    );
                    if (processWirePacket != 0) {
                        std::cerr << "processWirePacket returned error code: " << processWirePacket << std::endl;
                        //node->Shutdown();
                        break;
                    }
                } else {
                    //node->Shutdown();
                    break;
                }

                std::cout << "setDealine: " << jArr[0] << std::endl;
                //node->SetNextBackgroundTaskDeadline(jArr[0]);
            }
            std::cout << "UDP Listen Thread Ended." << std::endl;
        });
    }

    void Close() {
        interrupted.store(true);
        if (listenThread.joinable()) {
            listenThread.join();
        }
        if (fd >= 0) {
            close(fd);
        }
    }
};

//int main() {
//    ZeroTierOneService service;
//    UdpConn udpConn(&service);
//
//    // Start listening for UDP packets
//    udpConn.Start();
//
//    // Simulate sending a packet
//    AssignedAddress address = {"127.0.0.1", 9999};
//    std::vector<char> data = {'H', 'e', 'l', 'l', 'o'};
//    udpConn.OnSendPacketRequested(0, address, data, 0);
//
//    // Simulate the process running for a while
//    std::this_thread::sleep_for(std::chrono::seconds(5));
//
//    // Close the connection
//    udpConn.Close();
//
//    return 0;
//}
#endif //ZEROTIERBOX_UDPCONN_H
