//
// Created on 2025/6/6.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".
#include "ztService.h"
#include "TunTapAdapter.h"

 void ZeroTierOneService::Start(int64_t networkId) {
        // Initialize UDP communication
        if (!udpCom) {
            udpCom = std::make_shared<UdpConn>(node.get());
            std::thread(&UdpConn::Start, udpCom).detach();
        }

        // Initialize Node
        if (!node) {
            node = std::make_shared<Node>(networkId);
            //node->NodeInit();
           //tunTapAdapter = std::make_shared<TunTapAdapter>(this, networkId, node.get());
        }

        // Start background task thread
        std::thread([this]() {
            while (!interrupted) {
                int64_t currentTime = GetCurrentTimeMillis();
                int64_t taskDeadline = nextBackgroundTaskDeadline - currentTime;
                if (taskDeadline <= 0) {
                    //node->ProcessBackgroundTasks(currentTime);
                    nextBackgroundTaskDeadline = currentTime + 1000; // Assume the next task is due in 1000ms
                }
                std::this_thread::sleep_for(std::chrono::milliseconds(100));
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
    }

    void ZeroTierOneService::LeaveNetwork(int64_t networkId) {
        if (node) {
            std::cout << "Leaving network with ID: " << networkId << std::endl;
            // Logic to leave the network
        }
    }

    void ZeroTierOneService::Shutdown() {
        interrupted = true;
        if (udpCom) {
            udpCom->Close();
        }
        if (node) {
            node->Close();
        }
//        if (tunTapAdapter) {
//           // tunTapAdapter->Close();
//        }
    }

    void ZeroTierOneService::OnEvent(const std::string& event) {
        std::cout << "Event: " << event << std::endl;
    }

int main() {
    // Example usage of ZeroTierOneService
    ZeroTierOneService ztService;
    int64_t networkId = 12345;
    ztService.Start(networkId);
    std::this_thread::sleep_for(std::chrono::seconds(5)); // Simulate service running
    ztService.Shutdown();
    return 0;
}