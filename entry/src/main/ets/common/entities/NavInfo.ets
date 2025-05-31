import { MoonOrbit } from '../../repos/MoonOrbitRepo'
import { Network } from './Network'

export interface netNavInfo {
  isNavbar: boolean,
  isNew?: boolean,
  network_info?: Network,
  moon_info?: MoonOrbit
}