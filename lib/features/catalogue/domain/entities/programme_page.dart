import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:equatable/equatable.dart';

/// One page of programmes, 15 at most (spec 005, data-model §1).
class ProgrammePage extends Equatable {
  /// Creates a [ProgrammePage].
  const ProgrammePage({
    required this.items,
    required this.page,
    required this.lastPage,
    required this.total,
  });

  /// The programmes on this page, in catalogue order.
  final List<Programme> items;

  /// This page's number, from 1.
  final int page;

  /// The last page's number.
  final int lastPage;

  /// How many programmes match, on every page.
  final int total;

  /// Whether another page follows: `page < lastPage && items.isNotEmpty`.
  ///
  /// A page past the last answers 200 with no items, so an empty page ends
  /// the list too.
  bool get hasMore => page < lastPage && items.isNotEmpty;

  @override
  List<Object?> get props => [items, page, lastPage, total];
}
