#include <stddef.h>
#include <stdbool.h>
#include <string.h>
#include <arpa/inet.h>
#include <netinet/in.h>
#include <hilog/log.h>
#include <sys/types.h>
#include <ZeroTierOne.h>
#include "zt_node.h"

int StateGetFunction(ZT_Node *node, void *userData, void *threadData, enum ZT_StateObjectType type,
                     const uint64_t id[2], void *buffer, unsigned int bufferLength) {
    return StateGetFunctionGo(node, userData, threadData, type, id[0], buffer, bufferLength);
}
void StatePutFunction(ZT_Node *node, void *userData, void *threadData, enum ZT_StateObjectType type,
                      const uint64_t id[2], const void *buffer, int bufferLength) {
    return StatePutFunctionGo(node, userData, threadData, type, id[0], (void *)buffer, bufferLength);
}
void EventCallback(ZT_Node *node, void *userData, void *threadData, enum ZT_Event event, const void *data) {
    // EventCallbackGo(node, userData, threadData, event, (void *)data);
}
int VirtualNetworkConfigFunctionCallback(ZT_Node *node, void *userData, void *threadData, uint64_t nwid, void **nuptr,
                                         enum ZT_VirtualNetworkConfigOperation operation,
                                         const ZT_VirtualNetworkConfig *config) {
    return VirtualNetworkConfigFunctionCallbackGo(node, userData, threadData, nwid, nuptr, operation,
                                                  (ZT_VirtualNetworkConfig *)config);
}
void VirtualNetworkFrameFunctionCallback(ZT_Node *node, void *userData, void *threadData, uint64_t nwid, void **nuptr,
                                         uint64_t sourceMac, uint64_t destMac, unsigned int etherType,
                                         unsigned int vlanid, const void *frameData, unsigned int frameLength) {
    return VirtualNetworkFrameFunctionCallbackGo(node, userData, threadData, nwid, nuptr, sourceMac, destMac, etherType,
                                                 vlanid, (void *)frameData, frameLength);
}
int WirePacketSendFunction(ZT_Node *node, void *userData, void *threadData, int64_t localSocket,
                           const struct sockaddr_storage *remoteAddress, const void *buffer, unsigned int bufferSize,
                           unsigned int ttl) {
    return WirePacketSendFunctionGo(node, userData, threadData, localSocket, (struct sockaddr_storage *)remoteAddress,
                                    (void *)buffer, bufferSize, ttl);
}
int PathCheckFunction(ZT_Node *node, void *userData, void *threadData, uint64_t address, int64_t localSocket,
                      const struct sockaddr_storage *remoteAddress) {
    return true;
}
int PathLookupFunction(ZT_Node *node, void *userData, void *threadData, uint64_t address, int ss_family,
                       struct sockaddr_storage *result) {
    return true;
}

ZT_Node *node_1init(int64_t now, void *ref) {
    struct ZT_Node_Callbacks callbacks;
    callbacks.version = 0;
    callbacks.stateGetFunction = &StateGetFunction;
    callbacks.statePutFunction = &StatePutFunction;
    callbacks.wirePacketSendFunction = &WirePacketSendFunction;
    callbacks.virtualNetworkFrameFunction = &VirtualNetworkFrameFunctionCallback;
    callbacks.virtualNetworkConfigFunction = &VirtualNetworkConfigFunctionCallback;
    callbacks.eventCallback = &EventCallback;
    callbacks.pathCheckFunction = &PathCheckFunction;
    callbacks.pathLookupFunction = &PathLookupFunction;
    ZT_Node *node;
    enum ZT_ResultCode rc = ZT_Node_new(&node, ref, NULL, &callbacks, (int64_t)now);
    OH_LOG_Print(LOG_APP, LOG_DEBUG, LOG_DOMAIN, "ZeroTier", "node init %{public}d", rc);
    if (rc != ZT_RESULT_OK) {
        if (node) {
            ZT_Node_delete(node);
            node = NULL;
        }
    }
    return node;
}

