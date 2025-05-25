import { MoonOrbit } from "../../repos/MoonOrbitRepo"


export interface Moon {
  name: string,
  address: string,
  seed: string,
  config_area?: 'out' | 'in'
}

export const nullMoon: MoonOrbit = new MoonOrbit("","", false)