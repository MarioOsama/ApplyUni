import 'dart:async';

import 'package:apply_uni_app/app/dev/apply/apply_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_samples.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_country.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/entities/past_application.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/apply_countries_repository.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/apply_repository.dart';
import 'package:fpdart/fpdart.dart';

/// An in-memory [ApplyRepository] for the Apply screens (spec 006, T079):
/// the send answers as [send] says and the student's past applications are
/// what [past] says. Nothing leaves the phone.
final class ApplyPreviewRepository implements ApplyRepository {
  /// Creates the stub.
  ApplyPreviewRepository({
    this.send = ApplyPreviewSend.ok,
    this.past = ApplyPreviewPast.none,
  });

  /// How the send answers.
  final ApplyPreviewSend send;

  /// What the list of past applications holds.
  final ApplyPreviewPast past;

  // A send that never ends, for AP.10.
  final Completer<Never> _never = Completer<Never>();

  @override
  Future<Either<Failure, ApplyOutcome>> submit(ApplyParams params) =>
      switch (send) {
        ApplyPreviewSend.ok => Future.value(
          Right(
            ApplicationSent(
              applicationId: 0,
              universityIds: [
                for (final item in params.items) item.universityId,
              ],
            ),
          ),
        ),
        ApplyPreviewSend.hang => _never.future,
        ApplyPreviewSend.failed => Future.value(
          const Left(Failure.server(statusCode: 500)),
        ),
        ApplyPreviewSend.gone => Future.value(const Right(UniversitiesGone())),
      };

  @override
  Future<Either<Failure, List<PastApplication>>> getPastApplications() async =>
      switch (past) {
        ApplyPreviewPast.none => const Right(<PastApplication>[]),
        ApplyPreviewPast.failed => const Left(Failure.server(statusCode: 500)),
        ApplyPreviewPast.applied => Right([
          PastApplication(
            id: 1,
            items: [
              for (final universityId in const [1, 3])
                PastApplicationItem(
                  programmeId: ApplyPreviewSamples.computerScienceAt(
                    universityId,
                  ).id,
                  programmeName: ApplyPreviewSamples.computerScience,
                  universityId: universityId,
                ),
            ],
          ),
        ]),
      };
}

/// An in-memory [ApplyCountriesRepository] for the Apply screens: answers
/// as [kind] says, with [ApplyPreviewSamples.serverCountries]. Nothing leaves
/// the phone.
final class ApplyPreviewCountriesRepository
    implements ApplyCountriesRepository {
  /// Creates the stub.
  ApplyPreviewCountriesRepository([this.kind = ApplyPreviewCountries.ok]);

  /// How the list answers.
  final ApplyPreviewCountries kind;

  // A read that never ends, for the sheet's loading state.
  final Completer<Never> _never = Completer<Never>();

  @override
  Future<Either<Failure, List<ApplyCountry>>> getCountries() => switch (kind) {
    ApplyPreviewCountries.ok => Future.value(
      const Right(ApplyPreviewSamples.serverCountries),
    ),
    ApplyPreviewCountries.loading => _never.future,
    ApplyPreviewCountries.failed => Future.value(
      const Left(Failure.server(statusCode: 500)),
    ),
    ApplyPreviewCountries.offline => Future.value(
      const Left(Failure.network()),
    ),
  };
}
