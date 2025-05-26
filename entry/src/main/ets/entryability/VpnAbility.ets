import {  VpnExtensionAbility } from '@kit.NetworkKit';
import { Want } from '@kit.AbilityKit';
import { SocketStubService } from '../ipc/SocketStubService';

export default class ClashVpnAbility extends VpnExtensionAbility {
  networkId: string = ""
  constructor() {
    super();
  }
  async onCreate(want: Want) {
    let socketStub = new SocketStubService(this.context)
    socketStub.onConnect(this.context)
  }
  onDestroy(){
  }
};




