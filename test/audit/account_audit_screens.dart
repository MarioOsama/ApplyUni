/// The screens of spec 009 (profile, settings, contact us, account deletion
/// and Google/Apple sign-in, T076), as `AuditScreen`s for 002's audits: the
/// small-screen sweep and the tap-target audit.
///
/// Each screen is the page over the fakes and mocked cubits its golden and
/// page tests use, in the state its frame draws, so the audits see what the
/// student sees. A.1, A.3 and A.5 with their provider buttons are in
/// `authScreens` already, and ST.2 (the guest Profile) and its language sheet
/// are in `catalogueScreens`.
///
/// Call [registerAccountAuditServices] from `setUp`, after
/// `registerAuditServices`, and [unregisterAccountAuditServices] in
/// `tearDown`.
library;

import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/reach_us_actions.dart';
import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/utils/load_countries_usecase.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/complete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/delete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_existing_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/required_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/complete_account_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/confirm_identity_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/delete_account_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/link_account_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/link_existing_page.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_outcome.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_cubit.dart';
import 'package:apply_uni_app/features/contact/presentation/pages/contact_page.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connected_accounts_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/connected_accounts_page.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_contact_point_usecase.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/reach_us_sheet.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../features/auth/auth_bloc_setup.dart';
import '../features/auth/complete_account_test_setup.dart';
import '../features/auth/link_account_test_setup.dart';
import '../features/contact/contact_test_setup.dart';
import '../features/profile/connected_accounts_test_setup.dart';
import '../goldens/auth_social/auth_social_golden_helpers.dart';
import '../goldens/profile/profile_golden_helpers.dart';
import '../helpers/fake_reach_us.dart';
import '../helpers/mocks.dart';
import '../helpers/pump_app.dart';
import 'audit_screens.dart';

/// Registers what the screens that open the reach-us actions read (CT.8).
/// Call it from `setUp`, after `registerAuditServices`.
void registerAccountAuditServices() {
  // The platform is a fake that refuses to open anything, so CT.8's toast
  // shows; `registerFakeReachUs` installs it with its own tear-down.
  registerFakeReachUs(sl).result = false;
}

/// Undoes [registerAccountAuditServices].
Future<void> unregisterAccountAuditServices() async {
  await sl.unregister<OpenContactPointUseCase>();
  await sl.unregister<LoadCountriesUseCase>();
}

/// A golden helper's layout for an audit one: the third field only names the
/// PNG, which an audit never writes.
GoldenLayout _golden(AuditLayout layout) =>
    (layout.size, layout.textScale, 'audit');

AuditScreen _screen(
  String name,
  Future<void> Function(WidgetTester tester, AuditLayout layout) open,
) => AuditScreen(name, open);

MockConnectivityCubit _connectivity({bool online = true}) {
  final cubit = MockConnectivityCubit();
  whenListen(
    cubit,
    const Stream<ConnectivityState>.empty(),
    initialState: ConnectivityState(
      status: online ? ConnectivityStatus.online : ConnectivityStatus.offline,
    ),
  );
  return cubit;
}

AppLocalizations _l10n(AuditLayout layout) =>
    lookupAppLocalizations(layout.locale);

// ---------------------------------------------------------------------------
// A.1 / A.3 / A.5 states, A.16, A.21, A.22
// ---------------------------------------------------------------------------

AuditScreen _social(
  String name,
  GoldenPage page,
  SocialSignInState state, {
  bool settle = true,
}) => _screen(
  name,
  (tester, layout) => pumpSocialGolden(
    tester,
    page,
    state,
    locale: layout.locale,
    layout: _golden(layout),
    settle: settle,
  ),
);

const SocialSignInState _refused = SocialSignInState.error(
  SocialSignInError.failed,
  provider: SocialProvider.apple,
);

// ---------------------------------------------------------------------------
// A.17, A.18, A.19, A.20, A.23
// ---------------------------------------------------------------------------

