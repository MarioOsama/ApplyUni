import 'package:apply_uni_app/app/font_licenses.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The binding registers its own collector for the generated NOTICES file,
  // and LicenseRegistry keeps collectors across tests. Resetting on both
  // sides leaves only what registerFontLicenses adds.
  setUp(LicenseRegistry.reset);
  tearDown(LicenseRegistry.reset);

  /// The joined paragraph text of the one entry listed for [package].
  Future<String> licenseTextFor(String package) async {
    final entries = await LicenseRegistry.licenses
        .where((entry) => entry.packages.contains(package))
        .toList();
    expect(entries, hasLength(1), reason: 'one $package entry');
    return entries.single.paragraphs.map((p) => p.text).join('\n');
  }

  test('nothing is listed before the call', () async {
    expect(await LicenseRegistry.licenses.toList(), isEmpty);
  });

  test('lists the Cairo licence from its OFL file', () async {
    registerFontLicenses();

    final text = await licenseTextFor('Cairo');
    expect(text, contains('SIL Open Font License'));
    expect(text, contains('The Cairo Project Authors'));
  });

  test('lists the Lucide licence from its ISC file', () async {
    registerFontLicenses();

    final text = await licenseTextFor('Lucide');
    expect(text, contains('ISC License'));
    expect(text, contains('Lucide Contributors'));
  });

  test('lists the CLDR licence from its Unicode License v3 file', () async {
    registerFontLicenses();

    final text = await licenseTextFor('CLDR');
    expect(text, contains('UNICODE LICENSE V3'));
    expect(text, contains('Unicode, Inc.'));
  });

  test('adds exactly the Cairo, Lucide and CLDR entries', () async {
    registerFontLicenses();

    final packages = await LicenseRegistry.licenses
        .expand((entry) => entry.packages)
        .toList();
    expect(packages, ['Cairo', 'Lucide', 'CLDR']);
  });
}
