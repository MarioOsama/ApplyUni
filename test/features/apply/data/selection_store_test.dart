import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apply_samples.dart';

const _draft = ApplicationDraft(
  ownerUserId: 'u1',
  fullName: 'A B',
  phoneDigits: '100',
);

void main() {
  late SelectionStore store;

  setUp(() => store = SelectionStore());

  test('starts empty', () {
    expect(store.selection, isNull);
    expect(store.draft, isNull);
  });

  test('each change goes out at once; the same value twice goes out once', () {
    final seen = <Selection?>[];
    store.changes.listen(seen.add);
    final selection = ApplySamples.selection();
    store
      ..setSelection(selection)
      ..setSelection(ApplySamples.selection())
      ..setSelection(null);
    expect(seen, [selection, null]);
  });

  test('dropping the selection drops the draft (data-model §2.3)', () {
    store
      ..setSelection(ApplySamples.selection())
      ..draft = _draft
      ..setSelection(ApplySamples.selection([1, 2]));
    expect(store.draft, _draft);
    store.setSelection(null);
    expect(store.draft, isNull);
  });

  test('sign-out clears the selection and the draft', () async {
    store
      ..setSelection(ApplySamples.selection())
      ..draft = _draft;
    await store.onSignedOut();
    expect(store.selection, isNull);
    expect(store.draft, isNull);
  });

  test('session expiry keeps both (US6 #5)', () async {
    final selection = ApplySamples.selection();
    store
      ..setSelection(selection)
      ..draft = _draft;
    await store.onSessionExpired();
    expect(store.selection, selection);
    expect(store.draft, _draft);
  });
}
