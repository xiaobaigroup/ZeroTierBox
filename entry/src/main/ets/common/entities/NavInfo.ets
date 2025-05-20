import Network from '@system.network'
import { Moon } from './Moon'

export interface netNavInfo {
  isNavbar: boolean,
  isNew?: boolean,
  network_info?: Network,
  moon_info?: Moon
}