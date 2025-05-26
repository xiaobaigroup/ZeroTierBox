#include <stddef.h>
#include <stdbool.h>
#include <ZeroTierOne.h>

int StateGetFunctionGo(ZT_Node *node, void *userData, void *threadData, enum ZT_StateObjectType type, uint64_t id,
                       void *buffer, unsigned int bufferLength);
void StatePutFunctionGo(ZT_Node *node, void *userData, void *threadData, enum ZT_StateObjectType type, uint64_t id,
                        void *buffer, int bufferLength);
void EventCallbackGo(ZT_Node *node, void *userData, void *threadData, enum ZT_Event event, void *data);
int VirtualNetworkConfigFunctionCallbackGo(ZT_Node *node, void *userData, void *threadData, uint64_t nwid, void **nuptr,
                                           enum ZT_VirtualNetworkConfigOperation operation,
                                           ZT_VirtualNetworkConfig *config);
void VirtualNetworkFrameFunctionCallbackGo(ZT_Node *node, void *userData, void *threadData, uint64_t nwid, void **nuptr,
                                           uint64_t sourceMac, uint64_t destMac, unsigned int etherType,
                                           unsigned int vlanid, void *frameData, int frameLength);

int WirePacketSendFunctionGo(ZT_Node *node, void *userData, void *threadData, int64_t localSocket,
                             struct sockaddr_storage *remoteAddress, void *buffer, unsigned int bufferSize,
                             unsigned int ttl);
int PathCheckFunctionGo(ZT_Node *node, void *userPtr, void *threadPtr, uint64_t address, int64_t localSocket,
                        struct sockaddr_storage *remoteAddress);

typedef struct {
    int port;
    unsigned char *address;
    int family;
} CAssignedAddress;


CAssignedAddress *PathLookupFunctionGo(ZT_Node *node, void *userPtr, void *threadPtr, uint64_t address, int ss_family,
                                       struct sockaddr_storage *result);
unsigned char *addressBytes(struct sockaddr_storage *addr);
int addressLenght(struct sockaddr_storage *addr);
int addressPort(struct sockaddr_storage *addr);
ZT_Node *node_1init(int64_t now, void *ref);

bool isSocketAddressEmpty(struct sockaddr_storage addr);
static ZT_VirtualNetworkConfig getVirtualNetworkConfig(ZT_VirtualNetworkConfig *configList, int index) {
    return configList[index];
}

struct sockaddr_storage fromSocketAddressObject(int port, char *bytes, int family);
