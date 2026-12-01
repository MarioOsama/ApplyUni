import 'dart:async';

import 'package:apply_uni_app/app/dev/applications/applications_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/applications/applications_preview_samples.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_details.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_lookup.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/domain/repositories/applications_repository.dart';
import 'package:fpdart/fpdart.dart';

/// An in-memory [ApplicationsRepository] for the Applications screens
/// (spec 007, T066): it answers as [reply] says, over
/// [ApplicationsPreviewSamples]. Nothing leaves the phone.
///
/// With [failRefresh], the first plain read succeeds and every read after
/// it asks "the server" and fails, as a pull to refresh would on MA.1.
final class ApplicationsPreviewRepository implements ApplicationsRepository {
  /// Creates the stub.
  ApplicationsPreviewRepository(this.reply, {this.failRefresh = false});

  /// How reads answer.
  final ApplicationsPreviewReply reply;

  /// Whether a refresh fails once the list has loaded.
  final bool failRefresh;

  // A read that never ends, for the placeholders.
  final Completer<Never> _never = Completer<Never>();

  @override
  Future<Either<Failure, List<ApplicationSummary>>> getApplications({
    bool refresh = false,
  }) {
    if (failRefresh && refresh) {
      return Future.value(const Left(Failure.server(statusCode: 500)));
    }
    return switch (reply) {
      ApplicationsPreviewReply.loading => _never.future,
      ApplicationsPreviewReply.failed => Future.value(
        const Left(Failure.server(statusCode: 500)),
      ),
      ApplicationsPreviewReply.empty => Future.value(
        const Right(<ApplicationSummary>[]),
      ),
      // `notFound` concerns one id, not the list.
      ApplicationsPreviewReply.ok ||
      ApplicationsPreviewReply.notFound => Future.value(
        Right(ApplicationsPreviewSamples.applications),
      ),
    };
  }

  @override
  Future<Either<Failure, ApplicationLookup>> getApplication(int id) {
    switch (reply) {
      case ApplicationsPreviewReply.loading:
        return _never.future;
      case ApplicationsPreviewReply.failed:
        return Future.value(const Left(Failure.server(statusCode: 500)));
      case ApplicationsPreviewReply.empty ||
          ApplicationsPreviewReply.notFound ||
          ApplicationsPreviewReply.ok:
        final summary = ApplicationsPreviewSamples.byId(id);
        return Future.value(
          Right(
            reply == ApplicationsPreviewReply.notFound || summary == null
                ? const ApplicationNotFound()
                : ApplicationFound(ApplicationDetails(summary: summary)),
          ),
        );
    }
  }

  @override
  void markStale() {}

  @override
  Stream<void> get changes => const Stream<void>.empty();
}
