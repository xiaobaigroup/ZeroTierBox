import { bundleManager } from "@kit.AbilityKit";

/**
 * 获取应用包信息
 */
export function getPackageInfo(){
  return bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION)
}