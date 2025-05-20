
export interface Moon {
  name: string,
  address: string,
  seed: string,
  config_area?: 'out' | 'in'
}

export const nullMoon: Moon = {
  name: '',
  address: '',
  seed: ''
}