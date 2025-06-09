cmake_minimum_required(VERSION 3.2)

project(ZeroTierOneNAPI)


if(WIN32)
    add_definitions(-DNOMINMAX)
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} /EHsc /W3 /MP")
endif()

if(APPLE)
    set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -arch i386 -arch x86_64 -Wall -O3 -flto -fPIE -fvectorize -fstack-protector -mmacosx-version-min=10.7 -Wno-unused-private-field")
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} ${CMAKE_C_FLAGS} -fno-rtti")
endif()

file(GLOB core_src_glob zerotier/node/*.cpp)

set(src_files
    zerotier/osdep/OSUtils.cpp
)

set(include_dirs
    ${CMAKE_CURRENT_SOURCE_DIR}/zerotier/include/
    ${CMAKE_CURRENT_SOURCE_DIR}/zerotier/node/
    ${CMAKE_CURRENT_SOURCE_DIR}/zerotier/ext/
    ${CMAKE_CURRENT_SOURCE_DIR}/zerotier/ext/prometheus-cpp-lite-1.0/core/include/
    ${CMAKE_CURRENT_SOURCE_DIR}/zerotier/ext/prometheus-cpp-lite-1.0/simpleapi/include/
    ${Java_INCLUDE_DIRS})

if(WIN32)
    set(include_dirs
        ${include_dirs}
        ${Java_INCLUDE_DIRS}/win32)
endif()

list(APPEND include_dirs
   ${CMAKE_CURRENT_SOURCE_DIR}/native/sdk
   ${CMAKE_CURRENT_SOURCE_DIR}/native/tun
)


include_directories(
    ${include_dirs}
)

add_library(${PROJECT_NAME} SHARED ${src_files} ${core_src_glob})
add_compile_definitions(-DZT_TRACE)
if(APPLE)
    set_target_properties(${PROJECT_NAME} PROPERTIES SUFFIX ".jnilib")
endif()

set(link_libs)

if(WIN32)
    set(link_libs
        wsock32
        ws2_32
    )
endif()
target_include_directories(${PROJECT_NAME} PUBLIC ${include_dirs} )
target_link_libraries(${PROJECT_NAME} ${link_libs} hilog_ndk.z)

set(CMAKE_CXX_STANDARD 20)

include_directories(
    ${include_dirs}
    json/include
)
add_library(zerotierbox SHARED
native/napi_init.cpp
native/tun/ztService.cpp
native/tun/TunTapAdapter.cpp
native/tun/UdpConn.cpp
native/NapiUtils.cpp
)

target_link_libraries(zerotierbox ${PROJECT_NAME} hilog_ndk.z libace_napi.z.so )
target_include_directories(zerotierbox PUBLIC ${include_dirs})
