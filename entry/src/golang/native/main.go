package main

import (
	"encoding/json"
	"fmt"
	"strconv"
	"time"

	napi "github.com/likuai2010/ohos-napi"
	"github.com/likuai2010/ohos-napi/entry"
	"github.com/likuai2010/ohos-napi/js"
	"github.com/xiaobai/zeroTier/native/bridge.go"
	"github.com/xiaobai/zeroTier/native/tun"
)

var ztService = tun.MakeZeroTierService()

func UpdateZeroTier(env js.Env, this js.Value, args []js.Value) any {
	fileDir, _ := napi.GetValueStringUtf8(env.Env, args[0].Value)
	route, _ := napi.GetValueBool(env.Env, args[1].Value)
	ipv6, _ := napi.GetValueBool(env.Env, args[2].Value)
	custom, _ := napi.GetValueBool(env.Env, args[3].Value)
	ztService.UpdateZeroTierConfig(fileDir, route, ipv6, custom)
	return 0
}

func StartNetwork(env js.Env, this js.Value, args []js.Value) any {
	networkId, _ := napi.GetValueStringUtf8(env.Env, args[0].Value)
	uintVal, _ := strconv.ParseUint(networkId, 16, 64)
	fmt.Println("StartNetwork ", networkId, (int64)(uintVal))
	bridge.Register("OnNetworkUpdated", env, args[1])
	ret := ztService.Start((int64)(uintVal))
	return ret
}
func LeaveNetwork(env js.Env, this js.Value, args []js.Value) any {
	promise := env.NewPromise()
	networkId, _ := napi.GetValueStringUtf8(env.Env, args[0].Value)
	uintVal, _ := strconv.ParseUint(networkId, 16, 64)
	go func() {
		fmt.Println("LeaveNetwork ", networkId, (int64)(uintVal))
		ztService.LeaveNetwork((int64)(uintVal))
		fmt.Println("LeaveNetwork finished ", networkId, (int64)(uintVal))
		promise.Resolve(true)
	}()
	return promise
}
func GetVirtualNetworkConfig(env js.Env, this js.Value, args []js.Value) any {
	networkId, _ := napi.GetValueStringUtf8(env.Env, args[0].Value)
	uintVal, _ := strconv.ParseUint(networkId, 16, 64)
	vnc := ztService.GetVirtualNetworkConfig((int64)(uintVal))
	config, _ := json.Marshal(vnc)
	return string(config)
}
func GetTunnelConfig(env js.Env, this js.Value, args []js.Value) any {
	networkId, _ := napi.GetValueStringUtf8(env.Env, args[0].Value)

	uintVal, _ := strconv.ParseUint(networkId, 16, 64)
	vnc := ztService.GetTunnelConfig((int64)(uintVal))
	config, _ := json.Marshal(vnc)
	return config
}
func UpdateTunnelConfig(env js.Env, this js.Value, args []js.Value) any {
	networkId, _ := napi.GetValueStringUtf8(env.Env, args[0].Value)
	uintVal, _ := strconv.ParseUint(networkId, 16, 64)
	tunFd, _ := napi.GetValueInt32(env.Env, args[1].Value)
	vnc := ztService.UpdateTunnelConfig(int(tunFd), (int64)(uintVal))
	return vnc
}

func OnEvent(env js.Env, this js.Value, args []js.Value) any {
	bridge.Register("OnEvent", env, args[0])
	return true
}
func GetPeers(env js.Env, this js.Value, args []js.Value) any {
	if ztService.GetNode() == nil {
		return "[]"
	}
	vnc := ztService.GetNode().Peers()
	config, _ := json.Marshal(vnc)
	return string(config)
}
func Orbit(env js.Env, this js.Value, args []js.Value) any {
	if ztService.GetNode() == nil {
		return -1
	}
	moonIds, _ := napi.GetValueStringUtf8(env.Env, args[0].Value)
	seedIds, _ := napi.GetValueStringUtf8(env.Env, args[1].Value)
	moonId, _ := strconv.ParseInt(moonIds, 16, 64)
	seedId, _ := strconv.ParseInt(seedIds, 16, 64)
	println("Orbit", moonIds, moonId)
	vnc := ztService.GetNode().Orbit(int64(moonId), int64(seedId))
	println("Orbit resut", vnc)
	return string(vnc)
}
func GetNodeStatus(env js.Env, this js.Value, args []js.Value) any {
	if ztService.GetNode() == nil {
		return ""
	}
	vnc := ztService.GetNode().Status()
	config, _ := json.Marshal(vnc)
	return string(config)
}
func GetNetworkConfigs(env js.Env, this js.Value, args []js.Value) any {
	vnc := ztService.GetNode().NetworkConfigs()
	config, _ := json.Marshal(vnc)
	return string(config)
}

func GetPromiseResolve(env js.Env, this js.Value, args []js.Value) any {
	tsfn := env.CreateThreadsafeFunction(args[0], "xxxxx")
	go func() {
		i := 0
		for {
			time.Sleep(time.Second)
			tsfn.Call(env.ValueOf("1122"), env.ValueOf(i))
			i++
		}
	}()
	return 1
}
func init() {

	entry.Export("UpdateZeroTier", js.AsCallback(UpdateZeroTier))
	entry.Export("StartNetwork", js.AsCallback(StartNetwork))
	entry.Export("LeaveNetwork", js.AsCallback(LeaveNetwork))
	entry.Export("GetVirtualNetworkConfig", js.AsCallback(GetVirtualNetworkConfig))
	entry.Export("GetTunnelConfig", js.AsCallback(GetTunnelConfig))
	entry.Export("UpdateTunnelConfig", js.AsCallback(UpdateTunnelConfig))
	entry.Export("OnEvent", js.AsCallback(OnEvent))
	entry.Export("GetPeers", js.AsCallback(GetPeers))
	entry.Export("Orbit", js.AsCallback(Orbit))
	entry.Export("GetNodeStatus", js.AsCallback(GetNodeStatus))
	entry.Export("GetNetworkConfigs", js.AsCallback(GetNetworkConfigs))
	entry.Export("TestPromise", js.AsCallback(GetPromiseResolve))
}

func main() {
	panic("Stub!")
}
