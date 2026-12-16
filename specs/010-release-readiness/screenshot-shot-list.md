# iOS screenshot shot list (spec 010, T055)

For the iOS tester at Abeer (a Mac with Xcode). Fourteen plain screenshots per language of the real
ApplyUni 1.0 app: seven screens at two iPhone sizes, each in English and Arabic. Spec 010 FR-034,
FR-035; research R14. The Android set is taken separately by Claude on an emulator with the same list.

## What you need

- A Mac with Xcode (with the iOS 26 simulator runtime) and the Flutter version pinned in `.fvmrc`
  (`fvm install`, or a global Flutter with exactly that version).
- The repository, on the release-candidate commit Maro names (not `dev`).
- `env/prod.json`: Maro sends it to you privately. It is not in the repository, never commit it, never
  post it anywhere.
- The credentials of the main demo account: Maro sends them privately. Never type them where they could
  end up in a screenshot (the sign-in screen is not on the list), and never write them in a file or a
  chat.

## 1. Simulators

Create two simulators in Xcode (Window > Devices and Simulators) or with `xcrun simctl`:

| Simulator | Screen size in pixels | App Store size name |
|---|---|---|
| iPhone 17 Pro Max | **1320 × 2868** | 6.9-inch |
| iPhone 17 | **1206 × 2622** | 6.3-inch (App Store Connect asks for 6.3-inch iPhone screenshots at this size) |

Use the default portrait orientation. Do the whole list on one simulator, then the other.

Find the simulator's id once: `xcrun simctl list devices available | grep "iPhone 17"`. Below, `<udid>`
is that id. Boot it (`xcrun simctl boot <udid>`, then open Simulator).

## 2. Clean status bar

Run this after the simulator is booted and before the first screenshot. It shows 9:41, a full battery,
four cellular bars and three Wi-Fi bars:

```
xcrun simctl status_bar <udid> override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
```

It stays until the simulator is shut down or you run `xcrun simctl status_bar <udid> clear`. After a
reboot, run it again. Look at the top of the first screenshot to confirm.

## 3. Build and run the prod flavor

From the repository root:

```
fvm flutter pub get
fvm flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json -d <udid>
```

Use a plain run (debug mode is fine for pictures); then make sure the red **DEBUG banner is not
visible**. If it shows, use `fvm flutter run --release ...` (or `--profile`) with the same flags
instead. This is the prod app against Abeer's real server: use only the demo account, only look and
open things. Do not send an application, upload a file, delete anything or change the profile unless
this list says so.

## 4. Sign in and set up

1. Sign in with the main demo account (credentials from Maro). Do not screenshot this screen.
2. The demo account holds specimen documents and one application. If it does not, stop and tell Maro.
3. Start in English. The Language row is on the Profile tab, under Preferences.

## 5. The shots

Take each one in English first, then switch the language to Arabic (Language row, Profile tab, under
Preferences; then go back to the Explore tab) and take them again. Take the Arabic set in the same order. The
screen must be the whole app screen, with the tab bar where the screen has one, nothing selected or
typed, no keyboard, no dialog or snackbar.

| # | Name | What to show |
|---|---|---|
| 01 | `explore` | The Explore tab, top of the screen, with the list loaded (no shimmer, no spinner). |
| 02 | `programme` | A programme's details: tap any programme in Explore. Pick one with a university logo and a full description. Scroll to the top. |
| 03 | `apply` | The apply flow: on a programme tap Apply and show **Pick universities** with two or three universities ticked, or the **Review** step. Stop before sending. **Never tap Send.** |
| 04 | `saved` | The Saved tab with at least two programmes saved. Compare is also fine (select 2 or 3 programmes). Use whichever looks fuller; use the same one in both languages. If the Saved list is empty, save two programmes first (this writes to the demo account, which is allowed). |
| 05 | `applications` | The Applications tab, showing the demo account's application. |
| 06 | `documents` | My documents (a row on the Profile tab), with the specimen passport and attachment listed. Specimen files only (see below). |
| 07 | `notifications` | The notifications list, from the bell on a main screen. It needs at least one notification. If it is empty, tell Maro. |

The scenes should be the same in both languages: same programme, same universities, same document
rows.

## 6. Take the screenshots

With the screen ready, on a booted simulator:

```
xcrun simctl io <udid> screenshot --type=png ~/Desktop/shots/01_explore_6.9.png
```

or Simulator > File > Save Screen (it saves to the Desktop, as a PNG with the simulator's pixel size).

## 7. File names and folders

Final layout, exactly (`NN` is the shot number, the last part is the size):

```
fastlane/screenshots/en-US/01_explore_6.9.png
fastlane/screenshots/en-US/01_explore_6.3.png
fastlane/screenshots/en-US/02_programme_6.9.png
...
fastlane/screenshots/ar-SA/07_notifications_6.3.png
```

- `en-US` for the English shots, `ar-SA` for the Arabic ones.
- `_6.9` for the iPhone 17 Pro Max (1320 × 2868), `_6.3` for the iPhone 17 (1206 × 2622).
- Both sizes sit in the same folder. The App Store upload tool (fastlane deliver) sorts the files by name
  and tells the size by the picture's pixels, so the name suffix is only for you. Numbering `01` to `07`
  keeps the order the same in each size.
- Lower-case, no spaces, `.png` only.
- Total per language: 7 shots × 2 sizes = 14 files.

## 8. Checks before you hand them over

Do these on every file:

- [ ] **No personal data**: no real name, email, phone number, passport or document picture, anywhere.
  The demo account's name and its specimen data are fine. If a real person's name or a real passport
  appears, retake it. Check the notifications and My documents shots with extra care.
- [ ] **No debug banner** in the top corner, and no keyboard, dialog or snackbar.
- [ ] **Status bar override** applied: 9:41, full battery, 4 cellular bars, 3 Wi-Fi bars.
- [ ] **Language is right**: the English folder has only English screens, the Arabic folder only Arabic
  (right-to-left).
- [ ] **Exact pixel size**: `sips -g pixelWidth -g pixelHeight <file>` must say 1320 × 2868 (`_6.9`)
  or 1206 × 2622 (`_6.3`).
- [ ] **PNG without alpha**: `sips -g hasAlpha <file>` must say `hasAlpha: no`. Simulator screenshots
  usually have no alpha; if one does, remove it with
  `sips -s format jpeg <file> --out /tmp/x.jpg && sips -s format png /tmp/x.jpg --out <file>`
  (a JPEG round trip drops the alpha channel without changing the size), or export again from Preview
  with the alpha box off. Then check again.
- [ ] 14 files per language folder, none extra.

## 9. Specimen files

My documents must show only specimen files (a fake passport and a sample attachment that Abeer made
for this), never a real person's document. If the demo account has anything real in it, stop and tell
Maro before taking the shot.

## 10. Sending them to Maro

Put the two folders (`en-US` and `ar-SA`) in one zip named `applyuni-ios-screenshots.zip` and send it
to Maro privately (for example through Abeer's shared drive or the channel he names). Do not post them
in a public issue, pull request or chat. Maro checks them once more, then they are committed into
`fastlane/screenshots/{en-US,ar-SA}/`, where `tool/check_store_metadata.dart --strict` checks sizes and
alpha, and the release run uploads them.

Afterwards: shut the simulators down, run `xcrun simctl status_bar <udid> clear`, and delete your
copies of `env/prod.json` and of the demo credentials if you do not need them again.
