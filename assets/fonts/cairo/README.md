# Cairo static fonts

Six static weights of Cairo, generated from the design's variable font. License: SIL Open Font
License 1.1, in `assets/licenses/cairo-OFL.txt`. The OFL declares no Reserved Font Name, so these
modified copies keep the name "Cairo". The reasons are in spec 002 `research.md`, R1.

## Source

`docs/design/assets/fonts/Cairo-Variable.ttf`: Cairo variable, Google Fonts v31, with axes
`wght` 200–1000 and `slnt` −11…11.

## Tools

fontTools 4.59.2 on Python 3.13. These are local tools, not project dependencies.

## Commands

Run from a scratch folder outside the repo. `<w>`/`<Name>` is one of 400/Regular, 500/Medium,
600/SemiBold, 700/Bold, 800/ExtraBold, 900/Black. `<ranges>` is the string below.

```bash
python -I -m fontTools.varLib.instancer docs/design/assets/fonts/Cairo-Variable.ttf \
  wght=<w> slnt=0 --update-name-table -o <tmp>/Cairo-<w>.ttf

python -I -m fontTools.subset <tmp>/Cairo-<w>.ttf --unicodes="<ranges>" \
  --layout-features='*' --name-IDs='*' --notdef-outline \
  --output-file=assets/fonts/cairo/Cairo-<Name>.ttf
```

- `--update-name-table` gives each weight its own name (for example `Cairo-Bold`) and sets
  `OS/2.usWeightClass`.
- `--layout-features='*'` keeps GSUB and GPOS, which Arabic shaping needs.

## Unicode ranges

The ranges are the union of the three `unicode-range` lists (Arabic, LatinExt, Latin) in
`docs/design/assets/fonts/fonts.css`. Whitespace was stripped and duplicates were removed
(U+0304, U+0308 and U+0329 appear in two lists). This is the exact string passed:

```
U+0600-06FF,U+0750-077F,U+0870-0891,U+0897-08E1,U+08E3-08FF,U+200C-200E,U+2010-2011,U+204F,U+2E41,U+FB50-FDFF,U+FE70-FE74,U+FE76-FEFC,U+102E0-102FB,U+10E60-10E7E,U+10EC2-10EC7,U+10EC9-10EEE,U+10EF0-10EFF,U+1EE00-1EE03,U+1EE05-1EE1F,U+1EE21-1EE22,U+1EE24,U+1EE27,U+1EE29-1EE32,U+1EE34-1EE37,U+1EE39,U+1EE3B,U+1EE42,U+1EE47,U+1EE49,U+1EE4B,U+1EE4D-1EE4F,U+1EE51-1EE52,U+1EE54,U+1EE57,U+1EE59,U+1EE5B,U+1EE5D,U+1EE5F,U+1EE61-1EE62,U+1EE64,U+1EE67-1EE6A,U+1EE6C-1EE72,U+1EE74-1EE77,U+1EE79-1EE7C,U+1EE7E,U+1EE80-1EE89,U+1EE8B-1EE9B,U+1EEA1-1EEA3,U+1EEA5-1EEA9,U+1EEAB-1EEBB,U+1EEF0-1EEF1,U+0100-02BA,U+02BD-02C5,U+02C7-02CC,U+02CE-02D7,U+02DD-02FF,U+0304,U+0308,U+0329,U+1D00-1DBF,U+1E00-1E9F,U+1EF2-1EFF,U+2020,U+20A0-20AB,U+20AD-20C4,U+2113,U+2C60-2C7F,U+A720-A7FF,U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+2000-206F,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD
```

The ranges are wider than the font itself, and each output maps 659 code points. The source font
has no glyphs for the bidi controls U+200C–U+200F or the isolates U+2066–U+2069. The text shaper
handles those as default-ignorable characters, per R8 in spec 002 `research.md`.

## Checks

Every output passes these checks:

- `OS/2.usWeightClass` matches its weight.
- There is no `fvar` table, so the font is fully static.
- GSUB and GPOS are present.
- The cmap has U+0627, U+0660, U+00B7, U+2019 and U+2013.

## Outputs

SHA-256 values are lowercase hex.

| File                  | Weight | Bytes  | SHA-256                                                            |
| --------------------- | ------ | ------ | ------------------------------------------------------------------ |
| `Cairo-Regular.ttf`   | 400    | 84,012 | `7f510efdc49ba1ebce5522ef9439d93442fb42bbec2fab317b3202c30871937d` |
| `Cairo-Medium.ttf`    | 500    | 84,156 | `86326eeb12ff0d7e35baac3d4ef3ff4979fc5de1d2bf0c4e7977d0af7ce6092a` |
| `Cairo-SemiBold.ttf`  | 600    | 84,196 | `0340c5039fd03c57f5adf962d6304c48bac557bbb8c68ec721bb75dab57c4c54` |
| `Cairo-Bold.ttf`      | 700    | 84,080 | `264d82869c8db2a16edb37f8f8a5d4faa06b8d8f4106bbd1eb7cbff8f51ee3eb` |
| `Cairo-ExtraBold.ttf` | 800    | 84,148 | `400d11fc9496fa5b9890a2e366f5e341d8d8f183f550710765c5f3a9cf53a582` |
| `Cairo-Black.ttf`     | 900    | 84,120 | `2913da32038866ab75ace3bc025529d83f180b846c5baad732f38717787b88ab` |

Total: 504,712 bytes.

fontTools writes the build time into `head.modified`. A re-run therefore produces different
hashes, even though everything else in the files is identical. Set `SOURCE_DATE_EPOCH` for
byte-identical builds.
