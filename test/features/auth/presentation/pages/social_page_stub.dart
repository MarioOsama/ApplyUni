import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

/// The providers an iPhone offers, Apple above Google as the buttons draw
/// them.
const List<SocialProvider> iPhoneProviders = [
  SocialProvider.apple,
  SocialProvider.google,
];

/// A [MockSocialSignInCubit] that holds [state] and offers [available].
///
/// With [later], it then emits each state in turn, as a running sign-in
/// would. `signIn` and `reset` do nothing unless the test stubs them.
MockSocialSignInCubit stubSocialCubit({
  SocialSignInState state = const SocialSignInState.idle(),
  List<SocialProvider> available = iPhoneProviders,
  List<SocialSignInState> later = const [],
}) {
  registerFallbackValue(SocialProvider.google);
  final cubit = MockSocialSignInCubit();
  whenListen(cubit, Stream.fromIterable(later), initialState: state);
  when(() => cubit.available).thenReturn(available);
  when(
    () => cubit.signIn(any(), returnTo: any(named: 'returnTo')),
  ).thenAnswer((_) async {});
  when(cubit.reset).thenReturn(null);
  when(() => cubit.isClosed).thenReturn(false);
  return cubit;
}
