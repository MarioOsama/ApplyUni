import 'package:flutter/widgets.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'gallery_state.freezed.dart';

/// What the dev gallery shows its specimens in, held by `GalleryCubit`.
///
/// It is the gallery's own state: it never reaches the app-wide
/// `LocaleCubit`, so reviewing Arabic here does not change the app.
@freezed
abstract class GalleryState with _$GalleryState {
  /// Creates a [GalleryState]; English at the default text scale.
  const factory GalleryState({
    @Default(Locale('en')) Locale locale,
    @Default(GalleryState.normalScale) double textScale,
  }) = _GalleryState;

  const GalleryState._();

  /// The default text scale.
  static const double normalScale = 1;

  /// The largest text scale the app supports (CLAUDE.md §8).
  static const double largeScale = 1.3;

  /// Whether the gallery is showing Arabic.
  bool get isArabic => locale.languageCode == 'ar';

  /// Whether the gallery is at the large text scale.
  bool get isLargeScale => textScale == largeScale;
}
