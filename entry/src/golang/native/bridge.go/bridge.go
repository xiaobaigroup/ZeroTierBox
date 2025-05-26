package bridge

import "github.com/likuai2010/ohos-napi/js"

var (
	OnNetworkUpdated string = "OnNetworkUpdated"
	OnEvent          string = "OnEvent"
)

type JsBridge struct {
	tsfnMap map[string]js.TsFunc
}

var tsfnMap = make(map[string]js.TsFunc, 0)

func Register(key string, env js.Env, fun js.Value) {
	tsfnMap[key] = env.CreateThreadsafeFunction(fun, key)
}
func SendEvent(key string, val any) {
	tsfn := tsfnMap[key]
	env := tsfn.Env
	if tsfn.Value != nil {
		tsfnMap[key].Call(env.ValueOf(key), env.ValueOf(val))
	}
}
