import 'dart:convert';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:apply_uni_app/features/auth/data/datasources/student_marker.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/known_sign_in_methods_repository.dart';
import 'package:fpdart/fpdart.dart';

/// The [KnownSignInMethodsRepository] over secure storage.
///
/// The record is a JSON map `{fingerprint: [provider ids]}`, keyed by 003's
/// FNV-1a [studentMarker] of the user id (research R4). A record that is
/// missing or isn't that shape reads as empty and is replaced by the next
/// write. Provider ids this version doesn't know are kept on write and
/// skipped on read, so a newer version's entries survive.
///
/// Changes run one after another, so two quick writes can't lose one.
class KnownSignInMethodsRepositoryImpl implements KnownSignInMethodsRepository {
  /// Creates the repository.
  KnownSignInMethodsRepositoryImpl({
    required AuthLocalDataSource local,
    required AppLogger logger,
  }) : _local = local,
       _logger = logger;

  final AuthLocalDataSource _local;
  final AppLogger _logger;

  // The tail of the queued changes; each one waits for the one before.
  Future<void> _queue = Future<void>.value();

  @override
  Future<Either<Failure, Unit>> add(String userId, KnownProvider provider) =>
      _change(userId, (ids) => ids..add(provider.providerId));

  @override
  Future<Either<Failure, Unit>> forget(
    String userId,
    KnownProvider provider,
  ) => _change(userId, (ids) => ids..remove(provider.providerId));

  @override
  Future<Either<Failure, Unit>> forgetAll(String userId) =>
      _change(userId, (ids) => ids..clear());

  @override
  Future<Either<Failure, Set<KnownProvider>>> read(String userId) async {
    if (userId.isEmpty) return const Right({});
    try {
      final ids = (await _readRecord())[studentMarker(userId)] ?? const [];
      return Right({
        for (final id in ids) ?KnownProvider.fromProviderId(id),
      });
    } on Object catch (e) {
      _logger.warning('Could not read sign-in methods: ${e.runtimeType}');
      return const Right({});
    }
  }

  Future<Either<Failure, Unit>> _change(
    String userId,
    Set<String> Function(Set<String> ids) update,
  ) {
    // An unknown account has nothing to remember, and its fingerprint would
    // match every other unknown account.
    if (userId.isEmpty) return Future.value(const Right(unit));
    final result = _queue.then((_) async {
      try {
        final record = await _readRecord();
        final key = studentMarker(userId);
        final ids = update({...?record[key]});
        if (ids.isEmpty) {
          record.remove(key);
        } else {
          record[key] = ids.toList()..sort();
        }
        await _local.writeKnownSignInMethods(jsonEncode(record));
        return const Right<Failure, Unit>(unit);
      } on Object catch (e) {
        _logger.warning('Could not save sign-in methods: ${e.runtimeType}');
        return const Left<Failure, Unit>(Failure.cache());
      }
    });
    _queue = result;
    return result;
  }

  /// The stored map, or an empty one when it is missing or malformed.
  Future<Map<String, List<String>>> _readRecord() async {
    final json = await _local.readKnownSignInMethods();
    if (json == null) return {};
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map<String, Object?>) return {};
      return {
        for (final MapEntry(:key, :value) in decoded.entries)
          if (value is List) key: [...value.whereType<String>()],
      };
    } on FormatException {
      return {};
    }
  }
}
