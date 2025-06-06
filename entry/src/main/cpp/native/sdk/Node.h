//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_NODE_H
#define ZEROTIERBOX_NODE_H
#include "Interface.h"
#include "Peer.h"
#include "ResultCode.h"
#include <iostream>
#include <string>
#include <mutex>

struct Version{
    
};

// 模拟一些函数类型
//using DataStoreGetListener = void (*)();
//using DataStorePutListener = void (*)();
//using PacketSender = void (*)();
//using EventListener = void (*)();
//using VirtualNetworkFrameListener = void (*)();
//using VirtualNetworkConfigListener = void (*)();
//using PathChecker = void (*)();

class Node {
static std::mutex nodeMapMutex;
static std::unordered_map<int64_t, Node> nodeMap; 
   
public:
    Node(int networkId){
                
    }
    void* ztRef;
    int64_t nodeId;
    bool inited;
//    DataStoreGetListener dataStoreGetListener;
//    DataStorePutListener dataStorePutListener;
//    PacketSender packetSender;
//    EventListener eventListener;
//    VirtualNetworkFrameListener virtualNetworkFrameListener;
//    VirtualNetworkConfigListener virtualNetworkConfigListener;
//    PathChecker pathChecker;
//
//    Node(int64_t id) : nodeId(id), inited(false) {}
//    
//    ResultCode NodeInit(DataStoreGetListener dataStoreGetListener,
//                        DataStorePutListener dataStorePutListener,
//                        PacketSender packetSender,
//                        EventListener eventListener,
//                        VirtualNetworkFrameListener virtualNetworkFrameListener,
//                        VirtualNetworkConfigListener virtualNetworkConfigListener,
//                        PathChecker pathChecker) {
//        this->dataStoreGetListener = dataStoreGetListener;
//        this->dataStorePutListener = dataStorePutListener;
//        this->packetSender = packetSender;
//        this->eventListener = eventListener;
//        this->virtualNetworkConfigListener = virtualNetworkConfigListener;
//        this->virtualNetworkFrameListener = virtualNetworkFrameListener;
//        this->pathChecker = pathChecker;
//    }
    void* findZTNode(int64_t nodeId) {
          std::lock_guard<std::mutex> lock(nodeMapMutex);
        if (nodeMap.find(nodeId) != nodeMap.end()) {
            nodeMap[nodeId].ztRef;
        }
        return nullptr;
    }
    
    // 判断是否已初始化
    bool IsInited() {
        std::lock_guard<std::mutex> lock(nodeMapMutex);
        auto it = nodeMap.find(nodeId);
        if (it == nodeMap.end()) {
            return false;
        }
        return inited;
    }

    // 关闭节点
    void Close() {
        inited = false;
    }
    
    bool finishInitializing(void* nodeRef){
         std::lock_guard<std::mutex> lock(nodeMapMutex);
        this->ztRef = nodeRef;
        this->inited = true;
    }
    int64_t Address();
    ZT_NodeStatus Status();
    Version Version(){
        ZT_Node* node = findZTNode(this->nodeId);
        
    }
    ZT_PeerList* Peers(){
        ZT_Node* node = findZTNode(this->nodeId);
        return ZT_Node_peers(node);
    }
    ZT_ResultCode Join(int64_t nwid){
        ZT_Node* node = findZTNode(this->nodeId);
        ZT_ResultCode rc = ZT_Node_join(node, nwid, nullptr, nullptr);
        return rc;
    }
    ZT_ResultCode Leave(int64_t nwid) {
        ZT_Node* node = findZTNode(this->nodeId);
        return ZT_Node_leave(node, nwid, nullptr, nullptr);
    }
    ZT_ResultCode MulticastSubscribe(int64_t newid, int64_t multicastGroup, int64_t multicastAdi){
        ZT_Node* node = findZTNode(this->nodeId);
        return ZT_Node_multicastSubscribe(node, nullptr, newid, multicastGroup, multicastAdi);
    }
    ZT_ResultCode MulticastUnsubscribe(int64_t newid, int64_t multicastGroup, int64_t multicastAdi){
        ZT_Node* node = findZTNode(this->nodeId);
        return ZT_Node_multicastUnsubscribe(node, newid, multicastGroup, multicastAdi);
    }
    ZT_VirtualNetworkList* NetworkConfigs(){
        ZT_Node* node = findZTNode(this->nodeId);
        return ZT_Node_networks(node);
    }
    ZT_ResultCode ProcessVirtualNetworkFrame(int64_t now, int64_t nwid, int64_t sourceMac, int64_t destMac,
                                          int etherType, int vlanId, const std::vector<void*>& frameData,
                                          int64_t* out_nextBackgroundTaskDeadline){
        ZT_Node* node = findZTNode(this->nodeId);
//        int nbtd_len = out_nextBackgroundTaskDeadline;
//        if (nbtd_len < 1) {
//		    // array for next background task length has 0 elements!
//		    return ZT_RESULT_FATAL_ERROR_INTERNAL;
//	    }
        int nextBackgroundTaskDeadline = 0;
        //ZT_ResultCode rc = ZT_Node_processVirtualNetworkFrame(node, nullptr, now, nwid, sourceMac, destMac, etherType, vlanId, frameData[0], frameData.size())
        //out_nextBackgroundTaskDeadline[0] = inextBackgroundTaskDeadline
        return ZT_RESULT_OK;
   }
    ZT_ResultCode ProcessWirePacket(int64_t now, int64_t localSocket, const struct sockaddr_storage* in_remoteAddress,
                                  const void* packetData, unsigned long size, int64_t* out_nextBackgroundTaskDeadline){
        ZT_Node* node = findZTNode(this->nodeId);
        int nbtd_len = sizeof(out_nextBackgroundTaskDeadline) / sizeof(out_nextBackgroundTaskDeadline[0]); 
        if (nbtd_len < 1) {
            return ZT_RESULT_FATAL_ERROR_INTERNAL;
        }
        long dd = 0;
        ZT_ResultCode rc = ZT_Node_processWirePacket(node, nullptr, now, localSocket, in_remoteAddress, packetData, size, &dd);
        out_nextBackgroundTaskDeadline[0] = dd;
        return rc;
    }
    ResultCode ProcessBackgroundTasks(int64_t now, std::vector<int64_t>& out_nextBackgroundTaskDeadline){
         ZT_Node* node = findZTNode(this->nodeId);
    }

};



#endif //ZEROTIERBOX_NODE_H
