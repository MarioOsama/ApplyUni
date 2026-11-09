import 'package:apply_uni_app/core/widgets/app_account_prompt_sheet.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

const _programme = 'Computing, Technology & Games Development Programmes';
const _university = 'London South Bank University of Malaysia (LSBU) جامعة';

class _Result {
  bool returned = false;
  AccountPromptChoice? choice;
}

Future<void> _pumpOpener(
  WidgetTester tester,
  _Result result, {
  Locale locale = const Locale('en'),
  Size size = ComponentLayout.designSize,
  double textScale = 1,
}) async {
  final l10n = locale.languageCode == 'ar'
      ? AppLocalizationsAr()
      : AppLocalizationsEn();
  await pumpComponent(
    tester,
    (context) => TextButton(
      onPressed: () async {
        result.returned = false;
        final answer = await showAppAccountPromptSheet(
          context,
          title: l10n.applyPromptTitle,
          message: l10n.applyPromptMessage(_programme, _university),
          signInLabel: l10n.guestPromptSignIn,
          createAccountLabel: l10n.accountPromptCreateAccount,
          stayLabel: l10n.accountPromptStay,
          closeLabel: l10n.actionClose,
        );
        result
          ..choice = answer
          ..returned = true;
      },
      child: const Text('open'),
    ),
    locale: locale,
    size: size,
    textScale: textScale,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  final en = AppLocalizationsEn();

  testWidgets('Sign in returns signIn', (tester) async {
    final result = _Result();
    await _pumpOpener(tester, result);
    await tester.tap(find.text(en.guestPromptSignIn));
    await tester.pumpAndSettle();
    expect(result.choice, AccountPromptChoice.signIn);
  });

  testWidgets('Create an account returns createAccount', (tester) async {
    final result = _Result();
    await _pumpOpener(tester, result);
    await tester.tap(find.text(en.accountPromptCreateAccount));
    await tester.pumpAndSettle();
    expect(result.choice, AccountPromptChoice.createAccount);
  });

  testWidgets('Stay as a guest, a tap outside and a swipe return null', (
    tester,
  ) async {
    final result = _Result();
    await _pumpOpener(tester, result);
    await tester.tap(find.text(en.accountPromptStay));
    await tester.pumpAndSettle();
    expect((result.returned, result.choice), (true, null));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect((result.returned, result.choice), (true, null));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.fling(
      find.text(en.applyPromptTitle),
      const Offset(0, 600),
      2000,
    );
    await tester.pumpAndSettle();
    expect((result.returned, result.choice), (true, null));
  });

  testWidgets('the title is the first node a screen reader reaches', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final result = _Result();
    await _pumpOpener(tester, result);
    final sheet = find.byType(AppAccountPromptSheet);
    final nodes = <SemanticsNode>[];
    void collect(SemanticsNode node) {
      if (node.label.isNotEmpty) nodes.add(node);
      node.visitChildren((child) {
        collect(child);
        return true;
      });
    }

    // getSemantics walks up to the route's "Dialog" scope, which wraps the
    // sheet; the reading order starts below it.
    tester.getSemantics(sheet).visitChildren((child) {
      collect(child);
      return true;
    });
    expect(nodes.first.label, en.applyPromptTitle);
    expect(
      nodes.first.getSemanticsData().flagsCollection.isHeader,
      isTrue,
    );
    handle.dispose();
  });

  testWidgets('no overflow with long names, EN and AR at 360 × 640 × 1.3', (
    tester,
  ) async {
    for (final locale in ComponentLayout.locales) {
      final result = _Result();
      await _pumpOpener(
        tester,
        result,
        locale: locale,
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );
      expectNoOverflow(tester, reason: locale.languageCode);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
