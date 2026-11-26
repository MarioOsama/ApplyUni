import 'package:flutter/foundation.dart';

/// What the list that pushed a document's preview tells it, passed as the
/// route's `extra` (spec 007 US6, US7).
///
/// Only a preview pushed from My documents has options: it knows whether the
/// slot's replacement is uploading. A preview opened cold, from a link, has
/// none, and so has neither Replace nor a trash button: the page cannot know
/// about uploads, and Replace answers the list under it, which a cold link
/// doesn't have.
@immutable
class DocumentPreviewOptions {
  /// Creates the options; [slotIdle] is false while a file is uploading to
  /// the slot.
  const DocumentPreviewOptions({required this.slotIdle});

  /// Whether no upload is running for the slot (a failed or cancelled one
  /// doesn't count). While one is, Replace is left out (the store would
  /// refuse a second file with no word to the student) and the trash is
  /// drawn disabled (a replacement is on its way).
  final bool slotIdle;

  @override
  bool operator ==(Object other) =>
      other is DocumentPreviewOptions && other.slotIdle == slotIdle;

  @override
  int get hashCode => slotIdle.hashCode;
}
