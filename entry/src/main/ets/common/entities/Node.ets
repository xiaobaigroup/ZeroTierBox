
export interface Node {
  address: string,
  type: 'root' | 'moon',
  client_version: string,
  delay: number,
  comm_path: string
}

export const nullNode: Node = {
  address: '',
  type: 'root',
  client_version: '',
  delay: 0,
  comm_path: ''
}