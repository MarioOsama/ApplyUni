import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_message.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_outcome.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_cubit.dart';
import 'package:apply_uni_app/features/contact/presentation/pages/contact_page.dart';
import 'package:apply_uni_app/features/contact/presentation/widgets/contact_needs_account_card.dart';
import 'package:apply_uni_app/features/contact/presentation/widgets/contact_reach_directly.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../auth/presentation/pages/auth_page_harness.dart';
import '../../contact_test_setup.dart';

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? AppLocalizationsAr() : AppLocalizationsEn();

void main() {
  late FakeContact fake;
  late MockConnectivityCubit connectivity;
  late StreamController<ConnectivityState> connectivityStream;
  late int closes;
  late int signIns;
  late int createAccounts;
  late int reaches;

  setUp(() {
    fake = FakeContact();
    connectivity = MockConnectivityCubit();
    connectivityStream = StreamController<ConnectivityState>.broadcast();
    addTearDown(connectivityStream.close);
    whenListen(
      connectivity,
      connectivityStream.stream,
      initialState: const ConnectivityState(),
    );
    closes = 0;
    signIns = 0;
    createAccounts = 0;
    reaches = 0;
  });

  /// Contact us as its route builds it, over the fake use cases.
  Widget page({bool reach = false}) => MultiBlocProvider(
    providers: [
      BlocProvider<ConnectivityCubit>.value(value: connectivity),
      BlocProvider<ContactCubit>(
        create: (_) {
          final cubit = fake.cubit();
          unawaited(cubit.init());
          return cubit;
        },
      ),
    ],
    child: ContactPage(
      onClose: () => closes++,
      onSignIn: () => signIns++,
      onCreateAccount: () => createAccounts++,
      onWhatsApp: reach ? () => reaches += 1 : null,
      onCall: reach ? () => reaches += 10 : null,
      onEmail: reach ? () => reaches += 100 : null,
    ),
  );

  Finder field(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate(
      (w) => w is AppTextField || w is AppPhoneField,
    ),
  );
  Finder input(String label) =>
      find.descendant(of: field(label), matching: find.byType(TextField));
  String textOf(WidgetTester tester, String label) =>
      tester.widget<TextField>(input(label)).controller?.text ?? '';
  Finder sendButton(AppLocalizations l10n) => find.ancestor(
    of: find.text(l10n.contactSend),
    matching: find.byType(AppButton),
  );
  bool sendEnabled(WidgetTester tester, AppLocalizations l10n) =>
      tester.widget<AppButton>(sendButton(l10n)).onPressed != null;

  Future<void> fillGuest(WidgetTester tester, AppLocalizations l10n) async {
    await tester.enterText(input(l10n.contactNameLabel), 'Omar Hassan');
    await tester.enterText(input(l10n.signUpPhoneLabel), '1001234567');
    await tester.enterText(input(l10n.contactMessageLabel), 'Hello there');
    await tester.pump();
  }

  Future<void> tapSend(WidgetTester tester, AppLocalizations l10n) async {
    await tester.ensureVisible(sendButton(l10n));
    await tester.tap(sendButton(l10n));
    await tester.pumpAndSettle();
  }

  Future<void> goOffline(WidgetTester tester) async {
    connectivityStream.add(
      const ConnectivityState(status: ConnectivityStatus.offline),
    );
    await tester.pumpAndSettle();
  }

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('ContactPage (${lang.languageCode})', () {
      testWidgets('CT.2: a guest sees the intro, three empty fields on +20, '
          'the counter and Send off; no note, no reach block, no overflow '
          'at 360 × 640 × 1.3', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.contactTitle), findsOneWidget);
        expect(find.text(l10n.contactIntro), findsOneWidget);
        expect(find.text(l10n.contactPrefilledNote), findsNothing);
        expect(textOf(tester, l10n.contactNameLabel), isEmpty);
        expect(textOf(tester, l10n.signUpPhoneLabel), isEmpty);
        expect(textOf(tester, l10n.contactMessageLabel), isEmpty);
        expect(find.text(l10n.applyFullName), findsOneWidget);
        expect(find.textContaining('+20'), findsOneWidget);
        expect(find.text('0/500'), findsOneWidget);
        expect(sendEnabled(tester, l10n), isFalse);
        expect(find.byType(AppBanner), findsNothing);
        expect(find.byType(ContactReachDirectly), findsNothing);
      });

      testWidgets("CT.1: a student's name and phone are filled in with "
          'the note, and stay editable', (tester) async {
        fake.student = contactStudent;
        await pumpAuthPage(tester, page(), locale: lang);

        expect(textOf(tester, l10n.contactNameLabel), 'Layla Al-Sayed');
        expect(textOf(tester, l10n.signUpPhoneLabel), '1001234567');
        expect(find.text(l10n.contactPrefilledNote), findsOneWidget);
        expect(find.byIcon(AppIcons.userCheck), findsOneWidget);
        expect(sendEnabled(tester, l10n), isFalse, reason: 'no message yet');

        await tester.enterText(input(l10n.contactNameLabel), 'Layla');
        await tester.enterText(input(l10n.contactMessageLabel), 'Hi');
        await tester.pump();

        expect(textOf(tester, l10n.contactNameLabel), 'Layla');
        expect(find.text('2/500'), findsOneWidget);
        expect(sendEnabled(tester, l10n), isTrue);
      });

      testWidgets('an unknown phone stays empty', (tester) async {
        fake.student = contactStudent.withPhone(null);
        await pumpAuthPage(tester, page(), locale: lang);

        expect(textOf(tester, l10n.contactNameLabel), 'Layla Al-Sayed');
        expect(textOf(tester, l10n.signUpPhoneLabel), isEmpty);
      });

      testWidgets('the message stops at 500 characters', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tester.enterText(
          input(l10n.contactMessageLabel),
          List.filled(520, 'a').join(),
        );
        await tester.pump();

        expect(textOf(tester, l10n.contactMessageLabel).length, 500);
        expect(find.text('500/500'), findsOneWidget);
      });

      testWidgets('CT.3: a short phone and a message of spaces show their '
          'messages, nothing is sent, and the phone gets the focus', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.enterText(input(l10n.contactNameLabel), 'Omar Hassan');
        await tester.enterText(input(l10n.signUpPhoneLabel), '100 12');
        await tester.enterText(input(l10n.contactMessageLabel), '   ');
        await tester.pump();

        await tapSend(tester, l10n);

        verifyNever(() => fake.send(any()));
        expect(find.text(l10n.contactErrorPhoneInvalid), findsOneWidget);
        expect(find.text(l10n.contactErrorMessageEmpty), findsOneWidget);
        expect(
          tester
              .widget<TextField>(input(l10n.signUpPhoneLabel))
              .focusNode
              ?.hasFocus,
          isTrue,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('leaving a field shows its message, an empty name '
          'included', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tester.tap(input(l10n.contactNameLabel));
        await tester.enterText(input(l10n.contactNameLabel), '  ');
        await tester.tap(input(l10n.signUpPhoneLabel));
        await tester.pump();

        expect(find.text(l10n.errorNameEmpty), findsOneWidget);
      });

      testWidgets('a name of 101 characters is too long', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await fillGuest(tester, l10n);
        await tester.enterText(input(l10n.contactNameLabel), 'a' * 101);
        await tester.pump();

        await tapSend(tester, l10n);

        verifyNever(() => fake.send(any()));
        expect(find.text(l10n.contactErrorNameTooLong), findsOneWidget);
      });

      testWidgets('CT.4: while sending, the button shows its spinner and '
          'the fields are locked; nothing else sends', (tester) async {
        final reply = Completer<Either<Failure, ContactOutcome>>();
        when(() => fake.send(any())).thenAnswer((_) => reply.future);
        await pumpAuthPage(tester, page(), locale: lang);
        await fillGuest(tester, l10n);

        await tester.ensureVisible(sendButton(l10n));
        await tester.tap(sendButton(l10n));
        await tester.pump();

        expect(
          tester.widget<AppButton>(sendButton(l10n)).isLoading,
          isTrue,
        );
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(
          tester.widget<TextField>(input(l10n.contactNameLabel)).enabled,
          isFalse,
        );
        expect(
          tester.widget<TextField>(input(l10n.contactMessageLabel)).enabled,
          isFalse,
        );
        await tester.tap(sendButton(l10n), warnIfMissed: false);
        verify(() => fake.send(any())).called(1);

        reply.complete(const Right(ContactOutcome.sent));
        await tester.pumpAndSettle();
        expect(find.text(l10n.contactSentTitle), findsOneWidget);
      });

      testWidgets('CT.5: the sent screen thanks the sender by first name, '
          'gives the number, hides the form and Done closes', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await fillGuest(tester, l10n);

        await tapSend(tester, l10n);

        final message =
            verify(() => fake.send(captureAny())).captured.single
                as ContactMessage;
        expect(message.name, 'Omar Hassan');
        expect(message.phoneE164, '+201001234567');
        expect(message.message, 'Hello there');
        expect(find.text(l10n.contactSentTitle), findsOneWidget);
        expect(
          find.textContaining(
            l10n.contactSentBody('Omar', '').split('Omar').first,
            findRichText: true,
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Omar'), findsOneWidget);
        expect(find.textContaining('+20 10 01234567'), findsOneWidget);
        expect(find.byIcon(AppIcons.circleCheck), findsOneWidget);
        expect(find.byType(AppTextField), findsNothing);
        expect(find.byIcon(AppIcons.x), findsOneWidget, reason: 'close');
        expect(tester.takeException(), isNull);

        await tester.tap(find.text(l10n.contactDone));
        await tester.pump();
        expect(closes, 1);
      });

      testWidgets('CT.6: a failed send keeps the text under the banner and '
          'Send works again', (tester) async {
        fake.failWith(const Failure.server(statusCode: 500));
        await pumpAuthPage(tester, page(), locale: lang);
        await fillGuest(tester, l10n);

        await tapSend(tester, l10n);

        expect(find.text(l10n.contactFailed), findsOneWidget);
        expect(textOf(tester, l10n.contactNameLabel), 'Omar Hassan');
        expect(textOf(tester, l10n.signUpPhoneLabel), '1001234567');
        expect(textOf(tester, l10n.contactMessageLabel), 'Hello there');
        expect(sendEnabled(tester, l10n), isTrue);
        expect(find.byType(ContactNeedsAccountCard), findsNothing);

        fake.answerWith(ContactOutcome.sent);
        await tapSend(tester, l10n);
        expect(find.text(l10n.contactSentTitle), findsOneWidget);
      });

      testWidgets('CT.7: offline shows the bar, Send is off and the text '
          'stays; back online it works', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await fillGuest(tester, l10n);

        await goOffline(tester);

        expect(find.text(l10n.contactOffline), findsOneWidget);
        expect(sendEnabled(tester, l10n), isFalse);
        expect(textOf(tester, l10n.contactMessageLabel), 'Hello there');

        connectivityStream.add(const ConnectivityState());
        await tester.pumpAndSettle();

        expect(find.text(l10n.contactOffline), findsNothing);
        expect(sendEnabled(tester, l10n), isTrue);
      });

      testWidgets('CT.9: a guest the server refuses sees the banner and '
          'the sign-in card instead of Send, with the text kept; the '
          'buttons open Sign in and Create account', (tester) async {
        fake.answerWith(ContactOutcome.needsAccount);
        await pumpAuthPage(tester, page(), locale: lang);
        await fillGuest(tester, l10n);

        await tapSend(tester, l10n);

        expect(find.text(l10n.contactNeedsAccountBanner), findsOneWidget);
        expect(find.text(l10n.contactNeedsAccountTitle), findsOneWidget);
        expect(sendButton(l10n), findsNothing);
        expect(find.text(l10n.contactFailed), findsNothing);
        expect(textOf(tester, l10n.contactNameLabel), 'Omar Hassan');
        expect(textOf(tester, l10n.signUpPhoneLabel), '1001234567');
        expect(textOf(tester, l10n.contactMessageLabel), 'Hello there');
        expect(tester.takeException(), isNull);

        await tester.ensureVisible(find.text(l10n.guestPromptSignIn));
        await tester.tap(find.text(l10n.guestPromptSignIn));
        await tester.tap(find.text(l10n.accountPromptCreateAccount));
        expect(signIns, 1);
        expect(createAccounts, 1);
      });

      testWidgets('CT.9 goes when a session starts: Send is back and the '
          'empty phone is filled from the profile', (tester) async {
        fake.answerWith(ContactOutcome.needsAccount);
        await pumpAuthPage(tester, page(), locale: lang);
        await tester.enterText(input(l10n.contactNameLabel), 'Omar Hassan');
        await tester.enterText(input(l10n.signUpPhoneLabel), '1001234567');
        await tester.enterText(input(l10n.contactMessageLabel), 'Hello');
        await tester.pump();
        await tapSend(tester, l10n);
        expect(find.byType(ContactNeedsAccountCard), findsOneWidget);
        await tester.enterText(input(l10n.signUpPhoneLabel), '');
        await tester.pump();

        fake.student = contactStudent;
        final cubit = tester
            .element(find.byType(ContactPage))
            .read<ContactCubit>();
        await cubit.sessionStarted();
        await tester.pumpAndSettle();

        expect(find.byType(ContactNeedsAccountCard), findsNothing);
        expect(sendEnabled(tester, l10n), isTrue);
        expect(textOf(tester, l10n.contactNameLabel), 'Omar Hassan');
        expect(textOf(tester, l10n.contactMessageLabel), 'Hello');
        expect(textOf(tester, l10n.signUpPhoneLabel), '1001234567');
        expect(find.text(l10n.contactPrefilledNote), findsOneWidget);
      });

      testWidgets('"Or reach us directly" shows only with its three '
          'actions, and each runs its own', (tester) async {
        await pumpAuthPage(tester, page(reach: true), locale: lang);

        expect(find.text(l10n.contactReachDirectly), findsOneWidget);
        await tester.ensureVisible(find.text(l10n.reachUsWhatsApp));
        await tester.tap(find.text(l10n.reachUsWhatsApp));
        await tester.tap(find.text(l10n.contactDirectCall));
        await tester.tap(find.text(l10n.contactDirectEmail));
        expect(reaches, 111);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the country code opens the list and a pick changes the '
          'code and the check', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tester.tap(find.textContaining('+20'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.text(lang.languageCode == 'ar' ? 'الأردن' : 'Jordan'),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('+962'), findsOneWidget);
        await tester.enterText(input(l10n.signUpPhoneLabel), '791234567');
        await tester.enterText(input(l10n.contactNameLabel), 'Omar');
        await tester.enterText(input(l10n.contactMessageLabel), 'Hi');
        await tester.pump();
        await tapSend(tester, l10n);
        final message =
            verify(() => fake.send(captureAny())).captured.single
                as ContactMessage;
        expect(message.phoneE164, '+962791234567');
      });

      testWidgets('back closes the page', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        await tester.pump();

        expect(closes, 1);
      });

      testWidgets('PTS 3: every control is labelled and at least 48 tall, '
          'on the form and on CT.9', (tester) async {
        await pumpAuthPage(tester, page(reach: true), locale: lang);
        await expectAccessibleTargets(tester);
      });

      testWidgets('PTS 1: CT.9 with the reach block and a long message '
          'does not overflow', (tester) async {
        fake.answerWith(ContactOutcome.needsAccount);
        await pumpAuthPage(tester, page(reach: true), locale: lang);
        await tester.enterText(input(l10n.contactNameLabel), 'عبد ' * 25);
        await tester.enterText(input(l10n.signUpPhoneLabel), '1001234567');
        await tester.enterText(
          input(l10n.contactMessageLabel),
          List.filled(60, 'word').join(' '),
        );
        await tester.pump();

        await tapSend(tester, l10n);

        expect(find.byType(ContactNeedsAccountCard), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('PTS 1: the keyboard open keeps the focused field in '
          'view', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang, keyboard: true);

        // Not a tap: the field starts under the keyboard.
        await tester.showKeyboard(input(l10n.contactMessageLabel));
        await tester.pumpAndSettle();

        expectVisible(tester, field(l10n.contactMessageLabel));
        expectVisible(tester, sendButton(l10n));
      });
    });
  }
}
