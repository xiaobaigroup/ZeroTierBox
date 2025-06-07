//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_ZTSERVICE_H
#define ZEROTIERBOX_ZTSERVICE_H
#include <string>
#include <map>
#include <memory>
#include "DataStore.h"
#include "UdpConn.h"
#include "Node.h"
#include "TunTapAdapter.h"
class  Node;
class  TunTapAdapter;

class ZeroTierOneService: EventListener, VirtualNetworkConfigListener {
public:
    std::map<int64_t, std::shared_ptr<UdpConn>> virtualNetworkConfigMap;
    int64_t nextBackgroundTaskDeadline;
    bool interrupted;
    bool disableIPv6;
    bool isRouteViaZeroTier;
    std::shared_ptr<UdpConn> udpCom;
    std::shared_ptr<Node> node;
    std::shared_ptr<DataStore> dataStore;
    std::shared_ptr<TunTapAdapter> tunTapAdapter;
    std::mutex mutex;

    ZeroTierOneService()
        : nextBackgroundTaskDeadline(0),
          interrupted(false),
          disableIPv6(false),
          isRouteViaZeroTier(false),
          udpCom(nullptr),
          node(nullptr)
            
    {
        this->dataStore = std::make_shared<DataStore>("", false);
    }

    void start(int64_t networkId);
    void joinNetwork(int64_t networkId);
    void leaveNetwork(int64_t networkId);
    void shutdown();
    void OnEvent(const std::string& event);
    
    void setNextBackgroundTaskDeadline(int64_t j);
    ZT_VirtualNetworkConfig* getVirtualNetworkConfig(int64_t networkId);
};


#endif //ZEROTIERBOX_ZTSERVICE_H
