//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_NODE_H
#define ZEROTIERBOX_NODE_H
#include "Interface.h"
#include <iostream>
#include <string>
#include <mutex>
#undef LOG_TAG
#define LOG_TAG  "Node"

struct Version;

 class Node {
    static std::mutex nodeMapMutex;
    static std::unordered_map<int64_t, Node*> nodeMap; 
    static int ZT_StateGetFunction(
        ZT_Node *,                             /* Node */
        void * node,                                /* User ptr */
        void *,                                /* Thread ptr */
        enum ZT_StateObjectType type,               /* State object type */
        const uint64_t id[2],                    /* State object ID (if applicable) */
        void * buffer,                                /* Buffer to store state object data */
        unsigned int bufferLength){
            Node* n = (Node*)node;
            char p[4096] = {0};
            int res = 0;
            switch (type) {
                case ZT_STATE_OBJECT_IDENTITY_PUBLIC:
                    res = snprintf(p, sizeof(p), "identity.public");
                    break;
                case ZT_STATE_OBJECT_IDENTITY_SECRET:
                    res = snprintf(p, sizeof(p), "identity.secret");
                    break;
                case ZT_STATE_OBJECT_PLANET:
                    res = snprintf(p, sizeof(p), "planet");
                    break;
                case ZT_STATE_OBJECT_MOON:
                    res = snprintf(p, sizeof(p), "moons.d/%.16" PRIx64 ".moon", id[0]);
                    break;
                case ZT_STATE_OBJECT_NETWORK_CONFIG:
                    res = snprintf(p, sizeof(p), "networks.d/%.16" PRIx64 ".conf", id[0]);
                    break;
                case ZT_STATE_OBJECT_PEER:
                    res = snprintf(p, sizeof(p), "peers.d/%.10" PRIx64, id[0]);
                    break;
                case ZT_STATE_OBJECT_NULL:
                    return -100;
            }
    
            if (!(0 <= res && res < sizeof(p))) {
                //LOGE("snprintf error: %d", res);
                OH_LOG_INFO(LOG_APP, "OnDataStoreGet: ${public}s",res);
                return -101;
            }    
        return n->dataStoreGetListener->OnDataStoreGet(std::string(p), buffer, bufferLength);
    }
static void ZT_StatePutFunction(
	ZT_Node *,                             /* Node */
	void * node,                                /* User ptr */
	void *,                                /* Thread ptr */
	enum ZT_StateObjectType type,               /* State object type */
	const uint64_t id[2],                    /* State object ID (if applicable) */
	const void * buffer,                          /* State object data */
	int bufferLength){
    Node* n = (Node*)node;
    char p[4096] = {0};
    bool secure = false;
    int res = 0;
    switch (type) {
        case ZT_STATE_OBJECT_IDENTITY_PUBLIC:
            res = snprintf(p, sizeof(p), "identity.public");
            break;
        case ZT_STATE_OBJECT_IDENTITY_SECRET:
            res = snprintf(p, sizeof(p), "identity.secret");
            secure = true;
            break;
        case ZT_STATE_OBJECT_PLANET:
            res = snprintf(p, sizeof(p), "planet");
            break;
        case ZT_STATE_OBJECT_MOON:
            res = snprintf(p, sizeof(p), "moons.d/%.16" PRIx64 ".moon", id[0]);
            break;
        case ZT_STATE_OBJECT_NETWORK_CONFIG:
            res = snprintf(p, sizeof(p), "networks.d/%.16" PRIx64 ".conf", id[0]);
            break;
        case ZT_STATE_OBJECT_PEER:
            res = snprintf(p, sizeof(p), "peers.d/%.10" PRIx64, id[0]);
            break;
        case ZT_STATE_OBJECT_NULL:
            return;
    }
    if (!(0 <= res && res < sizeof(p))) {
         OH_LOG_INFO(LOG_APP, "OnDataStorePut: ${public}s",res);
        return;
    }
    if (bufferLength >= 0){
        n->dataStorePutListener->OnDataStorePut(std::string(p), buffer, bufferLength, secure);
    } else{
        n->dataStorePutListener->OnDelete(std::string(p));
    }
   
}
static int ZT_WirePacketSendFunction(
	ZT_Node *,                        /* Node */
	void * node,                           /* User ptr */
	void *,                           /* Thread ptr */
	int64_t localSocket,                          /* Local socket */
	const struct sockaddr_storage * remoteAddr,  /* Remote address */
	const void * packetData,                     /* Packet data */
	unsigned int packetLen,                     /* Packet length */
	unsigned int ttl){
    Node* n = (Node*)node;
    return  n->packetSender->OnSendPacketRequested(localSocket, remoteAddr,  packetData, packetLen, ttl);
}
static void ZT_VirtualNetworkFrameFunction(
	ZT_Node *,                             /* Node */
	void * node,                                /* User ptr */
	void *,                                /* Thread ptr */
	uint64_t networkId,                              /* Network ID */
	void **,                               /* Modifiable network user PTR */
	uint64_t srcMac,                              /* Source MAC */
	uint64_t destMac,                              /* Destination MAC */
	unsigned int etherType,                          /* Ethernet type */
	unsigned int vlanId,                          /* VLAN ID (0 for none) */
	const void * frameData,                          /* Frame data */
	unsigned int frameSize){
    Node* n = (Node*)node;
    n->virtualNetworkFrameListener->onVirtualNetworkFrame(networkId, srcMac, destMac, etherType, vlanId, frameData, frameSize);
}
static int ZT_VirtualNetworkConfigFunction(
	ZT_Node *,                             /* Node */
	void * node,                                /* User ptr */
	void *,                                /* Thread ptr */
	uint64_t nwid,                              /* Network ID */
	void **,                               /* Modifiable network user PTR */
	enum ZT_VirtualNetworkConfigOperation vco, /* Config operation */
	const ZT_VirtualNetworkConfig * vnc){
    Node* n = (Node*)node;
    return n->virtualNetworkConfigListener->OnNetworkConfigurationUpdated(nwid, vco, vnc);
}
static void ZT_EventCallback(
	ZT_Node *,                             /* Node */
	void * node,                                /* User ptr */
	void *,                                /* Thread ptr */
	enum ZT_Event event,                         /* Event type */
	const void *){
    Node* n = (Node*)node;
    n->eventListener->OnEvent(event);
}
static int ZT_PathCheckFunction(
	ZT_Node *,                        /* Node */
	void *,                           /* User ptr */
	void *,                           /* Thread ptr */
	uint64_t,                         /* ZeroTier address */
	int64_t,                          /* Local socket or -1 if unknown */
	const struct sockaddr_storage *){
    return 1;
}
static int ZT_PathLookupFunction(
	ZT_Node *,                        /* Node */
	void *,                           /* User ptr */
	void *,                           /* Thread ptr */
	uint64_t,                         /* ZeroTier address (40 bits) */
	int,                              /* Desired ss_family or -1 for any */
	struct sockaddr_storage *){
    return 1;
}
public:
    Node(long id): nodeId(id), inited(false){ }
    ZT_Node* ztRef;
    int64_t nodeId;
    bool inited;
    DataStoreGetListener* dataStoreGetListener;
    DataStorePutListener* dataStorePutListener;
    PacketSender* packetSender;
    EventListener* eventListener;
    VirtualNetworkFrameListener* virtualNetworkFrameListener;
    VirtualNetworkConfigListener* virtualNetworkConfigListener;
    PathChecker* pathChecker;
    
    ZT_ResultCode Init(DataStoreGetListener* dataStoreGetListener,
                        DataStorePutListener* dataStorePutListener,
                        PacketSender* packetSender,
                        EventListener* eventListener,
                        VirtualNetworkFrameListener* virtualNetworkFrameListener,
                        VirtualNetworkConfigListener* virtualNetworkConfigListener,
                        PathChecker* pathChecker) {
        this->dataStoreGetListener = dataStoreGetListener;
        this->dataStorePutListener = dataStorePutListener;
        this->packetSender = packetSender;
        this->eventListener = eventListener;
        this->virtualNetworkConfigListener = virtualNetworkConfigListener;
        this->virtualNetworkFrameListener = virtualNetworkFrameListener;
        this->pathChecker = pathChecker;
        
        ZT_Node_Callbacks callbacks{};
        callbacks.stateGetFunction = &ZT_StateGetFunction;
        callbacks.statePutFunction = &ZT_StatePutFunction;
        callbacks.wirePacketSendFunction = &ZT_WirePacketSendFunction;
        callbacks.virtualNetworkFrameFunction = &ZT_VirtualNetworkFrameFunction;
        callbacks.virtualNetworkConfigFunction = &ZT_VirtualNetworkConfigFunction;
        callbacks.eventCallback = &ZT_EventCallback;
        callbacks.pathCheckFunction = &ZT_PathCheckFunction;
        callbacks.pathLookupFunction = &ZT_PathLookupFunction;
        ZT_ResultCode rc = ZT_Node_new(
            &ztRef,
            this,
            NULL,
            &callbacks,
            nodeId);
        finishInitializing();
        return rc;
    }
    
    ZT_Node* findZTNode(int64_t nodeId) {
        std::lock_guard<std::mutex> lock(nodeMapMutex);
        if (nodeMap.find(nodeId) != nodeMap.end()) {
            return nodeMap[nodeId]->ztRef;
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
    
    bool finishInitializing(){
        std::lock_guard<std::mutex> lock(nodeMapMutex);
        if (nodeMap.find(nodeId) != nodeMap.end()) {
            //
            // already in map
            //
            //LOGE("Cannot finish initializing; node is already in map");
            return false;
        }
        nodeMap.insert(std::make_pair(nodeId, this));
        inited = true;
        return true;
    }
    
    int64_t Address();
    
    ZT_NodeStatus Status(){
        ZT_Node* node = findZTNode(this->nodeId);
        ZT_NodeStatus status;
        ZT_Node_status(node, &status);
        return status;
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
    ZT_ResultCode Orbit(int64_t moonWorldId, int64_t moonSeed){
        ZT_Node* node = findZTNode(this->nodeId);
        return  ZT_Node_orbit(node, nullptr, moonWorldId,moonSeed);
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
    ZT_VirtualNetworkConfig* networkConfig(long nwid) {
        ZT_Node* node = findZTNode(this->nodeId);
        return ZT_Node_networkConfig(node, nwid);
    }
    ZT_VirtualNetworkList* NetworkConfigs(){
        ZT_Node* node = findZTNode(this->nodeId);
        return ZT_Node_networks(node);
    }
    ZT_ResultCode ProcessVirtualNetworkFrame(int64_t now, int64_t nwid, int64_t sourceMac, int64_t destMac,
                                          int etherType, int vlanId, std::vector<uint8_t>& frameData,
                                          int64_t* out_nextBackgroundTaskDeadline){
        ZT_Node* node = findZTNode(this->nodeId);
      
        int nbtd_len = sizeof(out_nextBackgroundTaskDeadline) / sizeof(out_nextBackgroundTaskDeadline[0]);;
        if (nbtd_len < 1) {
		    // array for next background task length has 0 elements!
		    return ZT_RESULT_FATAL_ERROR_INTERNAL;
	    }
        long  nextBackgroundTaskDeadline = 0;
        ZT_ResultCode rc = ZT_Node_processVirtualNetworkFrame(node, nullptr, now, nwid, sourceMac, destMac, etherType, vlanId, frameData.data(), frameData.size(), &nextBackgroundTaskDeadline);
        out_nextBackgroundTaskDeadline[0] = nextBackgroundTaskDeadline;
        return rc;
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
    ZT_ResultCode ProcessBackgroundTasks(int64_t now, std::vector<int64_t>& out_nextBackgroundTaskDeadline){
         ZT_Node* node = findZTNode(this->nodeId);
        return ZT_Node_processBackgroundTasks(node, nullptr, now, out_nextBackgroundTaskDeadline.data());
    }

};

inline std::mutex Node::nodeMapMutex; 
inline std::unordered_map<int64_t, Node*> Node::nodeMap; 

#endif //ZEROTIERBOX_NODE_H
