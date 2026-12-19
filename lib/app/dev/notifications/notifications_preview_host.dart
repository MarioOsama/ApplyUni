import 'dart:async';

import 'package:apply_uni_app/app/dev/notifications/notifications_preview_controlled_push.dart';
import 'package:apply_uni_app/app/dev/notifications/notifications_preview_entry.dart';
import 'package:apply_uni_app/app/dev/notifications/notifications_preview_repository.dart';
import 'package:apply_uni_app/features/notifications/data/notifications_store.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/clear_delivered_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/get_notification_permission_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/mark_notification_read_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/turn_on_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_cubit.dart';
import 'package:apply_uni_app/features/notifications/presentation/pages/notifications_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One Notifications screens entry (spec 008, T029): the real
/// [NotificationsPage] with the real cubit, use cases and store, over
/// [NotificationsPreviewRepository].
///
/// It sends no request and never touches the app's session or its own
/// notifications store. Back and "Back to Explore" both close the entry:
/// Explore is not part of the preview. The clock is fixed a day after the
/// newest item of the fixture, so the rows' times read as they would then.
class NotificationsPreviewHost extends StatefulWidget {
  /// Creates the host for [entry].
  const NotificationsPreviewHost({required this.entry, super.key});

  /// The state to show.
  final NotificationsPreviewEntry entry;

  /// The time the rows' ages are worked out from: the day after the
  /// fixture's newest item (2 December 2026).
  static DateTime clock() => DateTime(2026, 12, 3, 12);

  @override
  State<NotificationsPreviewHost> createState() =>
      _NotificationsPreviewHostState();
}

class _NotificationsPreviewHostState extends State<NotificationsPreviewHost> {
  late final NotificationsPreviewRepository _repository =
      NotificationsPreviewRepository(
        widget.entry.reply,
        recovers: widget.entry.recovers,
        markReadFailsOnce: widget.entry.markReadFailsOnce,
      );
  late final NotificationsPreviewControlledPush _push =
      NotificationsPreviewControlledPush(permission: widget.entry.permission);
  late final NotificationsStore _store = NotificationsStore(
    repository: _repository,
  );

  @override
  void dispose() {
    unawaited(_push.dispose());
    super.dispose();
  }

  void _leave() => unawaited(Navigator.of(context).maybePop());

  @override
  Widget build(BuildContext context) => BlocProvider<NotificationsListCubit>(
    create: (_) {
      final cubit = NotificationsListCubit(
        loadNotifications: LoadNotificationsUseCase(_store),
        watchNotifications: WatchNotificationsUseCase(_store),
        markNotificationRead: MarkNotificationReadUseCase(
          feed: _store,
          repository: _repository,
        ),
        clearDeliveredNotifications: ClearDeliveredNotificationsUseCase(_push),
        getPermission: GetNotificationPermissionUseCase(_push),
        turnOnNotifications: TurnOnNotificationsUseCase(_push),
      );
      unawaited(cubit.open());
      return cubit;
    },
    child: NotificationsPage(
      onBack: _leave,
      onExplore: _leave,
      onOpenApplication: (_) {},
      now: NotificationsPreviewHost.clock,
    ),
  );
}
