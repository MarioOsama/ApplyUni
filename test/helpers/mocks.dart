import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mocktail/mocktail.dart';

/// Mock of [SecureStorageService] for repositories and the auth layer.
class MockSecureStorageService extends Mock implements SecureStorageService {}

/// Mock of [PreferencesService] for repositories and bootstrap.
class MockPreferencesService extends Mock implements PreferencesService {}

/// Mock of [ConnectivityService] for the API layer and connectivity cubit.
class MockConnectivityService extends Mock implements ConnectivityService {}

/// Mock of [ErrorReporter] to verify what reaches crash reporting.
class MockErrorReporter extends Mock implements ErrorReporter {}

/// Mock of the `flutter_secure_storage` plugin.
class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

/// Mock of the `connectivity_plus` plugin.
class MockConnectivity extends Mock implements Connectivity {}

/// Mock of [AppLogger] to silence or verify logging.
class MockAppLogger extends Mock implements AppLogger {}
