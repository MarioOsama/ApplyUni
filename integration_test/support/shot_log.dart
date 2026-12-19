/// One line of progress for the run's log: step names and counts only.
///
/// Never pass an account, an address, a name or anything the app shows: the
/// log of a public GitHub run is public.
void shotLog(String message) {
  // The run's only channel to the workflow log.
  // ignore: avoid_print
  print('[shots] $message');
}
