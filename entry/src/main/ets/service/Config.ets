

export class ZTConfig {
  static async init(){
    PersistentStorage.persistProp("ztConfig", new ZTConfig())
  }
  disableIPv6: boolean = false
  customPlanet: boolean = false

}