/// Whether the device currently has a usable network interface.
///
/// This reflects network interfaces only, not real internet reachability;
/// server reachability is reported through request failures instead.
enum ConnectivityStatus {
  /// At least one network interface (Wi-Fi, mobile, ethernet, ...) is up.
  online,

  /// No network interface is available.
  offline,
}
