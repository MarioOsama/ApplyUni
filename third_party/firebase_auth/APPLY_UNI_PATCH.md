# Patched copy of firebase_auth 7.0.1

This folder is `firebase_auth` 7.0.1 from pub.dev (BSD-3-Clause, see `LICENSE`), used through
`dependency_overrides` in the app's `pubspec.yaml`. Its `example/` and `test/` folders were left out.

## The one change

`ios/firebase_auth/Sources/firebase_auth/FLTFirebaseAuthPlugin.swift` no longer has:

```swift
#if os(iOS)
  extension FLTFirebaseAuthPlugin: FlutterSceneLifeCycleDelegate {}
#endif
```

`FlutterSceneLifeCycleDelegate` exists only from Flutter 3.38, and the app is pinned to Flutter 3.35.5
(CLAUDE.md §3). With the line, the iOS build fails ("Cannot find type 'FlutterSceneLifeCycleDelegate'
in scope", PR #10's CI, 2026-12-12). On Flutter 3.35 the conformance has no effect: the engine has no
scene life-cycle to call. Every release from 6.3.0 to 7.0.1 has the line, and 7.1.0 needs Flutter 3.44.
`firebase_messaging` 17.0.1 guards the same protocol with `__has_include`, so it needs no patch.

Approved by Maro on 2026-12-12 (spec 009, plan.md Complexity Tracking).

## When to remove it

When the Flutter pin reaches 3.38 or later: delete this folder and the `dependency_overrides` entry,
and take `firebase_auth` from pub.dev again. To update the copy meanwhile, replace the folder with the
new release and remove the same line again.
