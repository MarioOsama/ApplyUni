import 'package:apply_uni_app/app/bootstrap.dart';
import 'package:apply_uni_app/app/dev/dev_routes_factory.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';

/// Entry point of the dev flavor; run with `env/dev.json` defines.
///
/// The only file outside `lib/app/dev/` that may import it (research R11):
/// it hands the dev routes to the router, which `main_prod.dart` never does.
Future<void> main() => bootstrap(
  () => Env.fromEnvironment(expected: Flavor.dev),
  dev: createDevRoutes(),
);
