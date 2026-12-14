import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_cubit.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Profile's "My documents" row (D.14, spec 007 US4, research R12): a
/// folder, the title, a line saying what is uploaded, and a chevron.
///
/// On its own it is a card of its own (D.14). With [inCard] it is the first
/// row of the Account card on the Profile tab (spec 009, PR.1), so it takes
/// the card's divider like an `AppListRow`.
///
/// It reads the [DocumentsSummaryCubit] above it and asks it to `load` once,
/// when the row first builds, so the shell can provide the cubit lazily. The
/// summary line shows only once the status is known; while it is being read,
/// and when the read failed, the row is just the title.
///
/// The design draws a highlight border round this row: that marks the new
/// element for review and is not part of the component.
class DocumentsEntryRow extends StatefulWidget implements AppListCardRow {
  /// Creates the row. [onOpen] opens My documents.
  ///
  /// [inCard] says it is placed in an `AppListCard` (which then draws the
  /// card); [divider] is set by that card.
  const DocumentsEntryRow({
    required this.onOpen,
    this.inCard = false,
    this.divider = false,
    super.key,
  });

  /// Called when the row is tapped.
  final VoidCallback onOpen;

  /// Whether the row is a row of an `AppListCard` instead of a card itself.
  final bool inCard;

  /// Whether a hairline runs across the top of the row (set by the card).
  final bool divider;

  @override
  DocumentsEntryRow copyWith({bool? divider}) => DocumentsEntryRow(
    onOpen: onOpen,
    inCard: inCard,
    divider: divider ?? this.divider,
    key: key,
  );

  @override
  State<DocumentsEntryRow> createState() => _DocumentsEntryRowState();
}

class _DocumentsEntryRowState extends State<DocumentsEntryRow> {
  @override
  void initState() {
    super.initState();
    // The cubit shows the answer through its state, so nothing awaits it.
    unawaited(context.read<DocumentsSummaryCubit>().load());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = context.select(
      (DocumentsSummaryCubit cubit) => switch (cubit.state) {
        DocumentsSummaryKnown(:final status) => _summary(l10n, status),
        DocumentsSummaryUnknown() => null,
      },
    );

    // A screen reader reads the card as one button: the title, then the
    // summary. The row itself is announced as a plain item (list rows
    // are), so the button flag comes from here.
    final row = AppListRow(
      title: l10n.documentsTitle,
      subtitle: summary,
      leading: AppRowLeading.icon(
        widget.inCard ? AppIcons.folderOpen : AppIcons.folder,
      ),
      trailing: AppRowTrailing.chevron,
      divider: widget.divider,
      onTap: widget.onOpen,
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: widget.inCard ? row : AppListCard(rows: [row]),
      ),
    );
  }

  /// Which documents are there, by what is missing: R12's wording, with the
  /// attachments counted ("Passport · 3 attachments").
  String _summary(AppLocalizations l10n, DocumentsStatus status) {
    final missing = status.missing;
    final noPassport = missing.contains(DocumentType.passport);
    final noAttachment = missing.contains(DocumentType.attachment);
    return switch ((noPassport, noAttachment)) {
      (false, false) => l10n.documentsSummaryPassportAttachments(
        status.attachments.length,
      ),
      (true, false) => l10n.documentsSummaryNoPassport,
      (false, true) => l10n.documentsSummaryNoAttachment,
      (true, true) => l10n.documentsSummaryNone,
    };
  }
}
