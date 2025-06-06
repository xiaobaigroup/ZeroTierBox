//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_CONSTANTS_H
#define ZEROTIERBOX_CONSTANTS_H
#include <string>

namespace constants {
    const std::string PREF_NETWORK_USE_CELLULAR_DATA = "network_use_cellular_data";
    const std::string PREF_PLANET_USE_CUSTOM = "planet_use_custom";
    const std::string PREF_SET_PLANET_FILE = "set_planet_file";
    const std::string PREF_NETWORK_DISABLE_IPV6 = "network_disable_ipv6";
    const std::string PREF_GENERAL_START_ZEROTIER_ON_BOOT = "general_start_zerotier_on_boot";
    const std::string PREF_DISABLE_NO_NOTIFICATION_ALERT = "disable_no_notification_alert";
    const std::string FILE_CUSTOM_PLANET = "planet.custom";
    const std::string FILE_TEMP = "temp";
    const std::string FILE_PLANET = "planet";
    const std::string CHANNEL_ID = "ZerotierFix";
    const std::string VPN_SESSION_NAME = "ZerotierFix";
}




#endif //ZEROTIERBOX_CONSTANTS_H
