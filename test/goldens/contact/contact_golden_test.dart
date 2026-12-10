/// Golden tests for the Contact us frames (spec 009, T062): CT.1 a student's
/// form with the profile note, CT.2 an empty guest form, CT.3 the messages
/// of a short phone and a message of spaces, CT.4 sending, CT.5 sent, CT.6 a
/// failed send, CT.7 offline, CT.8 a toast when WhatsApp can't open and CT.9
/// a guest the server refused. EN and AR at 402 x 874 @1.0 and 360 x 640
/// @1.3. Every frame draws "Or reach us directly", as the route builds it
/// (T063, T064).
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16).
@Tags(['golden'])
library;

import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/reach_us_actions.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_outcome.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_cubit.dart';
import 'package:apply_uni_app/features/contact/presentation/pages/contact_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/contact/contact_test_setup.dart';
import '../../helpers/fake_reach_us.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';
import '../auth_social/auth_social_golden_helpers.dart';

/// Contact us over [fake]'s use cases, as the route builds it.
Future<ContactCubit> _pump(
  WidgetTester tester,
  FakeContact fake,
  Locale locale,
  GoldenLayout layout, {
  bool online = true,
  bool settle = true,
}) async {
  final connectivity = MockConnectivityCubit();
  whenListen(
    connectivity,
    const Stream<ConnectivityState>.empty(),
    initialState: ConnectivityState(
      status: online ? ConnectivityStatus.online : ConnectivityStatus.offline,
    ),
  );
  final cubit = fake.cubit();
  addTearDown(cubit.close);
  await cubit.init();
  await tester.pumpApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<ConnectivityCubit>.value(value: connectivity),
        BlocProvider<ContactCubit>.value(value: cubit),
      ],
      // As the route builds it: the three direct buttons run the real
      // actions, which need `registerFakeReachUs` only when tapped.
      child: Builder(
        builder: (context) => ContactPage(
          onClose: () {},
          onSignIn: () {},
          onCreateAccount: () {},
          onWhatsApp: () => unawaited(ReachUs.whatsApp(context)),
          onCall: () => unawaited(ReachUs.call(context)),
          onEmail: () => unawaited(ReachUs.email(context)),
        ),
      ),
    ),
    locale: locale,
    size: layout.$1,
    textScale: layout.$2,
    settle: settle,
  );
  return cubit;
}

AppLocalizations _l10n(Locale locale) => lookupAppLocalizations(locale);

Finder _input(AppLocalizations l10n, String label) => find.descendant(
  of: find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate(
      (w) => w is AppTextField || w is AppPhoneField,
    ),
  ),
  matching: find.byType(TextField),
);

Future<void> _fill(WidgetTester tester, AppLocalizations l10n) async {
  await tester.enterText(_input(l10n, l10n.contactNameLabel), 'Omar Hassan');
  await tester.enterText(_input(l10n, l10n.signUpPhoneLabel), '1001234567');
  await tester.enterText(
    _input(l10n, l10n.contactMessageLabel),
    'I would like to know which documents I need for a Master in Germany.',
  );
  await tester.pump();
}

Future<void> _tapSend(WidgetTester tester, AppLocalizations l10n) async {
  final send = find.ancestor(
    of: find.text(l10n.contactSend),
    matching: find.byType(AppButton),
  );
  await tester.ensureVisible(send);
  await tester.tap(send);
}

void main() {
  setUpAll(initGolden);

  goldenMatrix('ct1_student_prefilled', (tester, locale, layout) async {
    final fake = FakeContact(student: contactStudent);
    await _pump(tester, fake, locale, layout);
  });

  goldenMatrix('ct2_guest_empty', (tester, locale, layout) async {
    await _pump(tester, FakeContact(), locale, layout);
  });

  goldenMatrix('ct3_invalid', (tester, locale, layout) async {
    final l10n = _l10n(locale);
    await _pump(tester, FakeContact(), locale, layout);
    await tester.enterText(_input(l10n, l10n.contactNameLabel), 'Omar Hassan');
    await tester.enterText(_input(l10n, l10n.signUpPhoneLabel), '10012');
    await tester.enterText(_input(l10n, l10n.contactMessageLabel), '     ');
    await tester.pump();
    await _tapSend(tester, l10n);
    await tester.pumpAndSettle();
  });

  goldenMatrix('ct4_sending', (tester, locale, layout) async {
    final l10n = _l10n(locale);
    final fake = FakeContact();
    final reply = Completer<Either<Failure, ContactOutcome>>();
    addTearDown(() {
      if (!reply.isCompleted) reply.complete(const Right(ContactOutcome.sent));
    });
    when(() => fake.send(any())).thenAnswer((_) => reply.future);
    await _pump(tester, fake, locale, layout);
    await _fill(tester, l10n);
    await _tapSend(tester, l10n);
    // A spinner never settles.
    await tester.pump(const Duration(milliseconds: 300));
  });

  goldenMatrix('ct5_sent', (tester, locale, layout) async {
    final l10n = _l10n(locale);
    await _pump(tester, FakeContact(), locale, layout);
    await _fill(tester, l10n);
    await _tapSend(tester, l10n);
    await tester.pumpAndSettle();
  });

  goldenMatrix('ct6_failed', (tester, locale, layout) async {
    final l10n = _l10n(locale);
    final fake = FakeContact()..failWith(const Failure.network());
    await _pump(tester, fake, locale, layout);
    await _fill(tester, l10n);
    await _tapSend(tester, l10n);
    await tester.pumpAndSettle();
  });

  goldenMatrix('ct7_offline', (tester, locale, layout) async {
    final l10n = _l10n(locale);
    await _pump(tester, FakeContact(), locale, layout, online: false);
    await _fill(tester, l10n);
  });

  goldenMatrix('ct8_app_missing', (tester, locale, layout) async {
    final l10n = _l10n(locale);
    registerFakeReachUs(sl).result = false;
    addTearDown(sl.reset);
    await _pump(tester, FakeContact(student: contactStudent), locale, layout);
    final whatsApp = find.widgetWithText(AppButton, l10n.reachUsWhatsApp);
    await tester.ensureVisible(whatsApp);
    await tester.tap(whatsApp);
    await tester.pumpAndSettle();
    // The first number of ST.9; WhatsApp then refuses to open.
    await tester.tap(find.byType(AppListRow).first);
    await tester.pumpAndSettle();
    expect(
      find.text(l10n.reachUsCouldNotOpen(l10n.reachUsWhatsApp)),
      findsOneWidget,
    );
  });

  goldenMatrix('ct9_needs_account', (tester, locale, layout) async {
    final l10n = _l10n(locale);
    final fake = FakeContact()..answerWith(ContactOutcome.needsAccount);
    await _pump(tester, fake, locale, layout);
    await _fill(tester, l10n);
    await _tapSend(tester, l10n);
    await tester.pumpAndSettle();
  });
}
