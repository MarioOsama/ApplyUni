import 'package:get_it/get_it.dart';

/// Registers the settings feature's dependencies in [sl] (spec 009).
///
/// Empty until its stories add their use cases and cubits; it exists so the
/// composition root already has the call in the right place. Like every
/// `registerXDependencies`, it takes the locator as a parameter so tests can
/// pass a fresh one.
void registerSettingsDependencies(GetIt sl) {}
