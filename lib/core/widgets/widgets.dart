/// The design-system components, in one import (spec 002, T045).
///
/// Features import this barrel and the theme accessors (`core/theme/`)
/// only, never a component file directly, so the public surface is the one
/// in `contracts/design-system.md`. Shared building blocks in `src/` are
/// implementation details and are never exported (contract rule 8).
/// `widgets_barrel_test.dart` fails if a public file here is left out.
library;

export 'package:apply_uni_app/core/widgets/app_account_prompt_sheet.dart';
export 'package:apply_uni_app/core/widgets/app_action_bar.dart';
export 'package:apply_uni_app/core/widgets/app_app_bar.dart';
export 'package:apply_uni_app/core/widgets/app_banner.dart';
export 'package:apply_uni_app/core/widgets/app_bare_icon_button.dart';
export 'package:apply_uni_app/core/widgets/app_button.dart';
export 'package:apply_uni_app/core/widgets/app_card.dart';
export 'package:apply_uni_app/core/widgets/app_checkbox_row.dart';
export 'package:apply_uni_app/core/widgets/app_checklist.dart';
export 'package:apply_uni_app/core/widgets/app_chip.dart';
export 'package:apply_uni_app/core/widgets/app_confirm_sheet.dart';
export 'package:apply_uni_app/core/widgets/app_country_code_sheet.dart';
export 'package:apply_uni_app/core/widgets/app_country_sheet_status.dart';
export 'package:apply_uni_app/core/widgets/app_dropdown_button.dart';
export 'package:apply_uni_app/core/widgets/app_empty_state.dart';
export 'package:apply_uni_app/core/widgets/app_error_state.dart';
export 'package:apply_uni_app/core/widgets/app_field_tile.dart';
export 'package:apply_uni_app/core/widgets/app_file_row.dart';
export 'package:apply_uni_app/core/widgets/app_hero_status_band.dart';
export 'package:apply_uni_app/core/widgets/app_icon_button.dart';
export 'package:apply_uni_app/core/widgets/app_initials_avatar.dart';
export 'package:apply_uni_app/core/widgets/app_language_pill.dart';
export 'package:apply_uni_app/core/widgets/app_list_card.dart';
export 'package:apply_uni_app/core/widgets/app_list_card_row.dart';
// Also re-exports app_list_row_parts.dart (AppRowLeading, AppRowTrailing).
export 'package:apply_uni_app/core/widgets/app_list_row.dart';
export 'package:apply_uni_app/core/widgets/app_logo_tile.dart';
export 'package:apply_uni_app/core/widgets/app_notification_row.dart';
export 'package:apply_uni_app/core/widgets/app_offline_state.dart';
export 'package:apply_uni_app/core/widgets/app_option_card_sheet.dart';
export 'package:apply_uni_app/core/widgets/app_otp_field.dart';
export 'package:apply_uni_app/core/widgets/app_password_field.dart';
export 'package:apply_uni_app/core/widgets/app_phone_field.dart';
export 'package:apply_uni_app/core/widgets/app_picker_sheet.dart';
export 'package:apply_uni_app/core/widgets/app_progress_segments.dart';
export 'package:apply_uni_app/core/widgets/app_provider_button.dart';
export 'package:apply_uni_app/core/widgets/app_provider_link_logos.dart';
export 'package:apply_uni_app/core/widgets/app_provider_pill.dart';
export 'package:apply_uni_app/core/widgets/app_push_banner.dart';
export 'package:apply_uni_app/core/widgets/app_scaffold.dart';
export 'package:apply_uni_app/core/widgets/app_search_field.dart';
export 'package:apply_uni_app/core/widgets/app_select_field.dart';
export 'package:apply_uni_app/core/widgets/app_sheet_handle.dart';
export 'package:apply_uni_app/core/widgets/app_shell_scaffold.dart';
export 'package:apply_uni_app/core/widgets/app_shimmer.dart';
export 'package:apply_uni_app/core/widgets/app_skeleton_card.dart';
export 'package:apply_uni_app/core/widgets/app_snackbar.dart';
export 'package:apply_uni_app/core/widgets/app_stat_tile.dart';
export 'package:apply_uni_app/core/widgets/app_status_chip.dart';
export 'package:apply_uni_app/core/widgets/app_step_header.dart';
export 'package:apply_uni_app/core/widgets/app_switch_row.dart';
export 'package:apply_uni_app/core/widgets/app_tab_bar.dart';
export 'package:apply_uni_app/core/widgets/app_text_field.dart';
export 'package:apply_uni_app/core/widgets/app_text_link.dart';
export 'package:apply_uni_app/core/widgets/app_tracker_step.dart';
export 'package:apply_uni_app/core/widgets/app_tracker_timeline.dart';
export 'package:apply_uni_app/core/widgets/app_university_card.dart';
export 'package:apply_uni_app/core/widgets/app_university_header.dart';
export 'package:apply_uni_app/core/widgets/native_crash_button.dart';
export 'package:apply_uni_app/core/widgets/offline_banner.dart';
export 'package:apply_uni_app/core/widgets/pick_country_code.dart';
export 'package:apply_uni_app/core/widgets/success_bubble.dart';
export 'package:apply_uni_app/core/widgets/test_error_button.dart';
