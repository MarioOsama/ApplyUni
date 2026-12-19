import 'dart:async';
import 'dart:convert';

import 'package:apply_uni_app/app/dev/notifications/notifications_preview_fixture.dart';
import 'package:apply_uni_app/app/dev/notifications/notifications_preview_kinds.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/notifications/data/models/notification_model.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:fpdart/fpdart.dart';

/// The server the Notifications screens talk to (spec 008, T029): it answers
/// the list as [reply] says and sends no request.
///
/// It sits behind the real `NotificationsStore`, so the real store, use
/// cases and cubit run. The list is the PROVISIONAL fixture's copy, read
/// through the app's own item parser, so the items the app skips are
/// skipped here too.
class NotificationsPreviewRepository implements NotificationsRepository {
  /// Creates the stub. With [recovers], the first load fails as [reply] says
  /// and every later one gives the list, so Try again can be seen working.
  /// With [markReadFailsOnce], the first mark as read is refused (N.13) and
  /// every later one is accepted, so Retry can be seen working.
  NotificationsPreviewRepository(
    this.reply, {
    this.recovers = false,
    this.markReadFailsOnce = false,
  });

  /// How the list is answered.
  final NotificationsPreviewReply reply;

  /// Whether Try again works after the first failure.
  final bool recovers;

  /// Whether the first mark as read is refused.
  final bool markReadFailsOnce;

  int _loads = 0;
  bool _markRefused = false;

  /// The fixture's notifications, as the app reads them.
  static List<AppNotification> get fixtureItems => NotificationModel.parseList(
    jsonDecode(notificationsPreviewFixture),
  ).toEntities();

  @override
  Future<Either<Failure, List<AppNotification>>> load() async {
    final first = _loads++ == 0;
    if (recovers && !first) return Right(fixtureItems);
    return switch (reply) {
      NotificationsPreviewReply.list => Right(fixtureItems),
      NotificationsPreviewReply.empty => const Right([]),
      // A future that never completes leaves no timer behind.
      NotificationsPreviewReply.never =>
        Completer<Either<Failure, List<AppNotification>>>().future,
      NotificationsPreviewReply.serverError => const Left(
        Failure.server(statusCode: 500),
      ),
      NotificationsPreviewReply.noConnection => const Left(Failure.network()),
    };
  }

  // Accepted, except the first one when N.13 asks for a refusal.
  @override
  Future<Either<Failure, Unit>> markRead(int id) async {
    if (markReadFailsOnce && !_markRefused) {
      _markRefused = true;
      return const Left(Failure.server(statusCode: 500));
    }
    return const Right(unit);
  }
}