Future<void> _openComplete(
  WidgetTester tester,
  AuditLayout layout,
  PendingSocialSignIn pending, {
  Future<void> Function(WidgetTester tester, FakeCompleteAccount fake)? then,
}) async {
  final fake = FakeCompleteAccount(pending: pending);
  final auth = testAuthBloc(const AuthState.unauthenticated());
  addTearDown(auth.close);
  await tester.pumpApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<ConnectivityCubit>.value(value: _connectivity()),
        BlocProvider<CompleteAccountCubit>(
          create: (_) {
            final cubit = fake.cubit();
            unawaited(cubit.init());
            return cubit;
          },
        ),
      ],
      child: CompleteAccountPage(
        onClose: () {},
        onLink: () {},
        onLinkExisting: () {},
        openLink: (_) async => true,
      ),
    ),
    locale: layout.locale,
    size: layout.size,
    textScale: layout.textScale,
  );
  await then?.call(tester, fake);
}

Future<void> _openLink(
  WidgetTester tester,
  AuditLayout layout,
  FakeLinkAccount fake, {
  required bool existing,
  Future<void> Function(WidgetTester tester)? then,
}) async {
  final auth = testAuthBloc(const AuthState.unauthenticated());
  addTearDown(auth.close);
  await tester.pumpApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<ConnectivityCubit>.value(value: _connectivity()),
        if (existing)
          BlocProvider<LinkExistingCubit>(
            create: (_) {
              final cubit = fake.existingCubit();
              unawaited(cubit.init());
              return cubit;
            },
          )
        else
          BlocProvider<LinkAccountCubit>(
            create: (_) {
              final cubit = fake.accountCubit();
              unawaited(cubit.init());
              return cubit;
            },
          ),
      ],
      child: existing
          ? LinkExistingPage(
              onClose: () {},
              onForgotPassword: (_) {},
              onCompleteAccount: () {},
            )
          : LinkAccountPage(
              onClose: () {},
              onForgotPassword: (_) {},
              onCompleteAccount: () {},
            ),
    ),
    locale: layout.locale,
    size: layout.size,
    textScale: layout.textScale,
  );
  await then?.call(tester);
}

/// Types [password] and taps "Link and sign in" (A.20 draws the wrong one).
Future<void> _submitLink(
  WidgetTester tester,
  AuditLayout layout,
  String password,
) async {
  await tester.enterText(find.byType(TextField).last, password);
  await tester.pump();
  final button = find.text(_l10n(layout).linkAccountButton);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

// ---------------------------------------------------------------------------
// PR.*, ST.1, ST.3, ST.9, ST.10
// ---------------------------------------------------------------------------

AuditScreen _profile(
  String name, {
  Student? student,
  SignInMethods methods = passwordAndGoogle,
  bool offline = false,
  bool? notificationsOn = true,
  bool languageSheet = false,
  ReachUsKind? reachSheet,
}) => _screen(
  name,
  (tester, layout) => pumpProfileGolden(
    tester,
    student: student ?? laylaStudent,
    methods: methods,
    locale: layout.locale,
    layout: _golden(layout),
    offline: offline,
    notificationsOn: notificationsOn,
    languageSheet: languageSheet,
    reachSheet: reachSheet,
  ),
);

AuditScreen _details(String name, Student student, SignInMethods methods) =>
    _screen(
      name,
      (tester, layout) => pumpDetailsGolden(
        tester,
        student: student,
        methods: methods,
        locale: layout.locale,
        layout: _golden(layout),
      ),
    );

/// A 60-character name and a 64-character relay address (the page test
/// standard's long texts).
final Student _longStudent = Student(
  firstName: 'Abdulrahman'.padRight(28, 'a'),
  lastName: 'Al-Sayed'.padRight(28, 'e'),
  email: '${'x'.padRight(40, 'k')}@privaterelay.appleid.com',
  phoneNumber: '+20 100 123 4567',
  userId: 'u3',
);

// ---------------------------------------------------------------------------
// ST.4 – ST.8
// ---------------------------------------------------------------------------

class _MockConnectedAccountsCubit extends MockCubit<ConnectedAccountsState>
    implements ConnectedAccountsCubit {}

/// ST.4's rows: password and Google connected, Apple to connect.
const ConnectedAccountsState _st4 = ConnectedAccountsState(
  methods: SignInMethods(google: true),
  offered: [SocialProvider.google, SocialProvider.apple],
  emails: {SocialProvider.google: 'layla.alsayed@gmail.com'},
);

Future<void> _openConnected(
  WidgetTester tester,
  AuditLayout layout,
  ConnectedAccountsState initial, {
  Iterable<ConnectedAccountsState> later = const [],
  bool online = true,
  Student? student,
}) async {
  final cubit = _MockConnectedAccountsCubit();
  whenListen(cubit, Stream.fromIterable(later), initialState: initial);
  await tester.pumpApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<ConnectedAccountsCubit>.value(value: cubit),
        BlocProvider<ConnectivityCubit>.value(
          value: _connectivity(online: online),
        ),
      ],
      child: ConnectedAccountsPage(
        student: student ?? laylaStudent,
        onBack: () {},
      ),
    ),
    locale: layout.locale,
    size: layout.size,
    textScale: layout.textScale,
    // A spinner or the toast's timer never settles.
    settle: false,
  );
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

