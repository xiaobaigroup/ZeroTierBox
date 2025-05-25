import { common } from '@kit.AbilityKit';

export class MoonOrbit {

  static MOON_FILE_PATH: string = "moons.d/%016x.moon";

  moonWorldId: number;
  moonSeed: number;
  fromFile: boolean;
  cacheFile: boolean = false;

  constructor(moonWorldId: number, moonSeed: number, fromFile: boolean) {
    this.moonWorldId = moonWorldId;
    this.moonSeed = moonSeed;
    this.fromFile = fromFile;
  }
  checkCacheFile(context: common.Context): void {
  }
  deleteCacheFile(context:  common.Context): void {
  }
}

