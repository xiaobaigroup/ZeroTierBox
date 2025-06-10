#include "napi/native_api.h"
#include "NapiUtils.h"
#include "ztService.h"
#include <nlohmann/json.hpp>


static ZeroTierOneService* ztService = new ZeroTierOneService();

napi_threadsafe_function networkUpdated;
struct CallbackInfo{
    int status;
    int socketFd;
};
static CallbackInfo callbackInfo;


std::string networkToJson(ZT_VirtualNetworkConfig &config){
    nlohmann::json assignedAddr;
    for (int i=0; i< config.assignedAddressCount; i++) {
        std::string ip = utils::getIPString(config.assignedAddresses[i]);
        int port = utils::getPort(config.assignedAddresses[i]);
        assignedAddr.push_back({ {"address", ip}, {"port", port} });
    }
    nlohmann::json routes ;
    for (int i=0; i< config.routeCount; i++) {
        std::string ip = utils::getIPString(config.routes[i].target);
        int port = utils::getPort(config.routes[i].target);
        routes.emplace_back((ip + "/" + std::to_string(port)));
    }
    nlohmann::json dns;
    for (int i = 0; i < ZT_MAX_DNS_SERVERS; i++) {
        if (&config.dns.server_addr[i] != nullptr) {
            std::string ip = utils::getIPString(config.dns.server_addr[i]);
            int port = utils::getPort(config.dns.server_addr[i]);
            dns.push_back({ {"address", ip}, {"port", port} });
        }
    }
    nlohmann::json vnc = {
            {"nwid", config.nwid},
            {"mac", config.mac},
            {"name", config.name},
            {"status", config.status},
            {"dhcp", config.dhcp},
            {"bridge", config.bridge},
            {"broadcastEnabled", config.broadcastEnabled},
            {"portError", config.portError},
            {"netconfRevision", config.netconfRevision},
            {"assignedAddresses", assignedAddr},
            {"routes", routes},
            {"dns", {
                    {"domain", config.dns.domain},
                    {"server_addr", dns }
                }
            }
    };
    return vnc.dump();
}


void networkUpdatedJsCb(napi_env env, napi_value jsCallback, void *context, void *data) {
    CallbackInfo* info = (CallbackInfo*) data;
    napi_value args[2] = { NapiUtils::toNapiValue(env, info->status),NapiUtils::toNapiValue(env, info->socketFd) };
    
    napi_call_function(env, nullptr, jsCallback, 2, args, nullptr);
}