// ---------------------------------------------------------------------------
// CT.1 – CT.9
// ---------------------------------------------------------------------------

Future<ContactCubit> _openContact(
  WidgetTester tester,
  AuditLayout layout,
  FakeContact fake, {
  bool online = true,
  bool settle = true,
}) async {
  final cubit = fake.cubit();
  addTearDown(cubit.close);
  await cubit.init();
  await tester.pumpApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<ConnectivityCubit>.value(
          value: _connectivity(online: online),
        ),
        BlocProvider<ContactCubit>.value(value: cubit),
      ],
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
    locale: layout.locale,
    size: layout.size,
    textScale: layout.textScale,
    settle: settle,
  );
  return cubit;
}

Finder _contactInput(String label) => find.descendant(
  of: find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate(
      (w) => w is AppTextField || w is AppPhoneField,
    ),
  ),
  matching: find.byType(TextField),
);

Future<void> _fillContact(WidgetTester tester, AppLocalizations l10n) async {
  await tester.enterText(_contactInput(l10n.contactNameLabel), 'Omar Hassan');
  await tester.enterText(_contactInput(l10n.signUpPhoneLabel), '1001234567');
  await tester.enterText(
    _contactInput(l10n.contactMessageLabel),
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

// ---------------------------------------------------------------------------
// AD.1 – AD.9
// ---------------------------------------------------------------------------

Future<void> _openDelete(
  WidgetTester tester,
  AuditLayout layout, {
  bool online = true,
}) => tester.pumpApp(
  BlocProvider<ConnectivityCubit>.value(
    value: _connectivity(online: online),
    child: DeleteAccountPage(onContinue: () {}, onLeave: () {}),
  ),
  locale: layout.locale,
  size: layout.size,
  textScale: layout.textScale,
);

Future<void> _openConfirm(
  WidgetTester tester,
  AuditLayout layout,
  DeleteAccountState state, {
  bool online = true,
}) async {
  final cubit = MockDeleteAccountCubit();
  whenListen(
    cubit,
    const Stream<DeleteAccountState>.empty(),
    initialState: state,
  );
  final auth = MockAuthBloc();
  whenListen(
    auth,
    const Stream<AuthState>.empty(),
    initialState: const AuthState.unauthenticated(),
  );
  await tester.pumpApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<ConnectivityCubit>.value(
          value: _connectivity(online: online),
        ),
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<DeleteAccountCubit>.value(value: cubit),
      ],
      child: ConfirmIdentityPage(
        email: 'layla@example.com',
        onBack: () {},
        onCancel: () {},
      ),
    ),
    locale: layout.locale,
    size: layout.size,
    textScale: layout.textScale,
    // A spinner never settles.
    settle: !state.isBusy,
  );
  if (state.isBusy) await tester.pump(const Duration(milliseconds: 300));
}

AuditScreen _confirm(
  String name,
  DeleteAccountState state, {
  bool online = true,
}) => _screen(
  name,
  (tester, layout) => _openConfirm(tester, layout, state, online: online),
);

