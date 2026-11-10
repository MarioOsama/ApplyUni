/// The catalogue's in-memory cache (spec 005, research R3).
///
/// It keeps each load's **future**, so callers that ask while a load runs
/// share it instead of sending the same requests again. A load that fails
/// is dropped, so the next caller loads again; `refresh` replaces an entry.
///
/// It lives as long as the app process and is never cleared on sign-out:
/// the catalogue is public data, the same for every student and guest, so
/// nothing personal is kept here (CLAUDE.md §7 per-user caches don't apply).
class CatalogueMemoryCache {
  final Map<Object, Future<Object?>> _entries = {};

  /// The value stored under [key], loading it with [load] when there is
  /// none, or when [refresh] is true.
  ///
  /// [key] must be equal for the same request (a record of the request's
  /// parameters works) and must always be used with the same [T].
  Future<T> getOrLoad<T>(
    Object key,
    Future<T> Function() load, {
    bool refresh = false,
  }) {
    final cached = _entries[key];
    if (cached != null && !refresh) return cached.then((value) => value as T);

    final future = Future<T>.sync(load);
    _entries[key] = future;
    future.ignore();
    return future.catchError((Object error, StackTrace stackTrace) {
      // Only drop the entry if it is still this load: a refresh that
      // started meanwhile must keep its own.
      if (identical(_entries[key], future)) _entries.remove(key)?.ignore();
      Error.throwWithStackTrace(error, stackTrace);
    });
  }
}
