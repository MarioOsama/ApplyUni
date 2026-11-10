import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/pick_universities_heading.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:flutter/widgets.dart';

/// Pick universities while it finds the universities (token-drawn from
/// U.8): the programme's name, which is already known, over three card
/// placeholders. Screen readers hear "Finding the universities that offer
/// it" once.
class PickUniversitiesLoading extends StatelessWidget {
  /// Creates the placeholders under [subject]'s name.
  const PickUniversitiesLoading({this.subject, super.key});

  /// The selection's programme, or null when it isn't known.
  final Programme? subject;

  /// How many cards U.8 draws.
  static const int cards = 3;

  @override
  Widget build(BuildContext context) {
    final subject = this.subject;
    return ListView(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenMargin,
        vertical: AppSpacing.sectionGap,
      ),
      children: [
        if (subject != null) ...[
          PickUniversitiesHeading(programme: subject.name),
          SizedBox(height: AppSpacing.s16),
        ],
        Semantics(
          label: context.l10n.applyOfferingsLoading,
          liveRegion: true,
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < cards; i++) ...[
                  if (i > 0) SizedBox(height: AppSpacing.s12),
                  const AppSkeletonCard(),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
