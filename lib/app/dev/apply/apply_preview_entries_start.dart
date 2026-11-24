import 'package:apply_uni_app/app/dev/apply/apply_preview_entry.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_kinds.dart';

/// AP.1, AP.2, AP.5, AP.6 and G.3: where applying starts (spec 006, T079).
const List<ApplyPreviewEntry> applyStartEntries = [
  ApplyPreviewEntry(
    'AP.1 Programme, Apply',
    'P.1 with nothing selected; Apply opens Pick universities',
    screen: ApplyPreviewScreen.programme,
  ),
  ApplyPreviewEntry(
    'AP.1 Programme, already picked',
    'P.1 at APU, which is in the application (3 picked)',
    screen: ApplyPreviewScreen.programme,
    picked: 3,
  ),
  ApplyPreviewEntry(
    'AP.2 Switch programme, some kept',
    "Software Engineering at Taylor's: UCSI is removed",
    screen: ApplyPreviewScreen.programme,
    programmeId: 304,
    picked: 3,
    opening: ApplyPreviewOpening.apply,
  ),
  ApplyPreviewEntry(
    'AP.2 Switch programme, none kept',
    'The IT diploma at Sunway: all three removed',
    screen: ApplyPreviewScreen.programme,
    programmeId: 405,
    picked: 3,
    opening: ApplyPreviewOpening.apply,
  ),
  ApplyPreviewEntry(
    'AP.2 Switch programme, search fails',
    "The snackbar says the universities can't be found",
    screen: ApplyPreviewScreen.programme,
    programmeId: 304,
    picked: 3,
    offerings: ApplyPreviewOfferings.error,
    opening: ApplyPreviewOpening.apply,
  ),
  ApplyPreviewEntry(
    'AP.5 Selection bar, in application',
    'U.7 at APU: the bar and "In your application"',
    screen: ApplyPreviewScreen.university,
    picked: 3,
  ),
  ApplyPreviewEntry(
    'AP.5 Selection bar, other university',
    'U.7 at Monash: the bar only',
    screen: ApplyPreviewScreen.university,
    universityId: 6,
    picked: 3,
  ),
  ApplyPreviewEntry(
    'AP.6 Your application (3)',
    'The sheet over U.7: Change, remove, Add, Continue',
    screen: ApplyPreviewScreen.university,
    picked: 3,
    opening: ApplyPreviewOpening.sheet,
  ),
  ApplyPreviewEntry(
    'AP.6 Your application (5)',
    'Full: no "Add universities"',
    screen: ApplyPreviewScreen.university,
    picked: 5,
    opening: ApplyPreviewOpening.sheet,
  ),
  ApplyPreviewEntry(
    'AP.6 Your application (1)',
    'One university: removing it clears the application',
    screen: ApplyPreviewScreen.university,
    picked: 1,
    opening: ApplyPreviewOpening.sheet,
  ),
  ApplyPreviewEntry(
    'G.3 Sign in to apply',
    "A guest's Continue on the sheet, naming the programme",
    screen: ApplyPreviewScreen.university,
    picked: 3,
    guest: true,
    opening: ApplyPreviewOpening.continueApplying,
  ),
];