static napi_value StartNetwork(napi_env env, napi_callback_info info)
{
    SETUP_NAPI_ARGS(env, info, 2);
    DEFINE_NAPI_ARG(std::string, networkId, env, args[0]);
    long value = std::stoul(networkId, nullptr, 16);
    ztService->start(value, [](int status, int socketFd){
        callbackInfo.status = status;
        callbackInfo.socketFd = socketFd;
        napi_call_threadsafe_function(networkUpdated, &callbackInfo, napi_tsfn_nonblocking);
    });
    napi_value resname;
    napi_create_string_latin1(env,"ddd", NAPI_AUTO_LENGTH, &resname);
    napi_create_threadsafe_function(
            env, args[1],
            /*async_resource=*/nullptr, /*async_resource_name=*/resname,
            /*max_queue_size=*/0, /*initial_thread_count=*/1,
            /*thread_finalize_data=*/nullptr, /*thread_finalize_cb=*/nullptr,
            /*context=*/nullptr, networkUpdatedJsCb, &networkUpdated
    );
//    NAPI_RETURN_IF_NOT_OK(
//        [&] {
//            napi_throw_error(env, "IllegalArgument", "Failed to create callback");
//            return nullptr;
//        }(),
//        napi_create_threadsafe_function(
//            env, args[1],
//            /*async_resource=*/nullptr, /*async_resource_name=*/NapiUtils::toNapiValue(env, "GameStreamManager"),
//            /*max_queue_size=*/0, /*initial_thread_count=*/1,
//            /*thread_finalize_data=*/nullptr, /*thread_finalize_cb=*/nullptr,
//            /*context=*/nullptr, NapiUtils::callJsCb, &networkUpdated
//        )
//    );
    return nullptr;
}
static napi_value UpdateZeroTier(napi_env env, napi_callback_info info)
{
    SETUP_NAPI_ARGS(env, info, 4);
    DEFINE_NAPI_ARG(std::string, filePath, env, args[0]);
    DEFINE_NAPI_ARG(bool, route, env, args[1]);
    DEFINE_NAPI_ARG(bool, ipv6, env, args[2]);
    DEFINE_NAPI_ARG(bool, custom, env, args[3]);
    ztService->dataStore->fileDir = filePath;
    ztService->filePath = filePath;
    ztService->disableIPv6 = ipv6;
    ztService->isRouteViaZeroTier = route;
    ztService->custom = ipv6;
    return nullptr;
}
static napi_value LeaveNetwork(napi_env env, napi_callback_info info)
{
    SETUP_NAPI_ARGS(env, info, 1);
    DEFINE_NAPI_ARG(std::string, networkId, env, args[0]);
    long value = std::stoul(networkId, nullptr, 16);
    ztService->leaveNetwork(value);
    return nullptr;
}
static napi_value GetVirtualNetworkConfig(napi_env env, napi_callback_info info)
{
    SETUP_NAPI_ARGS(env, info, 1);
    DEFINE_NAPI_ARG(std::string, networkId, env, args[0]);
    long value = std::stoul(networkId, nullptr, 16);
    ZT_VirtualNetworkConfig* config = ztService->getVirtualNetworkConfig(value);
    if (config != nullptr) {
        std::string json = networkToJson(*config);
        return NapiUtils::toNapiValue<std::string>(env, json);
    }
    return nullptr;
 
}
static napi_value GetNetworkConfigs(napi_env env, napi_callback_info info)
{
    return nullptr;
}
static napi_value GetPeers(napi_env env, napi_callback_info info)
{
    if(ztService->node){
        ZT_PeerList* peerList = ztService->node->Peers();
        nlohmann::json peer;
  
        for (int i=0; i<  peerList->peerCount; i++) {
            ZT_Peer p = peerList->peers[i];
            std::string addr = utils::AddressToHex(p.address);
              nlohmann::json paths;
            for (int j=0; j < p.pathCount; j++) {
                ZT_PeerPhysicalPath path = p.paths[i];
                paths.push_back({ 
                    {"address", {{"address", utils::getIPString(path.address)},{"port",utils::getPort(path.address)}}}, 
                    {"perferred", path.preferred}, 
                });
            }
            peer.push_back({ 
                {"address", addr}, 
                {"versionMajor", p.versionMajor}, 
                {"versionMinor", p.versionMinor}, 
                {"versionRev", p.versionRev}, 
                {"latency", p.latency}, 
                {"role", p.role},
                {"paths", paths}
            });
        }
        return NapiUtils::toNapiValue<std::string>(env, peer.dump());
    }
    return NapiUtils::toNapiValue<std::string>(env, "[]");
}
static napi_value Orbit(napi_env env, napi_callback_info info)
{
     SETUP_NAPI_ARGS(env, info, 2);
    return nullptr;
}
static napi_value GetNodeStatus(napi_env env, napi_callback_info info)
{
    SETUP_NAPI_ARGS(env, info, 1);
    return nullptr;
}
static napi_value UpdateTunnelConfig(napi_env env, napi_callback_info info)
{
    SETUP_NAPI_ARGS(env, info, 2);
    DEFINE_NAPI_ARG(std::string, networkId, env, args[0]);
    DEFINE_NAPI_ARG(int, tunFd, env, args[1]);
    long value = std::stoul(networkId, nullptr, 16);
    ztService->updateTunnelConfig(value, tunFd);
    return nullptr;
}
static napi_value OnEvent(napi_env env, napi_callback_info info)
{
    return nullptr;
}

EXTERN_C_START
static napi_value Init(napi_env env, napi_value exports)
{
    napi_property_descriptor desc[] = {
        { "StartNetwork", nullptr, StartNetwork, nullptr, nullptr, nullptr, napi_default, nullptr },
        { "UpdateZeroTier", nullptr, UpdateZeroTier, nullptr, nullptr, nullptr, napi_default, nullptr },
        { "LeaveNetwork", nullptr, LeaveNetwork, nullptr, nullptr, nullptr, napi_default, nullptr },
        { "GetVirtualNetworkConfig", nullptr, GetVirtualNetworkConfig, nullptr, nullptr, nullptr, napi_default, nullptr },
        { "GetNetworkConfigs", nullptr, GetNetworkConfigs, nullptr, nullptr, nullptr, napi_default, nullptr },
        { "GetPeers", nullptr, GetPeers, nullptr, nullptr, nullptr, napi_default, nullptr },
        { "Orbit", nullptr, Orbit, nullptr, nullptr, nullptr, napi_default, nullptr },
        { "GetNodeStatus", nullptr, GetNodeStatus, nullptr, nullptr, nullptr, napi_default, nullptr },
        { "UpdateTunnelConfig", nullptr, UpdateTunnelConfig, nullptr, nullptr, nullptr, napi_default, nullptr },
        { "OnEvent", nullptr, OnEvent, nullptr, nullptr, nullptr, napi_default, nullptr },
    };
    napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc);
    return exports;
}
EXTERN_C_END

static napi_module demoModule = {
    .nm_version = 1,
    .nm_flags = 0,
    .nm_filename = nullptr,
    .nm_register_func = Init,
    .nm_modname = "zerotierbox",
    .nm_priv = ((void*)0),
    .reserved = { 0 },
};

extern "C" __attribute__((constructor)) void RegisterEntryModule(void)
{
    napi_module_register(&demoModule);
}
