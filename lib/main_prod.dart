import 'package:apply_uni_app/app/bootstrap.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';

/// Entry point of the prod flavor; run with `env/prod.json` defines.
Future<void> main() =>
    bootstrap(() => Env.fromEnvironment(expected: Flavor.prod));