int addressPort(struct sockaddr_storage *addr) {
    int port = 0;
    switch (addr->ss_family) {
    case AF_INET6: {
        struct sockaddr_in6 *ipv6 = (struct sockaddr_in6 *)addr;
        port = ntohs(ipv6->sin6_port);
    } break;
    case AF_INET: {
        struct sockaddr_in *ipv4 = (struct sockaddr_in *)addr;
        port = ntohs(ipv4->sin_port);
    } break;
    default: {
        port = -1;
    }
    }
    return port;
}
unsigned char *addressBytes(struct sockaddr_storage *addr) {
    unsigned char *bytes;
    switch (addr->ss_family) {
    case AF_INET6: {
        struct sockaddr_in6 *ipv6 = (struct sockaddr_in6 *)addr;
        bytes = (unsigned char *)&ipv6->sin6_addr.s6_addr;
    } break;
    case AF_INET: {
        struct sockaddr_in *ipv4 = (struct sockaddr_in *)addr;
        bytes = (unsigned char *)&ipv4->sin_addr.s_addr;
    } break;
    default: {
        bytes = NULL;
    }
    }
    return bytes;
}
int addressLenght(struct sockaddr_storage *addr) {
    switch (addr->ss_family) {
    case AF_INET6: {
        struct sockaddr_in6 *ipv6 = (struct sockaddr_in6 *)addr;
        return 16;
    } break;
    case AF_INET: {
        struct sockaddr_in *ipv4 = (struct sockaddr_in *)addr;
        return 4;
    } break;
    }
    return 0;
}

bool isSocketAddressEmpty(struct sockaddr_storage addr) {

    //
    // was:
    // struct sockaddr_storage nullAddress = {0};
    //
    // but was getting this warning:
    // warning: suggest braces around initialization of subobject
    //
    // when building ZeroTierOne
    //
    struct sockaddr_storage emptyAddress; // NOLINT

    //
    // It is possible to assume knowledge about internals of sockaddr_storage and construct
    // correct 0-initializer, but it is simpler to just treat sockaddr_storage as opaque and
    // use memset here to fill with 0
    //
    // This is also done in InetAddress.hpp for InetAddress
    //
    memset(&emptyAddress, 0, sizeof(struct sockaddr_storage));

    return (memcmp(&addr, &emptyAddress, sizeof(struct sockaddr_storage)) == 0); // NOLINT
}

int string_to_sockaddr_storage(const char *ip_str, uint16_t port, struct sockaddr_storage *storage) {
    struct sockaddr_in *addr_in = (struct sockaddr_in *)storage;
    if (inet_pton(AF_INET, ip_str, &addr_in->sin_addr) == 1) {
        addr_in->sin_family = AF_INET;
        addr_in->sin_port = htons(port); // Set the port for IPv4
        return 0;                        // Successfully converted to IPv4
    }

    struct sockaddr_in6 *addr_in6 = (struct sockaddr_in6 *)storage;
    if (inet_pton(AF_INET6, ip_str, &addr_in6->sin6_addr) == 1) {
        addr_in6->sin6_family = AF_INET6;
        addr_in6->sin6_port = htons(port); // Set the port for IPv6
        return 0;                          // Successfully converted to IPv6
    }
    // If neither conversion worked, return an error
    return -1;
}

struct sockaddr_storage fromSocketAddressObject(int port, char *bytes, int family) {
    struct sockaddr_storage storage; // NOLINT
    if (string_to_sockaddr_storage(bytes, port, &storage) == 0) {
        if (storage.ss_family == AF_INET) {
            struct sockaddr_in *addr_in = (struct sockaddr_in *)&storage;
            char ip_buffer[INET_ADDRSTRLEN];
            inet_ntop(AF_INET, &addr_in->sin_addr, ip_buffer, sizeof(ip_buffer));
        } else if (storage.ss_family == AF_INET6) {
            struct sockaddr_in6 *addr_in6 = (struct sockaddr_in6 *)&storage;
            char ip_buffer[INET6_ADDRSTRLEN];
            inet_ntop(AF_INET6, &addr_in6->sin6_addr, ip_buffer, sizeof(ip_buffer));
        }
    }
    return storage;
}
