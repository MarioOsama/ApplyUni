import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_motion.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_target.dart';
import 'package:apply_uni_app/features/notifications/domain/notification_age.dart';
import 'package:apply_uni_app/features/notifications/presentation/notification_time_text.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// N.2: the notifications, newest first, under "New" (unread) and "Earlier"
/// (read) labels; a group with no rows draws no label.
///
/// Every row is the same bell icon with the info tone: the payload carries
/// no type to pick another icon from. Titles and texts are shown as the
/// server sent them, in their own direction. A row's time is worked out from
/// [now] each time the list is built; nothing ticks (research R4).
///
/// A row is unread, and tappable, unless the server says it is read or it is
/// in [readDuringVisit]: a row read in this visit keeps its place in its
/// group with the read look (FR-011). A read row has no tap: it sends
/// nothing (FR-010).
///
/// The row with [highlightId], the one a push opened, is outlined (N.3) and
/// scrolled into view once, when it first shows. The list builds its rows
/// lazily, so a row far down is not built yet: the list first jumps to where
/// the row should be, then settles on it.
///
/// It always scrolls, even when the rows fit, so a pull to refresh reaches
/// it.
class NotificationsList extends StatefulWidget {
  /// Creates the list from the two groups, which the cubit froze when the
  /// list loaded.
  const NotificationsList({
    required this.newItems,
    required this.earlierItems,
    required this.now,
    this.readDuringVisit = const {},
    this.highlightId,
    this.onTap,
    super.key,
  });

  /// The unread rows, newest first.
  final List<AppNotification> newItems;

  /// The read rows, newest first.
  final List<AppNotification> earlierItems;

  /// The current time, read once per build.
  final DateTime Function() now;

  /// Ids of the rows read in this visit: they show the read look.
  final Set<int> readDuringVisit;

  /// The row a push opened: outlined and scrolled into view; null for none.
  final int? highlightId;

  /// The student tapped the row with this id; null for no taps. An unread row
  /// can be tapped, and so can a read one that leads somewhere (an application
  /// status, spec 009 FR-059).
  final ValueChanged<int>? onTap;

  @override
  State<NotificationsList> createState() => _NotificationsListState();
}

class _NotificationsListState extends State<NotificationsList> {
  // How many times a far-away row is jumped towards before giving up: the
  // list's own estimate of its length improves with each jump.
  static const int _maxJumps = 4;

  final ScrollController _scroll = ScrollController();
  final GlobalKey _highlightKey = GlobalKey();

  // The highlighted id already scrolled to, so a rebuild (a read mark, a
  // pull) doesn't pull the list back under the student's finger.
  int? _revealed;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final current = widget.now();
    final newItems = widget.newItems;
    final earlierItems = widget.earlierItems;
    final entries = <Widget>[
      if (newItems.isNotEmpty) ...[
        _GroupLabel(l10n.notificationsGroupNew),
        for (var i = 0; i < newItems.length; i++)
          _row(context, newItems[i], current, locale, first: i == 0),
      ],
      if (earlierItems.isNotEmpty) ...[
        _GroupLabel(l10n.notificationsGroupEarlier),
        for (var i = 0; i < earlierItems.length; i++)
          _row(context, earlierItems[i], current, locale, first: i == 0),
      ],
    ];
    _scheduleReveal(entries);
    return ListView.builder(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.only(
        top: AppSpacing.s4,
        bottom: AppSpacing.sectionGap,
      ),
      itemCount: entries.length,
      itemBuilder: (_, index) => entries[index],
    );
  }

  // The highlighted row's place among [entries], by the group labels and
  // rows built in order.
  void _scheduleReveal(List<Widget> entries) {
    final id = widget.highlightId;
    if (id == null) {
      _revealed = null;
      return;
    }
    if (id == _revealed) return;
    final index = entries.indexWhere((entry) => entry.key == _highlightKey);
    if (index < 0) return;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _reveal(id, index, entries.length, 0),
    );
  }

  // A row already fully on screen stays where it is. Any other goes to the
  // top edge: with the row's start flush, a row taller than the screen (a
  // long text at a large text scale) still begins in view, which an offset
  // that centres or quarters the row would not guarantee.
  void _bringIntoView(BuildContext target) {
    final box = target.findRenderObject();
    final viewport = box == null ? null : RenderAbstractViewport.maybeOf(box);
    if (box is RenderBox && viewport != null && _scroll.hasClients) {
      final position = _scroll.position;
      final top = viewport.getOffsetToReveal(box, 0).offset;
      final inView =
          top >= position.pixels &&
          top + box.size.height <= position.pixels + position.viewportDimension;
      if (inView) return;
    }
    final still = MediaQuery.disableAnimationsOf(context);
    unawaited(
      Scrollable.ensureVisible(
        target,
        duration: still ? Duration.zero : AppMotion.stateChange,
      ),
    );
  }

  void _reveal(int id, int index, int count, int jumps) {
    if (!mounted || widget.highlightId != id || id == _revealed) return;
    final target = _highlightKey.currentContext;
    if (target != null) {
      _revealed = id;
      _bringIntoView(target);
      return;
    }
    // Not built yet: it is off screen. Jump to where the average row height
    // puts it, then look again.
    if (jumps >= _maxJumps || !_scroll.hasClients) {
      // Gave up: the list is where it got to, and rebuilds leave it be.
      _revealed = id;
      return;
    }
    final position = _scroll.position;
    final rowHeight =
        (position.maxScrollExtent + position.viewportDimension) / count;
    _scroll.jumpTo(
      (rowHeight * index).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _reveal(id, index, count, jumps + 1),
    );
  }

  Widget _row(
    BuildContext context,
    AppNotification item,
    DateTime current,
    String locale, {
    required bool first,
  }) {
    final sentAt = item.sentAt;
    final unread = !item.isRead && !widget.readDuringVisit.contains(item.id);
    final onTap = widget.onTap;
    final highlighted = item.id == widget.highlightId;
    return Column(
      key: highlighted ? _highlightKey : ValueKey(item.id),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The frame's hairline between rows of one group: white between
        // the Blush ones, Line between the read ones.
        if (!first)
          SizedBox(
            height: AppStrokes.hairline,
            child: ColoredBox(
              color: unread ? AppColors.white : AppColors.line,
            ),
          ),
        AppNotificationRow(
          title: item.title,
          body: item.body,
          // No time when the server sent none.
          time: sentAt == null
              ? ''
              : formatNotificationTime(
                  ageOf(sentAt, current),
                  context.l10n,
                  locale,
                ),
          icon: AppIcons.bell,
          tone: AppNotificationTone.plain,
          unread: unread,
          highlighted: highlighted,
          onTap:
              (unread || item.target is! NoNotificationTarget) && onTap != null
              ? () => onTap(item.id)
              : null,
        ),
      ],
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.screenMargin,
        end: AppSpacing.screenMargin,
        top: AppSpacing.s14,
        bottom: AppSpacing.s6,
      ),
      child: Text(
        label,
        style: context.appText.label.copyWith(
          color: context.appColors.textSecondary,
        ),
      ),
    ),
  );
}
