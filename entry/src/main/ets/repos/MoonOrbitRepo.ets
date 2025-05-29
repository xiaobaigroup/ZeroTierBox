import { relationalStore, ValuesBucket } from '@kit.ArkData'
import { Context } from '@kit.AbilityKit';
import fs from '@ohos.file.fs';
import { Constants } from '../common/Constans';
import { fileIo } from '@kit.CoreFileKit';
import File from '@system.file';

export class MoonOrbit{
  static MOON_FILE_PATH = "moons.d/%016x.moon";
  moonWorldId: string
  moonSeed: string
  fromFile: boolean
  cacheFile: boolean = false
  constructor(worldId: string, seed: string, file: boolean) {
    this.moonWorldId = worldId
    this.moonSeed = seed
    this.fromFile = file
  }
  cacheFilePath(context: Context): string{
    if(!fileIo.accessSync(context.filesDir + "/moons.d", fileIo.AccessModeType.EXIST)){
        fileIo.mkdir(context.filesDir + "/moons.d")
    }
    return context.filesDir + "/" + MoonOrbit.MOON_FILE_PATH.replace("%016x", this.moonWorldId.padStart(16, '0'));
  }
  tempFilePath(context: Context): string{
    return context.filesDir + "/" + Constants.FILE_TEMP;
  }
  checkCacheFile(context:Context): boolean {
    const moon = this.cacheFilePath(context)

    this.cacheFile = fs.accessSync(moon, fs.AccessModeType.EXIST)
    return this.cacheFile
  }
  deleteCacheFile(context:Context): void {
    const moon = context.filesDir + "/" + MoonOrbit.MOON_FILE_PATH.replace("%016x", this.moonWorldId.padStart(16, '0'))
    fs.unlink(moon)
  }
}

export class MoonOrbitRepo{
  store: relationalStore.RdbStore | undefined
  constructor() {
  }
  async init(store: relationalStore.RdbStore | undefined) {
    this.store = store
    this.initDb()
  }
  initDb() {
    try {
      const SQL_CREATE_TABLE = "CREATE TABLE IF NOT EXISTS MoonOrbits(moonWorldId TEXT PRIMARY KEY, moonSeed TEXT, fromFile INTEGER NOT NULL)"
      this.store?.executeSync(SQL_CREATE_TABLE); // 创建数据表
    } catch (e) {
      console.error(e)
    }
  }

  async delete(uuid: string) {
    const predicates = new relationalStore.RdbPredicates('MoonOrbits')
    predicates.equalTo('moonWorldId', uuid);
    await this.store!.delete(predicates);
  }
  async query(uuid: string | undefined) {
    if (uuid == undefined)
      return null
    const predicates = new relationalStore.RdbPredicates('MoonOrbits')
    predicates.equalTo('moonWorldId', uuid);
    const cursor = await this.store!.query(predicates);
    if (cursor.rowCount > 0) {
      cursor.goToNextRow();
      return this.getFromCursor(cursor);
    } else {
      return null;
    }
  }
  async queryAll(): Promise<MoonOrbit[]> {
    const predicates = new relationalStore.RdbPredicates('MoonOrbits')
    const cursor = await this.store!.query(predicates)
    const list: MoonOrbit[] = []
    cursor.goToNextRow()
    while (cursor.rowIndex >= 0 && cursor.rowIndex < cursor.rowCount) {
      list.push(this.getFromCursor(cursor))
      cursor.goToNextRow()
    }
    return list;
  }

  async addOrUpdate(details: MoonOrbit) {
    const predicates = new relationalStore.RdbPredicates('MoonOrbits')
    predicates.equalTo('moonWorldId', details.moonWorldId);
    const old = await this.store!.query(predicates)
    const input: ValuesBucket = {
      moonWorldId: details.moonWorldId,
      moonSeed: details.moonSeed,
      fromFile: details.fromFile ? 1: 0,
    }
    if (old.rowCount > 0){
      await this.store!.update(input, predicates)
    }
    else
      await this.store!.insert("MoonOrbits", input)
  }

  getFromCursor(c: relationalStore.ResultSet): MoonOrbit {
    const details = new MoonOrbit(
      c.getString(0),
      c.getString(1),
      c.getLong(2) == 1);
    return details;
  }
}