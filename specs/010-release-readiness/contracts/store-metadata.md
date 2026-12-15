# Contract: store metadata in the repo

The pipeline uploads exactly these files (FR-032). Limits checked by `tool/check_store_metadata.dart`
(research R1; re-checked on the submission date).

## App Store (`fastlane/metadata/`, locales `en-US`, `ar-SA`)

| File | Limit / rule |
|---|---|
| `<locale>/name.txt` | 2–30 characters; "ApplyUni" + descriptor |
| `<locale>/subtitle.txt` | ≤ 30 characters |
| `<locale>/keywords.txt` | ≤ **100 bytes** UTF-8, comma-separated, no spaces after commas, no app name repeats |
| `<locale>/promotional_text.txt` | ≤ 170 characters |
| `<locale>/description.txt` | ≤ 4000 characters, plain text, describes only 1.0 (FR-031) |
| `<locale>/release_notes.txt` | ≤ 4000 characters |
| `<locale>/support_url.txt`, `marketing_url.txt`, `privacy_url.txt` | full `https://` URLs; checked to open (SC-008) |
| `copyright.txt` | "2026 Abeer Education" |
| `primary_category.txt` | `EDUCATION` |
| `review_information/{first_name,last_name,phone_number,email_address,notes}.txt` | phone in international format; notes in English |
| `review_information/{demo_user,demo_password}.txt` | **gitignored**, written from secrets in the job |

Screenshots: `fastlane/screenshots/<locale>/NN_<name>.png`, 1–10 per size; **1320 × 2868** and
**1206 × 2622**, PNG without alpha.

Not in files (entered by hand, recorded in `store-answers.md`): App Privacy, age rating, EU trader,
pricing (free) and availability (all territories), the app record itself.

## Google Play (`fastlane/metadata/android/`, locales `en-US`, `ar`)

| File | Limit / rule |
|---|---|
| `<locale>/title.txt` | ≤ 30 characters |
| `<locale>/short_description.txt` | ≤ 80 characters |
| `<locale>/full_description.txt` | ≤ 4000 characters |
| `<locale>/changelogs/<versionCode>.txt` or `default.txt` | ≤ 500 characters (unverified on Google's page; re-checked on the submission date) |
| `<locale>/images/icon.png` | 512 × 512, 32-bit PNG (`docs/design/release/app-icon/play/play-icon-512.png`) |
| `<locale>/images/featureGraphic.png` | 1024 × 500, no alpha (EN/AR graphics from the release artwork) |
| `<locale>/images/phoneScreenshots/NN_<name>.png` | 2–8, exactly 9:16 (captured at 1080 × 1920), each side 320–3840 px, no alpha |

Not in files (entered by hand): Data safety, content rating, target audience (16–17, 18+), ads (no),
government / financial / health (no), App access (demo credentials, English), deletion URL, category
(Education), contact details, countries (all).

## Content rules

- Both languages say the same things; Arabic is right to left and uses the app's own Arabic terms.
- No feature outside 1.0 (no application status, no agent features).
- No personal data; screenshots use the demo account's specimen data only.
- Approved by Maro before the first upload; any later change is approved again.
