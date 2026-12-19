import 'package:apply_uni_app/app/dev/gallery/gallery_state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Switches the dev gallery between English and Arabic and between the
/// default and the large text scale (US4 #2).
///
/// It never touches `LocaleCubit`: the gallery overrides the locale for
/// its own subtree only (see `GalleryFrame`).
class GalleryCubit extends Cubit<GalleryState> {
  /// Creates the cubit in English at text scale 1.0.
  GalleryCubit() : super(const GalleryState());

  /// Switches between English and Arabic.
  void toggleLocale() => emit(
    state.copyWith(
      locale: state.isArabic ? const Locale('en') : const Locale('ar'),
    ),
  );

  /// Switches between text scale 1.0 and 1.3.
  void toggleTextScale() => emit(
    state.copyWith(
      textScale: state.isLargeScale
          ? GalleryState.normalScale
          : GalleryState.largeScale,
    ),
  );
}
