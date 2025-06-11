//
// Created on 2025/6/6.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".
#include "ztService.h"
#include "TunTapAdapter.h"
#include "Route.h"
#include <cstdint>
#undef LOG_TAG
#define LOG_TAG  "ZTSevices"

void ZeroTierOneService::start(int64_t networkId, NetworkChanged nc) {
    _networkChanged = nc;
  
    // Initialize UDP communication
    if (!udpCom) {
        udpCom = std::make_shared<UdpConn>(this);
    }
    // Initialize Node
    if (!node) {
        node = std::make_shared<Node>(GetCurrentTimeMillis());
        udpCom->node = node.get();
        tunTapAdapter = std::make_shared<TunTapAdapter>(this, networkId, node.get());
        node->Init(this->dataStore.get(), this->dataStore.get(), this->udpCom.get(),this, this->tunTapAdapter.get(), this, nullptr);
  
        std::thread(&UdpConn::start, udpCom).detach();
    }

    // Start background task thread
    std::thread([this]() {
        while (!interrupted) {
            std::vector<long> newDeadline = {0}; 
            int64_t taskDeadline = nextBackgroundTaskDeadline;
            int64_t currentTime = GetCurrentTimeMillis();
            int64_t cmp = taskDeadline - currentTime;
            if (cmp <= 0) {
                ZT_ResultCode taskResult = node->ProcessBackgroundTasks(currentTime, newDeadline);
                std::lock_guard<std::mutex> lock(mutex); 
                nextBackgroundTaskDeadline = newDeadline[0];
                if(taskResult != ZT_RESULT_OK){
                    OH_LOG_ERROR(LOG_APP, "Error on processBackgroundTasks: %{public}d", taskResult);
                    shutdown();
                }
            }
            int time = cmp > 0 ? taskDeadline - currentTime : 100;
            std::this_thread::sleep_for(std::chrono::milliseconds(time));
        }
    }).detach();

    joinNetwork(networkId);
}

void ZeroTierOneService::joinNetwork(int64_t networkId) {
    if (!node) {
        OH_LOG_ERROR(LOG_APP, "Can't join network if ZeroTier isn't running\n");
        return;
    }
    OH_LOG_INFO(LOG_APP,  "Joining network with ID: %{public}d", networkId);
    node->Join(networkId);
}

void ZeroTierOneService::leaveNetwork(int64_t networkId) {
    if (!node) {
        OH_LOG_ERROR(LOG_APP, "Can't Leaving network if ZeroTier isn't running\n");
    }
    node->Leave(networkId);
}

void ZeroTierOneService::shutdown() {
    interrupted = true;
    if (udpCom) {
        udpCom->close();
    }
    if (node) {
        node->Close();
    }
    if (tunTapAdapter) {
        tunTapAdapter->close();
    }
}
void ZeroTierOneService::setNextBackgroundTaskDeadline(int64_t j){
    this->nextBackgroundTaskDeadline = j;
}
ZT_VirtualNetworkConfig* ZeroTierOneService::getVirtualNetworkConfig(int64_t netId){
    if (node == nullptr)
        return nullptr;
   return node->networkConfig(netId);
}
void ZeroTierOneService::OnEvent(const ZT_Event& event) {
    OH_LOG_INFO(LOG_APP,  "Event: %{public}d", event);
}
int ZeroTierOneService::OnNetworkConfigurationUpdated(int64_t nwid, enum ZT_VirtualNetworkConfigOperation op, const ZT_VirtualNetworkConfig *config){
    OH_LOG_INFO(LOG_APP,  "OnNetworkConfigurationUpdated: %{public}d", op);
    _networkChanged(op, this->udpCom->fd);
    return 0;
}
void ZeroTierOneService::updateTunnelConfig(int64_t netid, int tunFd){
    ZT_VirtualNetworkConfig* virtualNetworkConfig = getVirtualNetworkConfig(netid);
	if (virtualNetworkConfig == nullptr) {
		return;
	}
    tunTapAdapter->clearRouteMap();
    
    for (int i = 0; i < virtualNetworkConfig->assignedAddressCount; ++i){
        struct sockaddr_storage address = virtualNetworkConfig->assignedAddresses[i];
        if (address.ss_family == AF_INET){
            std::string localV4Address = utils::getIPString(address);
            int cidr = utils::getPort(address);
            std::string r = utils::addressToRoute(localV4Address, cidr);
            Route* route = new Route(r, cidr);
            tunTapAdapter->addRouteAndNetwork(route, netid);
        }
    }
    for (int i = 0; i < virtualNetworkConfig->routeCount; ++i){
        struct sockaddr_storage address = virtualNetworkConfig->routes[i].target;
        if (address.ss_family == AF_INET){
            std::string localV4Address = utils::getIPString(address);
            int cidr = utils::getPort(address);
            std::string r = utils::addressToRoute(localV4Address, cidr);
            Route* route = new Route(r, cidr);
            tunTapAdapter->addRouteAndNetwork(route, netid);
        }
    }

    
    tunTapAdapter->start(tunFd);
}
