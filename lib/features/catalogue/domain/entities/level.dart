import 'package:equatable/equatable.dart';

/// A study level, such as Diploma or Bachelor (spec 005, data-model §1;
/// the API calls them degrees).
///
/// Their order on screen comes from `LevelOrdering`, which depends on the
/// whole list, so it isn't a field here.
class Level extends Equatable {
  /// Creates a [Level].
  const Level({required this.id, required this.nameEn, this.nameAr});

  /// The catalogue id: what `?level=` carries.
  final int id;

  /// The English name, as sent.
  final String nameEn;

  /// The Arabic name, as sent; null → [nameEn].
  final String? nameAr;

  /// The Arabic name, or the English one when the catalogue has none.
  String get arabicName => nameAr ?? nameEn;

  @override
  List<Object?> get props => [id, nameEn, nameAr];
}

/// The `{id, name}` of a programme's level. The screens resolve it against
/// the [Level] list for the Arabic name.
class LevelRef extends Equatable {
  /// Creates a [LevelRef].
  const LevelRef({required this.id, required this.name});

  /// The level's catalogue id.
  final int id;

  /// The level's English name, as sent.
  final String name;

  @override
  List<Object?> get props => [id, name];
}
