//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_VIRTUALNETWORKCONFIG_H
#define ZEROTIERBOX_VIRTUALNETWORKCONFIG_H
#include <iostream>
#include <vector>
#include <string>
#include <sstream>
#include <memory>

class AssignedAddress {
public:
    std::string address;
    int port;

    AssignedAddress(const std::string &addr, int p) : address(addr), port(p) {}

    std::string toString() const {
        return address + ":" + std::to_string(port);
    }
};

class VirtualNetworkRoute {
public:
    std::shared_ptr<AssignedAddress> target;
    std::shared_ptr<AssignedAddress> via;
    int flags;
    int metric;

    std::string toString() const {
        return "VirtualNetworkRoute( " + (target ? target->toString() : "NULL") + ", " +
               (via ? via->toString() : "NULL") + ", " + std::to_string(flags) + ", " +
               std::to_string(metric) + " )";
    }
};

class VirtualNetworkDNS {
public:
    std::string domain;
    std::vector<std::shared_ptr<AssignedAddress>> serverAddr;
};

class VirtualNetworkConfig {
public:
    int64_t nwid;
    int64_t mac;
    std::string name;
    std::string status;
    std::string type;
    int mtu;
    bool dhcp;
    bool bridge;
    bool broadcastEnabled;
    int portError;
    int64_t netconfRevision;
    std::vector<std::shared_ptr<AssignedAddress>> assignedAddresses;
    std::vector<std::shared_ptr<VirtualNetworkRoute>> routes;
    std::shared_ptr<VirtualNetworkDNS> dns;

    VirtualNetworkConfig(int64_t n, int64_t m, const std::string &nme, const std::string &st, const std::string &tp, int mt, bool dh, bool br, bool bE, int pE, int64_t nR)
        : nwid(n), mac(m), name(nme), status(st), type(tp), mtu(mt), dhcp(dh), bridge(br), broadcastEnabled(bE), portError(pE), netconfRevision(nR) {}

    std::string toString() const {
        std::stringstream ss;
        std::string addresses = "";
        for (const auto &addr : assignedAddresses) {
            if (!addresses.empty()) addresses += ", ";
            addresses += addr->toString();
        }

        std::string routesStr = "";
        for (const auto &route : routes) {
            if (!routesStr.empty()) routesStr += ", ";
            routesStr += route->toString();
        }

        ss << "VirtualNetworkConfig(" << nwid << ", " << mac << ", " << name << ", " << status << ", " << type
           << ", " << mtu << ", " << (dhcp ? "true" : "false") << ", " << (bridge ? "true" : "false") << ", "
           << (broadcastEnabled ? "true" : "false") << ", " << portError << ", " << netconfRevision
           << ", [" << addresses << "], [" << routesStr << "], " << (dns ? "DNS present" : "No DNS") << ")";
        return ss.str();
    }

    bool equals(const VirtualNetworkConfig &other) const {
        if (nwid != other.nwid || mac != other.mac || name != other.name || status != other.status ||
            type != other.type || mtu != other.mtu || dhcp != other.dhcp || bridge != other.bridge ||
            broadcastEnabled != other.broadcastEnabled || portError != other.portError ||
            netconfRevision != other.netconfRevision) {
            return false;
        }

        // 比较 DNS
        if (dns == nullptr && other.dns != nullptr || dns != nullptr && other.dns == nullptr) {
            return false;
        }

        return true;
    }
};

#endif //ZEROTIERBOX_VIRTUALNETWORKCONFIG_H
