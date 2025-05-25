import Network from '@system.network'
import { MoonOrbit } from '../../repos/MoonOrbitRepo'

export interface netNavInfo {
  isNavbar: boolean,
  isNew?: boolean,
  network_info?: Network,
  moon_info?: MoonOrbit
}