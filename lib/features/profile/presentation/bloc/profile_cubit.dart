import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_methods_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_signed_in_student_usecase.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'profile_state.dart';

/// Reads the signed-in student and the sign-in methods this phone knows for
/// them, for the Profile tab and Profile details (spec 009, FR-032).
///
/// It makes no network call. It also follows the connectivity, which only
/// switches the "Showing your saved details" banner (FR-039).
class ProfileCubit extends Cubit<ProfileState> {
  /// Creates the cubit in [ProfileState.loading]; call [load] to read.
  ProfileCubit({
    required GetSignedInStudentUseCase getStudent,
    required GetSignInMethodsUseCase getMethods,
    required WatchConnectivityUseCase watchConnectivity,
  }) : _getStudent = getStudent,
       _getMethods = getMethods,
       _watchConnectivity = watchConnectivity,
       super(const ProfileState.loading());

  final GetSignedInStudentUseCase _getStudent;
  final GetSignInMethodsUseCase _getMethods;
  final WatchConnectivityUseCase _watchConnectivity;

  StreamSubscription<ConnectivityStatus>? _connectivity;
  bool _offline = false;

  /// Reads the details, then starts following the connectivity.
  ///
  /// A session saved before spec 009 reads back as a password account with
  /// no phone, which the screens show as "—" (FR-032).
  Future<void> load() async {
    final student = (await _getStudent(
      const NoParams(),
    )).getOrElse((_) => null);
    final methods = (await _getMethods(
      const NoParams(),
    )).getOrElse((_) => null);
    if (isClosed) return;
    if (student == null || methods == null) {
      emit(const ProfileState.noSession());
      return;
    }
    emit(
      ProfileState.ready(student: student, methods: methods, offline: _offline),
    );
    _connectivity ??= _watchConnectivity(const NoParams()).listen(
      _onConnectivity,
      // A platform error says nothing about being offline; the banner is
      // best-effort, as the shell's.
      onError: (Object _) {},
    );
  }

  void _onConnectivity(ConnectivityStatus status) {
    _offline = status == ConnectivityStatus.offline;
    final current = state;
    if (current is ProfileReady && current.offline != _offline) {
      emit(current.copyWith(offline: _offline));
    }
  }

  @override
  Future<void> close() async {
    await _connectivity?.cancel();
    return super.close();
  }
}
