import { relationalStore, ValuesBucket } from '@kit.ArkData'
import { common } from '@kit.AbilityKit';
import { Network, NetworkConfig } from '../model/NetworkConfig';


export function generateUUID() {
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
    const r = Math.random() * 16 | 0;
    const v = c === 'x' ? r : (r & 0x3 | 0x8);
    return v.toString(16);
  });
}


export class NetworkRepo{
  store: relationalStore.RdbStore | undefined
  constructor() {
  }
  async init(context: common.Context) {
    const STORE_CONFIG: relationalStore.StoreConfig = {
      name: 'zeroTier.db', // 数据库文件名
      securityLevel: relationalStore.SecurityLevel.S1 // 数据库安全级别
    };
    this.store = await relationalStore.getRdbStore(context, STORE_CONFIG)
    this.initDb()
  }
  initDb() {
    try {
      const SQL_CREATE_TABLE = "CREATE TABLE IF NOT EXISTS Networks(networkId TEXT PRIMARY KEY, networkName TEXT NOT NULL, lastActivated INTEGER NOT NULL, networkConfig TEXT NOT NULL)"
      this.store?.executeSync(SQL_CREATE_TABLE); // 创建数据表
    } catch (e) {
      console.error(e)
    }
  }

  async delete(uuid: string) {
    const predicates = new relationalStore.RdbPredicates('Networks')
    predicates.equalTo('networkId', uuid);
    await this.store!.delete(predicates);
  }
  async query(uuid: string | undefined) {
    if(uuid == undefined)
      return null
    const predicates = new relationalStore.RdbPredicates('Networks')
    predicates.equalTo('networkId', uuid);
    const cursor = await this.store!.query(predicates);
    if (cursor.rowCount > 0) {
      cursor.goToNextRow();
      return this.getFromCursor(cursor);
    } else {
      return null;
    }
  }
  async queryAll(): Promise<Network[]> {
    const predicates = new relationalStore.RdbPredicates('Networks')
    const cursor = await this.store!.query(predicates)
    const list: Network[] = []
    cursor.goToNextRow()
    while (cursor.rowIndex >= 0 && cursor.rowIndex < cursor.rowCount) {
      list.push(this.getFromCursor(cursor))
      cursor.goToNextRow()
    }
    return list;
  }

  async addOrUpdate(details: Network) {
    const predicates = new relationalStore.RdbPredicates('Networks')
    predicates.equalTo('networkId', details.networkId);
    const old = await this.store!.query(predicates)
    const input: ValuesBucket = {
      networkId: details.networkId,
      networkName: details.networkName ?? '未知',
      lastActivated: details.lastActivated ? 1: 0,
      networkConfig: JSON.stringify(details.networkConfig)
    }
    if (old.rowCount > 0){
      await this.store!.update(input, predicates)
    }
    else
      await this.store!.insert("Networks", input)
  }
  async fetchLastActivated() {
    const predicates = new relationalStore.RdbPredicates('Networks')
    predicates.equalTo('lastActivated', 1);
    const cursor = await this.store!.query(predicates)
    const list: Network[] = []
    cursor.goToNextRow()
    while (cursor.rowIndex >= 0 && cursor.rowIndex < cursor.rowCount) {
      list.push(this.getFromCursor(cursor))
      cursor.goToNextRow()
    }
    return list[0]
  }

  async active(net: Network){
    const predicates = new relationalStore.RdbPredicates('Networks')
    predicates.equalTo('lastActivated', 1);
    await this.store!.update({ 'lastActivated': 0 }, predicates)
    const currentQueue = new relationalStore.RdbPredicates('Networks')
    currentQueue.equalTo('networkId', net.networkId);
    await this.store!.update({ 'lastActivated': 1 }, currentQueue)
  }

  getFromCursor(c: relationalStore.ResultSet): Network {
    const details = new Network(
      c.getString(0),
      c.getString(1),
      c.getLong(2) == 1,
      JSON.parse(c.getString(3)) as NetworkConfig);
    return details;
  }
}