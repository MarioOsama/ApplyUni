import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/core/utils/load_countries_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';

/// Small hand-made apply values for domain and presentation tests (spec
/// 006).
abstract final class ApplySamples {
  /// The app's country names for Review's Country row: a few countries, with
  /// both names each.
  static LoadCountriesUseCase loadCountries() => LoadCountriesUseCase(
    () async => CountryCatalog(const [
      CountryOption(iso: 'EG', dialCode: '20', nameEn: 'Egypt', nameAr: 'مصر'),
      CountryOption(
        iso: 'JO',
        dialCode: '962',
        nameEn: 'Jordan',
        nameAr: 'الأردن',
      ),
      CountryOption(
        iso: 'SA',
        dialCode: '966',
        nameEn: 'Saudi Arabia',
        nameAr: 'المملكة العربية السعودية',
      ),
    ]),
  );

  /// "Diploma in Accounting" (or [name]) at university [universityId].
  static Programme programme({
    int id = 29,
    int universityId = 1,
    String universityName = 'جامعة APU',
    String name = 'Diploma in Accounting',
    int levelId = 6,
    String? fee = '5800',
    int departmentId = 1,
  }) => Programme(
    id: id,
    name: name,
    university: UniversityRef(id: universityId, name: universityName),
    level: LevelRef(id: levelId, name: 'Diploma'),
    departmentId: departmentId,
    departmentName: 'ACCOUNTING, BANKING, FINANCE',
    fee: fee,
  );

  /// University [universityId] offering [programme] (by default its own
  /// "Diploma in Accounting").
  static Offering offering(
    int universityId, {
    Programme? programme,
    String? name,
    String? location = 'Malaysia',
    bool isListed = true,
  }) => Offering(
    universityId: universityId,
    universityName: name ?? 'University $universityId',
    location: location,
    isListed: isListed,
    programme:
        programme ??
        ApplySamples.programme(
          id: 100 + universityId,
          universityId: universityId,
          universityName: name ?? 'University $universityId',
        ),
  );

  /// A selection of "Diploma in Accounting" started at university 1, with
  /// [universityIds] picked.
  static Selection selection([List<int> universityIds = const [1]]) =>
      Selection(
        subject: programme(),
        startUniversityId: 1,
        universities: [
          for (final id in universityIds)
            id == 1 ? offering(1, programme: programme()) : offering(id),
        ],
      );
}
