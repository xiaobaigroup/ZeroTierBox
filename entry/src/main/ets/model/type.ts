export enum DNSMode {
  NO_DNS,
  NETWORK_DNS,
  CUSTOM_DNS
}
export enum NetworkStatus {
  REQUESTING_CONFIGURATION = 0,
  OK = 1,
  ACCESS_DENIED = 2,
  NOT_FOUND = 3,
  PORT_ERROR = 4,
  CLIENT_TOO_OLD = 5,
  AUTHENTICATION_REQUIRED = 6
}
export enum NetworkType {
  UNKNOWN = 0,
  PRIVATE = 1,
  PUBLIC = 2
}