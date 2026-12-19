import 'package:apply_uni_app/app/dev/gallery/gallery_samples.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The gallery's "Navigation bars" section.
class NavBarsSection extends StatelessWidget {
  /// Creates the section.
  const NavBarsSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Navigation bars';

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: sectionTitle,
      children: [
        for (final unread in const [true, false])
          GallerySpecimen(
            label: 'root, unread ${unread ? 'on' : 'off'}',
            child: _Bar(
              AppAppBar.root(
                title: 'Apply Uni',
                subtitle: 'Find your university',
                languageLabel: 'EN',
                hasUnread: unread,
                onLanguage: () {},
                onBell: () {},
              ),
            ),
          ),
        // Spec 005: U.1's search field inside the white header.
        GallerySpecimen(
          label: 'root, bottom slot',
          child: _Bar(
            AppAppBar.root(
              title: 'Find your programme',
              subtitle: 'Pick a field, then a level.',
              languageLabel: 'EN · ع',
              hasUnread: false,
              onLanguage: () {},
              onBell: () {},
              bottom: AppSearchField(
                hint: 'Search universities by name',
                onTap: () {},
              ),
            ),
          ),
        ),
        GallerySpecimen(
          label: 'large, bell with count 3',
          child: _Bar(
            AppAppBar.large(
              title: 'Applications',
              subtitle: 'Track every application',
              unreadCount: 3,
              onBell: () {},
            ),
          ),
        ),
        GallerySpecimen(
          label: 'large, count 99',
          child: _Bar(
            AppAppBar.large(title: 'Saved', unreadCount: 99, onBell: () {}),
          ),
        ),
        GallerySpecimen(
          label: 'large, count above 99',
          child: _Bar(
            AppAppBar.large(title: 'Saved', unreadCount: 100, onBell: () {}),
          ),
        ),
        GallerySpecimen(
          label: 'large, bell without count',
          child: _Bar(AppAppBar.large(title: 'Profile', onBell: () {})),
        ),
        const GallerySpecimen(
          label: 'large, no bell',
          child: _Bar(AppAppBar.large(title: 'Profile')),
        ),
        // Spec 006: F.2's header while picking programmes to compare.
        GallerySpecimen(
          label: 'large, action link',
          child: _Bar(
            AppAppBar.large(
              title: 'Saved',
              subtitle: '2 of 3 selected',
              actionLabel: 'Cancel',
              onAction: () {},
            ),
          ),
        ),
        const GallerySpecimen(
          label: 'large, action link disabled',
          tag: GalleryTag.derived,
          child: _Bar(
            AppAppBar.large(
              title: 'Saved',
              subtitle: '2 of 3 selected',
              actionLabel: 'Cancel',
            ),
          ),
        ),
        GallerySpecimen(
          label: 'back',
          child: _Bar(AppAppBar.back(title: 'Details', onBack: () {})),
        ),
        GallerySpecimen(
          label: 'back, trailing count',
          child: _Bar(
            AppAppBar.back(title: 'Programmes', trailing: '28', onBack: () {}),
          ),
        ),
        // Spec 005: U.4's search field inside the white header.
        GallerySpecimen(
          label: 'back, bottom slot',
          child: _Bar(
            AppAppBar.back(
              title: 'Universities',
              trailing: '28',
              onBack: () {},
              bottom: AppSearchField(
                hint: 'Search universities by name',
                onChanged: (_) {},
              ),
            ),
          ),
        ),
        // Spec 005: U.2's level chips, scrolling edge to edge.
        GallerySpecimen(
          label: 'back, full-width bottom (chips)',
          child: _Bar(
            AppAppBar.back(
              title: 'Accounting, banking & finance',
              onBack: () {},
              bottomFullWidth: true,
              bottom: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.screenMargin,
                ),
                child: Row(
                  children: [
                    for (final (i, level) in const [
                      'Diploma',
                      'Bachelor',
                      'Certificate',
                      'Foundation',
                      'Masters',
                    ].indexed) ...[
                      if (i > 0) SizedBox(width: AppSpacing.s8),
                      AppChip.sm(
                        label: level,
                        selected: i == 0,
                        onSelected: (_) {},
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        // Spec 005: P.2's university header (Maro 2026-11-08).
        GallerySpecimen(
          label: 'back, logo and subtitle (P.2)',
          child: _Bar(
            AppAppBar.back(
              title: 'Programmes',
              subtitle: '${GallerySamples.mixedScriptName} · 30 programmes',
              logo: const AppLogoTile.bar(image: null),
              onBack: () {},
            ),
          ),
        ),
        GallerySpecimen(
          label: 'back, long mixed-script title',
          child: _Bar(
            AppAppBar.back(
              title:
                  '${GallerySamples.mixedScriptName} '
                  '${GallerySamples.longEnglishLabel}',
              trailing: '12,345',
              onBack: () {},
            ),
          ),
        ),
        GallerySpecimen(
          label: 'modal, back',
          child: _Bar(AppAppBar.modal(title: 'Filters', onBack: () {})),
        ),
        GallerySpecimen(
          label: 'modal, back and action',
          child: _Bar(
            AppAppBar.modal(
              title: 'Filters',
              onBack: () {},
              actionLabel: 'Reset',
              onAction: () {},
            ),
          ),
        ),
        GallerySpecimen(
          label: 'modal, close',
          child: _Bar(
            AppAppBar.modal(title: 'Filters', close: true, onBack: () {}),
          ),
        ),
        GallerySpecimen(
          label: 'modal, close and action',
          child: _Bar(
            AppAppBar.modal(
              title: 'Filters',
              close: true,
              onBack: () {},
              actionLabel: 'Reset',
              onAction: () {},
            ),
          ),
        ),
        GallerySpecimen(
          label: 'hero, with photo',
          child: _Bar(
            AppAppBar.hero(
              photo: GallerySamples.logoImage,
              onBack: () {},
              onShare: () {},
              onSave: () {},
            ),
          ),
        ),
        GallerySpecimen(
          label: 'hero, no photo',
          child: _Bar(
            AppAppBar.hero(onBack: () {}, onShare: () {}, onSave: () {}),
          ),
        ),
        GallerySpecimen(
          label: 'hero, failed photo',
          child: _Bar(
            AppAppBar.hero(
              photo: GallerySamples.brokenImage,
              onBack: () {},
              onShare: () {},
              onSave: () {},
            ),
          ),
        ),
        // 003: the auth screens' top controls (A.2, A.3, A.5, A.10).
        GallerySpecimen(
          label: 'language pill (A.10)',
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppLanguagePill(label: 'العربية', onTap: () {}),
          ),
        ),
        GallerySpecimen(
          label: 'step header, back only (Sign in pushed)',
          child: _Bar(AppStepHeader(onBack: () {})),
        ),
        GallerySpecimen(
          label: 'step header, 2 / 3 (How it works)',
          child: _Bar(AppStepHeader(onBack: () {}, step: 2, total: 3)),
        ),
        GallerySpecimen(
          label: 'step header, 3 / 3 (Create account)',
          child: _Bar(AppStepHeader(onBack: () {}, step: 3, total: 3)),
        ),
        GallerySpecimen(
          label: 'step header, end label (Change password, 004)',
          child: _Bar(AppStepHeader(onBack: () {}, endLabel: 'Profile')),
        ),
        GallerySpecimen(
          label: 'step header, long end label',
          child: _Bar(
            AppStepHeader(
              onBack: () {},
              endLabel: GallerySamples.longArabicLabel,
            ),
          ),
        ),
      ],
    );
  }
}

/// Shows one bar as a specimen. The bars pad themselves by the status-bar
/// inset, so the inset is removed here to keep each specimen exactly the bar.
class _Bar extends StatelessWidget {
  const _Bar(this.bar);

  final Widget bar;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: bar,
    );
  }
}
