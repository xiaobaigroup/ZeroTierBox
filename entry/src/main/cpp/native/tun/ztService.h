//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_ZTSERVICE_H
#define ZEROTIERBOX_ZTSERVICE_H
#include <map>
#include <memory>
#include "DataStore.h"
#include "UdpConn.h"
#include "Node.h"
#include "TunTapAdapter.h"
#include "hilog/log.h"

typedef void (*NetworkChanged)(std::string);

class ZeroTierOneService: EventListener, VirtualNetworkConfigListener {
public:
    std::map<int64_t, std::shared_ptr<UdpConn>> virtualNetworkConfigMap;
    int64_t nextBackgroundTaskDeadline;
    bool interrupted;
    bool disableIPv6;
    bool isRouteViaZeroTier;
    bool custom;
    std::string filePath;
    std::shared_ptr<UdpConn> udpCom;
    std::shared_ptr<Node> node;
    std::shared_ptr<DataStore> dataStore;
    std::shared_ptr<TunTapAdapter> tunTapAdapter;
    std::mutex mutex;
    NetworkChanged _networkChanged;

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

    void start(int64_t networkId, NetworkChanged nc);
    void joinNetwork(int64_t networkId);
    void leaveNetwork(int64_t networkId);
    void shutdown();
    int OnNetworkConfigurationUpdated(
        int64_t nwid, 
        enum ZT_VirtualNetworkConfigOperation op,
        const ZT_VirtualNetworkConfig *config) override;
    void OnEvent(const ZT_Event &event) override ;
    
    void setNextBackgroundTaskDeadline(int64_t j);
    ZT_VirtualNetworkConfig* getVirtualNetworkConfig(int64_t networkId);
    void updateTunnelConfig(int64_t netid, int tunFd);
};


#endif //ZEROTIERBOX_ZTSERVICE_H