const DeleteAccountState _password = DeleteAccountState(
  mode: DeleteAccountMode.password,
);

/// Every spec 009 screen the other audits don't already list: the provider
/// buttons' states (A.16, A.21, A.22), Complete your account and the link
/// pages (A.17–A.20, A.23), the signed-in Profile and its details, settings
/// sheets (ST.1, ST.3, ST.9, ST.10, PR.*), Connected accounts (ST.4–ST.8),
/// Contact us (CT.1–CT.9) and account deletion (AD.1–AD.7, AD.9).
final List<AuditScreen> accountScreens = [
  // A.16, A.21, A.22 on the three auth screens.
  _social(
    'A.16 Sign in, Apple busy',
    GoldenPage.signIn,
    const SocialSignInState.inProgress(SocialProvider.apple),
    settle: false,
  ),
  _social('A.21 Sign in, refusal', GoldenPage.signIn, _refused),
  _social('A.21 Welcome, refusal', GoldenPage.welcome, _refused),
  _social('A.21 Create account, refusal', GoldenPage.createAccount, _refused),
  _social(
    'A.22 Sign in, offline',
    GoldenPage.signIn,
    const SocialSignInState.disabled(),
  ),
  _social(
    'A.22 Welcome, offline',
    GoldenPage.welcome,
    const SocialSignInState.disabled(),
  ),

  // Complete your account.
  _screen(
    'A.17 Complete your account (Google)',
    (tester, layout) => _openComplete(tester, layout, pendingNeedsAccount()),
  ),
  _screen(
    'A.18 Complete your account (Apple, relay email)',
    (tester, layout) => _openComplete(
      tester,
      layout,
      pendingNeedsAccount(
        provider: SocialProvider.apple,
        hints: const ProviderHints(
          email: 'x7k2q9mt4p@privaterelay.appleid.com',
        ),
      ),
    ),
  ),
  _screen(
    'A.17 Complete your account, phone taken',
    (tester, layout) => _openComplete(
      tester,
      layout,
      pendingNeedsAccount(),
      then: (tester, fake) async {
        fake.completeWith(const CompletePhoneTaken());
        final l10n = _l10n(layout);
        await tester.enterText(
          find
              .descendant(
                of: find.ancestor(
                  of: find.text(l10n.signUpPhoneLabel),
                  matching: find.byType(AppPhoneField),
                ),
                matching: find.byType(TextField),
              )
              .first,
          '1001234567',
        );
        final next = find.text(l10n.completeAccountContinue);
        await tester.ensureVisible(next);
        await tester.tap(next);
        await tester.pumpAndSettle();
        expect(find.text(l10n.completeAccountPhoneTaken), findsOneWidget);
      },
    ),
  ),

  // Link account.
  _screen(
    'A.19 Link account',
    (tester, layout) => _openLink(
      tester,
      layout,
      FakeLinkAccount(),
      existing: false,
      then: (tester) async {
        await tester.enterText(find.byType(TextField).last, '123456');
        await tester.pumpAndSettle();
      },
    ),
  ),
  _screen('A.20 Link account, wrong password', (tester, layout) async {
    final fake = FakeLinkAccount()..linkWith(const LinkWrongPassword());
    await _openLink(tester, layout, fake, existing: false);
    await _submitLink(tester, layout, '123456');
  }),
  _screen(
    'A.23 Link your existing account',
    (tester, layout) =>
        _openLink(tester, layout, FakeLinkAccount(), existing: true),
  ),

  // Profile and its details.
  _profile('PR.1 Profile'),
  _profile(
    'ST.1 Profile, Apple only, notifications off',
    student: appleStudent,
    methods: appleOnly,
    notificationsOn: false,
  ),
  _profile('PR.7 Profile, offline', offline: true),
  _profile('PR.1 Profile, long name and email', student: _longStudent),
  _details('PR.3 Profile details', laylaStudent, passwordAndGoogle),
  _details('PR.4 Profile details, relay email', appleStudent, appleOnly),
  _profile('ST.3 Language sheet', languageSheet: true),
  _profile('ST.9 WhatsApp sheet', reachSheet: ReachUsKind.whatsApp),
  _profile('ST.10 Call sheet', reachSheet: ReachUsKind.call),

  // Connected accounts.
  _screen(
    'ST.4 Connected accounts',
    (tester, layout) => _openConnected(tester, layout, _st4),
  ),
  _screen(
    'ST.4 Connected accounts, provider-only account',
    (tester, layout) => _openConnected(
      tester,
      layout,
      const ConnectedAccountsState(
        methods: SignInMethods(password: false, apple: true),
        offered: [SocialProvider.google, SocialProvider.apple],
      ),
      student: appleStudent,
    ),
  ),
  _screen('ST.5 Connect, password sheet', (tester, layout) async {
    // The real cubit over fakes: the page opens the sheet itself.
    final fake = FakeConnectedAccounts(
      methods: const SignInMethods(google: true),
    );
    final cubit = fake.cubit();
    addTearDown(cubit.close);
    await cubit.load();
    await tester.pumpApp(
      MultiBlocProvider(
        providers: [
          BlocProvider<ConnectedAccountsCubit>.value(value: cubit),
          BlocProvider<ConnectivityCubit>.value(value: _connectivity()),
        ],
        child: ConnectedAccountsPage(student: laylaStudent, onBack: () {}),
      ),
      locale: layout.locale,
      size: layout.size,
      textScale: layout.textScale,
    );
    await tester.tap(
      find.byWidgetPredicate(
        (w) =>
            w is AppProviderButton &&
            w.compact &&
            w.provider == SocialProvider.apple,
      ),
    );
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.enterText(find.byType(EditableText), 'secret');
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }),
  _screen(
    'ST.6 Connected, toast',
    (tester, layout) => _openConnected(
      tester,
      layout,
      _st4,
      later: const [
        ConnectedAccountsState(
          methods: SignInMethods(google: true, apple: true),
          offered: [SocialProvider.google, SocialProvider.apple],
          emails: {
            SocialProvider.google: 'layla.alsayed@gmail.com',
            SocialProvider.apple: 'layla@icloud.com',
          },
          provider: SocialProvider.apple,
          justConnected: SocialProvider.apple,
        ),
      ],
    ),
  ),
  _screen(
    'ST.7 Connect failed, linked elsewhere',
    (tester, layout) => _openConnected(
      tester,
      layout,
      _st4.copyWith(
        provider: SocialProvider.apple,
        notice: ConnectedAccountsNotice.linkedElsewhere,
      ),
    ),
  ),
  _screen(
    'ST.8 Connected accounts, offline',
    (tester, layout) => _openConnected(tester, layout, _st4, online: false),
  ),

  // Contact us.
  _screen(
    'CT.1 Contact, student prefilled',
    (tester, layout) =>
        _openContact(tester, layout, FakeContact(student: contactStudent)),
  ),
  _screen(
    'CT.2 Contact, guest empty',
    (tester, layout) => _openContact(tester, layout, FakeContact()),
  ),
  _screen('CT.3 Contact, invalid fields', (tester, layout) async {
    final l10n = _l10n(layout);
    await _openContact(tester, layout, FakeContact());
    await tester.enterText(_contactInput(l10n.contactNameLabel), 'Omar Hassan');
    await tester.enterText(_contactInput(l10n.signUpPhoneLabel), '10012');
    await tester.enterText(_contactInput(l10n.contactMessageLabel), '     ');
    await tester.pump();
    await _tapSend(tester, l10n);
    await tester.pumpAndSettle();
  }),
  _screen('CT.4 Contact, sending', (tester, layout) async {
    final l10n = _l10n(layout);
    final fake = FakeContact();
    final reply = Completer<Either<Failure, ContactOutcome>>();
    addTearDown(() {
      if (!reply.isCompleted) reply.complete(const Right(ContactOutcome.sent));
    });
    when(() => fake.send(any())).thenAnswer((_) => reply.future);
    await _openContact(tester, layout, fake);
    await _fillContact(tester, l10n);
    await _tapSend(tester, l10n);
    // A spinner never settles.
    await tester.pump(const Duration(milliseconds: 300));
  }),
  _screen('CT.5 Contact, sent', (tester, layout) async {
    final l10n = _l10n(layout);
    await _openContact(tester, layout, FakeContact());
    await _fillContact(tester, l10n);
    await _tapSend(tester, l10n);
    await tester.pumpAndSettle();
  }),
  _screen('CT.6 Contact, failed', (tester, layout) async {
    final l10n = _l10n(layout);
    final fake = FakeContact()..failWith(const Failure.network());
    await _openContact(tester, layout, fake);
    await _fillContact(tester, l10n);
    await _tapSend(tester, l10n);
    await tester.pumpAndSettle();
  }),
  _screen('CT.7 Contact, offline', (tester, layout) async {
    await _openContact(tester, layout, FakeContact(), online: false);
    await _fillContact(tester, _l10n(layout));
  }),
  _screen('CT.8 Contact, WhatsApp is not installed', (tester, layout) async {
    final l10n = _l10n(layout);
    await _openContact(
      tester,
      layout,
      FakeContact(student: contactStudent),
    );
    final whatsApp = find.widgetWithText(AppButton, l10n.reachUsWhatsApp);
    await tester.ensureVisible(whatsApp);
    await tester.tap(whatsApp);
    await tester.pumpAndSettle();
    // The first number of ST.9; WhatsApp then refuses to open.
    await tester.tap(find.byType(AppListRow).first);
    await tester.pumpAndSettle();
    expect(
      find.text(l10n.reachUsCouldNotOpenWhatsApp),
      findsOneWidget,
    );
  }),
  _screen('CT.9 Contact, needs an account', (tester, layout) async {
    final l10n = _l10n(layout);
    final fake = FakeContact()..answerWith(ContactOutcome.needsAccount);
    await _openContact(tester, layout, fake);
    await _fillContact(tester, l10n);
    await _tapSend(tester, l10n);
    await tester.pumpAndSettle();
  }),

  // Account deletion.
  _screen('AD.1 Delete account', _openDelete),
  _screen('AD.2 Delete account, confirm sheet', (tester, layout) async {
    await _openDelete(tester, layout);
    await tester.tap(find.byType(AppButton).first);
    await tester.pumpAndSettle();
  }),
  _screen(
    'AD.9 Delete account, offline',
    (tester, layout) => _openDelete(tester, layout, online: false),
  ),
  _confirm('AD.3 Confirm with a password', _password),
  _confirm(
    'AD.4 Wrong password',
    _password.copyWith(
      error: DeleteAccountError.wrongPassword,
      status: FormzSubmissionStatus.failure,
    ),
  ),
  _confirm(
    'AD.4 Empty password',
    _password.copyWith(
      passwordTouched: true,
      password: const RequiredPasswordInput.dirty(),
    ),
  ),
  _confirm(
    'AD.4 Wrong password, wait',
    _password.copyWith(
      error: DeleteAccountError.wrongPassword,
      status: FormzSubmissionStatus.failure,
      waitRemaining: const Duration(seconds: 24),
    ),
  ),
  _confirm(
    'AD.5 Confirm with Google',
    const DeleteAccountState(
      mode: DeleteAccountMode.provider,
      provider: SocialProvider.google,
    ),
  ),
  _confirm(
    'AD.5 Wrong account',
    const DeleteAccountState(
      mode: DeleteAccountMode.provider,
      provider: SocialProvider.google,
      error: DeleteAccountError.wrongAccount,
      status: FormzSubmissionStatus.failure,
    ),
  ),
  _confirm(
    'AD.5b One more step (Apple)',
    const DeleteAccountState(
      mode: DeleteAccountMode.passwordAndApple,
      provider: SocialProvider.apple,
      appleStep: true,
    ),
  ),
  _confirm(
    'AD.6 Deleting',
    _password.copyWith(status: FormzSubmissionStatus.inProgress),
  ),
  _confirm(
    'AD.7 Delete failed',
    _password.copyWith(
      error: DeleteAccountError.failed,
      status: FormzSubmissionStatus.failure,
    ),
  ),
  _confirm('AD.9 Confirm, offline', _password, online: false),
];
