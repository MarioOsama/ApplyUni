import 'package:apply_uni_app/features/settings/domain/repositories/app_version_reader.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// [AppVersionReader] over `package_info_plus` (spec 009, research R14).
class PackageInfoAppVersionReader implements AppVersionReader {
  /// Creates the reader. [load] replaces the platform call in tests.
  const PackageInfoAppVersionReader({
    Future<PackageInfo> Function() load = PackageInfo.fromPlatform,
  }) : _load = load;

  final Future<PackageInfo> Function() _load;

  @override
  Future<String> read() async {
    final info = await _load();
    final build = info.buildNumber;
    // A platform with no build number shows the version alone, not "1.0.0 ()".
    return build.isEmpty ? info.version : '${info.version} ($build)';
  }
}
