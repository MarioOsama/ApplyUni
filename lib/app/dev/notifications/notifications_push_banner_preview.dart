import 'dart:async';

import 'package:apply_uni_app/app/dev/notifications/notifications_preview_controlled_push.dart';
import 'package:apply_uni_app/app/dev/notifications/notifications_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/notifications/notifications_preview_repository.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/notifications/data/notifications_store.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_foreground_push_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/push_banner_host.dart';
import 'package:flutter/material.dart';

/// The N.8 preview (spec 008, T052): the real [PushBannerHost] over a screen
/// with two buttons that stand in for a push arriving while the app is open.
///
/// One push is in English, the other in Arabic with a long text, to see the
/// banner in both directions and cut at two lines. No push is sent or read:
/// the host listens to [NotificationsPreviewControlledPush], and the reload
/// it asks for goes to the stub server. Tapping the banner closes it, as the
/// app layer's tap would open the list. Dev builds only; labels are English.
class NotificationsPushBannerPreview extends StatefulWidget {
  /// Creates the preview.
  const NotificationsPushBannerPreview({super.key});

  @override
  State<NotificationsPushBannerPreview> createState() =>
      _NotificationsPushBannerPreviewState();
}

class _NotificationsPushBannerPreviewState
    extends State<NotificationsPushBannerPreview> {
  final NotificationsPreviewControlledPush _push =
      NotificationsPreviewControlledPush();
  late final NotificationsStore _store = NotificationsStore(
    repository: NotificationsPreviewRepository(
      NotificationsPreviewReply.list,
    ),
  );

  static const PushMessage _english = PushMessage(
    notificationId: 101,
    title: 'Document needed',
    body: 'Please upload a clear copy of your passport photo page.',
  );

  static const PushMessage _arabic = PushMessage(
    notificationId: 103,
    title: 'مستند مطلوب',
    body:
        'نحتاج إلى نسخة واضحة من صفحة الصورة في جواز سفرك لإرسال طلبك إلى '
        'الجامعات التي اخترتها. يرجى رفعها من قسم مستنداتي.',
  );

  @override
  void dispose() {
    unawaited(_push.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PushBannerHost(
    signedIn: true,
    watchMessages: WatchForegroundPushUseCase(_push),
    loadNotifications: LoadNotificationsUseCase(_store),
    isListOpen: () => false,
    onTap: (_) {},
    child: AppScaffold(
      navBar: AppAppBar.back(
        title: 'N.8 Push banner',
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          vertical: AppSpacing.screenMargin,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton.primary(
              label: 'Send a push',
              icon: AppIcons.bellRing,
              onPressed: () => _push.send(_english),
            ),
            SizedBox(height: AppSpacing.s12),
            AppButton.outline(
              label: 'Send a long Arabic push',
              icon: AppIcons.bellRing,
              onPressed: () => _push.send(_arabic),
            ),
          ],
        ),
      ),
    ),
  );
}
