# Lucide icon font

`lucide.ttf` is Lucide's own icon-font build, copied unchanged from the npm package
`lucide-static`. Spec 002, research R3.

- Package: `lucide-static`
- Version: **0.469.0**
- Source: <https://registry.npmjs.org/lucide-static/-/lucide-static-0.469.0.tgz>
- File in the package: `package/font/lucide.ttf`
- License: ISC (`package/LICENSE`), bundled as `assets/licenses/lucide-ISC.txt`
- Codepoints: `package/font/lucide.css` (`.icon-<name>:before { content: "\eXXX"; }`)

## Integrity

| File | Size (bytes) | sha256 (base64) |
|---|---|---|
| `lucide-static-0.469.0.tgz` (tarball) | 4,931,081 | `xNfRGkxevV5tyyHFD3+2Wu2ppI6Xgn0etNdjj9HsaUs=` |
| `lucide.ttf` (this file) | 680,144 | `sv5mDjSQUZ+QlavL0+PxsN5M9+ETkHKyXur0ZI7o8HM=` |

The tarball also matches the npm registry's own metadata for `lucide-static@0.469.0`
(`dist.integrity` and `dist.shasum`):

- `dist.integrity`: `sha512-ravTgZodIVLO53rJyjIq0iuCRHs+kjd3dAfOcTbA41KCDfdy0Pt6Me8akkhda3jRpbIxjKe1PpYZOg2eQnI/lA==`
- `dist.shasum` (sha1): `edf4eb55476fa1b2ae1e1c1922152365dec66854`

Verified on 2026-10-25.

## Updating

Download the new tarball, check it against the registry's `dist.integrity`, extract
`package/font/lucide.ttf` and `package/LICENSE`, update the table above, and re-check every
codepoint in `AppIcons` against the new `lucide.css`.
