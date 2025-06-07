//
// Created on 2025/6/6.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".
#include "ztService.h"
#include "TunTapAdapter.h"
#include <cstdint>

void ZeroTierOneService::start(int64_t networkId) {
    // Initialize UDP communication
    if (!udpCom) {
        udpCom = std::make_shared<UdpConn>(node.get());
        std::thread(&UdpConn::Start, udpCom).detach();
    }

    // Initialize Node
    if (!node) {
        node = std::make_shared<Node>(GetCurrentTimeMillis());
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
                std::vector<long> newDeadline = {0}; 
                ZT_ResultCode taskResult = node->ProcessBackgroundTasks(currentTime,newDeadline);
                std::lock_guard<std::mutex> lock(mutex); 
                nextBackgroundTaskDeadline = newDeadline[0];
                if(taskResult != ZT_RESULT_OK){
                      //Log.e(TAG, "Error on processBackgroundTasks: " + taskResult.toString());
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
        std::cerr << "Can't join network if ZeroTier isn't running\n";
        return;
    }
    // Logic to join the network
    std::cout << "Joining network with ID: " << networkId << std::endl;
    node->Join(networkId);
}

void ZeroTierOneService::leaveNetwork(int64_t networkId) {
    if (node) {
        std::cout << "Leaving network with ID: " << networkId << std::endl;
        // Logic to leave the network 
    }
    node->Leave(networkId);
}

void ZeroTierOneService::shutdown() {
    interrupted = true;
    if (udpCom) {
        udpCom->Close();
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
void ZeroTierOneService::OnEvent(const std::string& event) {
    std::cout << "Event: " << event << std::endl;
}
