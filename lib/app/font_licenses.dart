import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The licence text shipped for the bundled Cairo font (SIL OFL 1.1).
const _cairoLicenseAsset = 'assets/licenses/cairo-OFL.txt';

/// The licence text shipped for the bundled Lucide icons (ISC).
const _lucideLicenseAsset = 'assets/licenses/lucide-ISC.txt';

/// The licence text shipped for the bundled CLDR country names (Unicode
/// License v3), used by `assets/data/countries.json`.
const _cldrLicenseAsset = 'assets/licenses/cldr-unicode-3.0.txt';

/// Adds the licences of the bundled Cairo font, Lucide icons (spec 002,
/// FR-011) and CLDR country names (spec 003, research R8) to the app's
/// licences.
///
/// Bundled assets, unlike pub packages, are not picked up by Flutter's
/// generated licence list, so the OFL, ISC and Unicode terms are attached
/// here. The name predates the CLDR entry; it stays so `bootstrap` is
/// unchanged.
///
/// The files are read only when something asks for
/// [LicenseRegistry.licenses] (the licence page), never at startup.
///
/// Call it exactly once per process, from `bootstrap`:
/// [LicenseRegistry] keeps every collector it is given, so a second call
/// would list each licence twice.
void registerFontLicenses() {
  LicenseRegistry.addLicense(_fontLicenses);
}

Stream<LicenseEntry> _fontLicenses() async* {
  yield LicenseEntryWithLineBreaks(
    const ['Cairo'],
    await rootBundle.loadString(_cairoLicenseAsset),
  );
  yield LicenseEntryWithLineBreaks(
    const ['Lucide'],
    await rootBundle.loadString(_lucideLicenseAsset),
  );
  yield LicenseEntryWithLineBreaks(
    const ['CLDR'],
    await rootBundle.loadString(_cldrLicenseAsset),
  );
}
