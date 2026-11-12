import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:equatable/equatable.dart';

/// One programme in the comparison, with the logo of its university.
///
/// Data-model §4.1 lists plain `Programme`s, but the column header shows a
/// university logo and `Programme.university` carries only an id and a
/// name. The logo comes from the catalogue's university list, so it is
/// null when the programme is added from P.1 and filled when the
/// programme is looked up again (replace, or the page's refresh).
class ComparedProgramme extends Equatable {
  /// Creates a [ComparedProgramme].
  const ComparedProgramme({required this.programme, this.logoUrl});

  /// The programme as the catalogue sent it.
  final Programme programme;

  /// Its university's logo, or null when not known yet or not listed.
  final Uri? logoUrl;

  /// The catalogue id: the identity inside a comparison.
  int get id => programme.id;

  @override
  List<Object?> get props => [programme, logoUrl];
}
