import 'dart:async';

import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/request_report_hint.dart';
import 'package:flutter/material.dart';

// Every value below is fake. They exist only to prove, in Sentry, that each
// kind of personal data is scrubbed before an event leaves the device
// (quickstart step 7, SC-007).
const _fakeToken = 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ0ZXN0In0.c2lnbmF0dXJl';
const _fakeEmail = 'test.user@example.com';
const _fakePhone = '01012345678';
const _fakePassword = 'Secret1';
const _fakeFileName = 'passport.pdf';
const _fakeSheetId = 123;

/// A dev and QA tool that sends two fake errors to crash reporting, so the
/// scrubbing can be checked in Sentry (quickstart step 7).
///
/// Shown only on debug builds of the prod flavor. It makes no network call:
/// the failed request is simulated, and its report is built by the same
/// helper the API client uses.
class TestErrorButton extends StatelessWidget {
  /// Creates a [TestErrorButton] that reports through [reporter].
  const TestErrorButton({required this.reporter, super.key});

  /// Where the fake errors are sent.
  final ErrorReporter reporter;

  @override
  Widget build(BuildContext context) {
    // The button's text is its semantic label.
    return OutlinedButton(
      // Padded explicitly: the theme default shrink-wraps on desktop, and
      // every target must stay at least 48 x 48 (CLAUDE.md §8).
      style: OutlinedButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      onPressed: _sendTestErrors,
      child: Text(context.l10n.testErrorButtonLabel),
    );
  }

  void _sendTestErrors() {
    // An uncaught-style error whose message holds every kind of planted
    // personal data.
    unawaited(
      reporter.report(
        StateError(
          'Test error: token $_fakeToken, email $_fakeEmail, '
          'phone $_fakePhone, password=$_fakePassword, file $_fakeFileName',
        ),
        StackTrace.current,
      ),
    );

    // A simulated failed request, reported exactly as DioApiClient reports
    // a 500. The hint helper takes no headers or body, so the token can't
    // reach it.
    const exception = ServerException(500, null);
    unawaited(
      reporter.report(
        exception,
        StackTrace.current,
        hint: buildRequestReportHint(
          method: 'GET',
          path: ApiEndpoints.applicationMine,
          query: {'sheetId': _fakeSheetId},
          exception: exception,
          redactor: const Redactor(),
        ),
      ),
    );
  }
}
