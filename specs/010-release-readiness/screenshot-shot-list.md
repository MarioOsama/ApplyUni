# iOS screenshot shot list (spec 010, T055, T072, T073)

**Updated 2026-12-18 (Maro, Apple first).** The iOS screenshots are no longer taken by the iOS tester
on a Mac. A manual GitHub workflow, `.github/workflows/store-screenshots.yml`, takes them on GitHub's
macOS runners with Flutter's `integration_test` package (research R29, audit A-169, A-100). This file
is the shot list that workflow follows, and the checklist Maro and Claude use to review its result.

Fourteen plain screenshots per language of the real ApplyUni 2.0.0 app: seven screens at two sizes,
each in English and Arabic (28 files in all). Spec 010 FR-034, FR-035; research R14, R28, R29. The
Android set is taken separately by Claude on an emulator with the same list.

## Who does what

| Step | Who |
|---|---|
| Write and maintain the workflow and the test (T072) | Claude |
| Run the workflow (Actions, Store screenshots, "Run workflow") | Claude or Maro |
| Review the pictures for personal data, language and size (T073) | Maro, with Claude's masked checks |
| Commit the approved pictures into `fastlane/screenshots/` | Claude, after Maro's approval |
| Delete the screenshot account, its GitHub secrets and its local credential file (T074) | Claude, after Maro approves |

## The two sizes

Apple needs one set per device size the app supports. The app runs on iPhone and iPad (R28), so:

| Simulator | Screen size in pixels | App Store size name |
|---|---|---|
| iPhone 17 Pro Max | **1320 × 2868** | iPhone 6.9-inch |
| iPad Pro 13-inch | **2064 × 2752** | iPad 13-inch |

The iPhone 6.3-inch size (1206 × 2622) is **no longer needed**: App Store Connect scales the 6.9-inch
set down. Portrait only, both devices. The iPad shows the phone layout full screen (no tablet layout).

## Where the pictures come from

- The workflow builds the **dev flavor** against the **dev server**, never prod. It signs in as a
  throwaway dev student, "ApplyUni Review", created for this (Maro approved the dev write budget on
  2026-12-18: 1 account, 1 application, 2 specimen uploads, 2 to 3 saved programmes; used the same day:
  1 account, 2 specimen uploads, 3 saved, 1 application).
- The account's credentials (and the dev server's address) live only in GitHub secrets
  (`SHOTS_DEV_*`) and in a mode-600 local file outside the repo. They are never written in a file of
  the repo, a log or a chat. The repository is public, so the workflow's log is public: nothing the
  app shows is printed.
- The workflow never commits, never uploads to Apple and never sends an application. Its only
  output is one artifact of PNG files.
- The status bar shows 9:41, a full battery and full bars where the simulator provides it.
- The account holds specimen data only: a fake passport and a sample attachment, one application and
  at least two saved programmes. If something is missing the run says so in its log (the run never
  writes to the account).

## The shots

Each is taken in English first, then in Arabic, on both devices. The screen is the whole app screen,
with the tab bar where the screen has one, nothing selected or typed, no keyboard, no dialog or
snackbar, no debug banner.

| # | Name | What to show |
|---|---|---|
| 01 | `explore` | The Explore tab, top of the screen, with the list loaded (no shimmer, no spinner). |
| 02 | `programme` | The details of programme 931 (Bachelor of Electrical and Electronics Engineering with Honours, UCSI University), scrolled to the top. |
| 03 | `apply` | On programme 931, tap Apply and show **Pick universities** with its universities ticked (UCSI University and Universiti Teknologi PETRONAS). Stops before sending. **Never sends.** |
| 04 | `saved` | The Saved tab with at least two programmes saved. The same scene in both languages. |
| 05 | `applications` | The Applications tab, showing the account's application. |
| 06 | `documents` | My documents (a row on the Profile tab), with the specimen passport and attachment listed. |
| 07 | `profile` | The Profile tab at the top, with the profile card. The test covers the account's email with a box of the card's own colour before the picture (the app is unchanged); it fails if it cannot find exactly one email on the card. |

The scenes are the same in both languages: same programme, same universities, same document rows.

Shots 02 and 03 use programme 931 because every university that offers it has an English name; many
catalogue universities have Arabic names, which must not show in the English pictures (Maro,
2026-12-18). The test fails if Pick universities lists fewer than two universities, or, in English, a
name with Arabic letters.

## File names and folders

The workflow's artifact has, for each language:

```
fastlane/screenshots/en-GB/iPhone69_01_explore.png
fastlane/screenshots/en-GB/iPad13_01_explore.png
fastlane/screenshots/en-GB/iPhone69_02_programme.png
...
fastlane/screenshots/ar-SA/iPad13_07_profile.png
```

- `en-GB` for the English shots, `ar-SA` for the Arabic ones.
- `iPhone69_` for the iPhone 17 Pro Max (1320 × 2868), `iPad13_` for the iPad Pro 13-inch
  (2064 × 2752). Both sizes sit in the same folder. The App Store upload tool (fastlane deliver) tells
  the size from the picture's pixels, so the prefix is for people. Numbering `01` to `07` keeps the
  order the same on each device.
- Lower-case after the prefix, no spaces, `.png` only.
- Total per language: 7 shots × 2 devices = 14 files; 28 in all.

## Checks before Maro approves them

Do these on every file (the workflow already refuses a wrong size or an alpha channel):

- [ ] **No personal data**: no real name, email, phone number, passport or document picture, anywhere.
  The account's name and its specimen data are fine. The Profile shot must have the email covered.
  Read the Profile and My documents shots through a masked check, never a screenshot pasted into a
  chat.
- [ ] **No debug banner** in the top corner, and no keyboard, dialog or snackbar.
- [ ] **Status bar** clean (9:41, full battery), where the simulator picture has one.
- [ ] **Language is right**: the English folder has only English screens, the Arabic folder only Arabic
  (right-to-left), and nothing is cut off.
- [ ] **Exact pixel size**: `sips -g pixelWidth -g pixelHeight <file>` says 1320 × 2868 (`iPhone69_`) or
  2064 × 2752 (`iPad13_`).
- [ ] **PNG without alpha**: `sips -g hasAlpha <file>` says `hasAlpha: no`.
- [ ] 14 files per language folder, none extra.
- [ ] Nothing on a screen reads as a real university's private data: these are the dev catalogue's
  public names and logos only (Abeer confirms the rights in writing, A-114).

## Specimen files

My documents must show only specimen files (a fake passport and a sample attachment), never a real
person's document. If the account holds anything real, stop and tell Maro before approving.

## After Maro approves

1. Claude commits the files into `fastlane/screenshots/{en-GB,ar-SA}/`, where
   `tool/check_store_metadata.dart --strict` (or `--strict --testflight`) checks sizes and alpha, and
   the release run uploads them.
2. Claude deletes the account "ApplyUni Review" through the app's own account deletion, deletes the
   `SHOTS_DEV_*` GitHub secrets and shreds the local credential file (T074), and records the date in
   the audit (A-169).
3. If the app's screens change before release, the workflow is run again with a new account (a new
   budget from Maro first).
