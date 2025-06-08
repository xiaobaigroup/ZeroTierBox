//
// Created on 2025/6/6.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".
#include "ztService.h"
#include "TunTapAdapter.h"
#include <cstdint>
#undef LOG_TAG
#define LOG_TAG  "ZTSevices"

void ZeroTierOneService::start(int64_t networkId, NetworkChanged nc) {
    _networkChanged = nc;
  
    // Initialize UDP communication
    if (!udpCom) {
        udpCom = std::make_shared<UdpConn>(this);
        std::thread(&UdpConn::start, udpCom).detach();
    }
    // Initialize Node
    if (!node) {
        node = std::make_shared<Node>(GetCurrentTimeMillis());
        udpCom->node = node.get();
        node->Init(this->dataStore.get(), this->dataStore.get(), this->udpCom.get(),this, this->tunTapAdapter.get(), this, nullptr);
        tunTapAdapter = std::make_shared<TunTapAdapter>(this, networkId);
    }
  

    // Start background task thread
    std::thread([this]() {
        while (!interrupted) {
            int64_t taskDeadline = nextBackgroundTaskDeadline;
            int64_t currentTime = GetCurrentTimeMillis();
            int64_t cmp = taskDeadline - currentTime;
   
           
            if (cmp <= 0) {
                OH_LOG_INFO(LOG_APP, "processBackgroundTasks: %{public}d", cmp);
                std::vector<long> newDeadline = {0}; 
                ZT_ResultCode taskResult = node->ProcessBackgroundTasks(currentTime,newDeadline);
                std::lock_guard<std::mutex> lock(mutex); 
                nextBackgroundTaskDeadline = newDeadline[0];
                if(taskResult != ZT_RESULT_OK){
                    OH_LOG_ERROR(LOG_APP, "Error on processBackgroundTasks: ");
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
    std:std::stringstream stream;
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
    std::lock_guard<std::mutex> lock(mutex); 
    this->nextBackgroundTaskDeadline = j;
}
ZT_VirtualNetworkConfig* ZeroTierOneService::getVirtualNetworkConfig(int64_t netId){
   return node->networkConfig(netId);
}
void ZeroTierOneService::OnEvent(const ZT_Event& event) {
    OH_LOG_INFO(LOG_APP,  "Event: %{public}d", event);
}
int ZeroTierOneService::OnNetworkConfigurationUpdated(int64_t nwid, enum ZT_VirtualNetworkConfigOperation op, const ZT_VirtualNetworkConfig *config){
     OH_LOG_INFO(LOG_APP,  "OnNetworkConfigurationUpdated: %{public}d", op);
    if(op == ZT_VIRTUAL_NETWORK_CONFIG_OPERATION_CONFIG_UPDATE){
        _networkChanged("xxx");
    }
    return 0;
}
void ZeroTierOneService::updateTunnelConfig(int64_t netid, int tunFd){
     ZT_VirtualNetworkConfig* virtualNetworkConfig = getVirtualNetworkConfig(netid);
	if (virtualNetworkConfig == nullptr) {
		return;
	}
    tunTapAdapter->clearRouteMap();
    tunTapAdapter->start(tunFd);
}
