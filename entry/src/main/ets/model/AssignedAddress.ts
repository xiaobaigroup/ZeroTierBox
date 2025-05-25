export class AssignedAddress {
  id: number;
  networkId: number;
  type: AddressType;
  addressBytes: Uint8Array; // `byte[]` in Java corresponds to `Uint8Array` in TypeScript
  addressString: string;
  prefix: number;

  constructor(
    id: number,
    networkId: number,
    type: AddressType,
    addressBytes: Uint8Array,
    addressString: string,
    prefix: number
  ) {
    this.id = id;
    this.networkId = networkId;
    this.type = type;
    this.addressBytes = addressBytes;
    this.addressString = addressString;
    this.prefix = prefix;
  }
}
enum AddressType {
  UNKNOWN,
  IPV4,
  IPV6
}
