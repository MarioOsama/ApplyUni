import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The gallery's "Search field" section: [AppSearchField] as spec 005 uses
/// it, the entry on Explore (U.1) and the live field on Universities
/// (U.4–U.6).
class SearchFieldSection extends StatefulWidget {
  /// Creates the section.
  const SearchFieldSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Search field';

  @override
  State<SearchFieldSection> createState() => _SearchFieldSectionState();
}

class _SearchFieldSectionState extends State<SearchFieldSection> {
  // The typed specimen starts with text, so the × shows without typing.
  final TextEditingController _typed = TextEditingController(text: 'apu');
  final TextEditingController _rtl = TextEditingController(text: 'جامعة');

  @override
  void dispose() {
    _typed.dispose();
    _rtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GallerySection(
      title: SearchFieldSection.sectionTitle,
      children: [
        GallerySpecimen(
          label: 'entry (U.1): one button that opens Universities',
          child: AppSearchField(hint: l10n.universitySearchHint, onTap: () {}),
        ),
        GallerySpecimen(
          label: 'live, empty (U.4)',
          child: AppSearchField(
            hint: l10n.universitySearchHint,
            clearLabel: l10n.searchClear,
            onChanged: (_) {},
          ),
        ),
        GallerySpecimen(
          label: 'live, typed (U.5): × clears; navy border with focus',
          child: AppSearchField(
            hint: l10n.universitySearchHint,
            clearLabel: l10n.searchClear,
            controller: _typed,
            onChanged: (_) {},
          ),
        ),
        GallerySpecimen(
          label: 'live, right to left',
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: AppSearchField(
              hint: l10n.universitySearchHint,
              clearLabel: l10n.searchClear,
              controller: _rtl,
              onChanged: (_) {},
            ),
          ),
        ),
      ],
    );
  }
}
