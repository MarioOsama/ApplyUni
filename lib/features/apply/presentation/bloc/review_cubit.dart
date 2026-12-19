import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/load_countries_usecase.dart';
import 'package:apply_uni_app/core/utils/phone_rules.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_item.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/entities/sent_application.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/check_duplicates_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_arrived_application_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_missing_universities_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_programme_labels_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/submit_application_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_state.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/full_name_input.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_state.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_programme_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'review_state.dart';

/// Review and the send (AP.9 – AP.12; spec 006 US4, FR-013 – FR-016,
/// research R7).
///
/// It follows the selection, which the sheet and Pick universities can
/// change under it, and reads the form's draft only when it belongs to
/// `ownerUserId`, the signed-in student: an expiry can bring a student
/// straight back here (research R5), and one student's details must never
/// go out for another.
///
/// The send goes out once: a synchronous guard, set before the first
/// await, keeps a second tap from making a second request (FR-014).
class ReviewCubit extends Cubit<ReviewState> {
  /// Creates the cubit for the signed-in student [ownerUserId].
  ReviewCubit({
    required String ownerUserId,
    required WatchSelectionUseCase watchSelection,
    required GetApplicationDraftUseCase getDraft,
    required SubmitApplicationUseCase submitApplication,
    required ClearSelectionUseCase clearSelection,
    required RemoveUniversityUseCase removeUniversity,
    required FindMissingUniversitiesUseCase findMissing,
    required GetProgrammeLabelsUseCase getLabels,
    required FindOfferingsUseCase findOfferings,
    required RefreshSelectionUseCase refreshSelection,
    required CheckDuplicatesUseCase checkDuplicates,
    required FindArrivedApplicationUseCase findArrived,
    required GetProgrammeUseCase getProgramme,
    required LoadCountriesUseCase loadCountries,
    required GetDocumentsStatusUseCase getDocumentsStatus,
  }) : _submit = submitApplication,
       _clearSelection = clearSelection,
       _removeUniversity = removeUniversity,
       _findMissing = findMissing,
       _getLabels = getLabels,
       _findOfferings = findOfferings,
       _refreshSelection = refreshSelection,
       _checkDuplicates = checkDuplicates,
       _findArrived = findArrived,
       _getProgramme = getProgramme,
       _loadCountries = loadCountries,
       _getDocumentsStatus = getDocumentsStatus,
       super(
         ReviewState(
           selection: watchSelection.current,
           draft: _ownDraft(getDraft(), ownerUserId),
         ),
       ) {
    _selection = watchSelection(const NoParams()).listen(_onSelection);
  }

  final SubmitApplicationUseCase _submit;
  final ClearSelectionUseCase _clearSelection;
  final RemoveUniversityUseCase _removeUniversity;
  final FindMissingUniversitiesUseCase _findMissing;
  final GetProgrammeLabelsUseCase _getLabels;
  final FindOfferingsUseCase _findOfferings;
  final RefreshSelectionUseCase _refreshSelection;
  final CheckDuplicatesUseCase _checkDuplicates;
  final FindArrivedApplicationUseCase _findArrived;
  final GetProgrammeUseCase _getProgramme;
  final LoadCountriesUseCase _loadCountries;
  final GetDocumentsStatusUseCase _getDocumentsStatus;
  late final StreamSubscription<Selection?> _selection;

  // Set before the first await of a send, so a tap in the same frame sees
  // it; the state's status only changes after building the request.
  bool _sending = false;

  // Whether any send got past its guards. The duplicate check's list is the
  // baseline for the lost-reply check; once a send may have created its own
  // record, that list could already hold it and the check would call the
  // send "arrived" wrongly, so a result that comes back later is dropped.
  bool _sendStarted = false;

  // The last send ended with the connection dropped or timed out after the
  // request went out (FR-018): it may have arrived. Not set by an offline
  // send, where nothing left the phone.
  bool _mayHaveArrived = false;

  // The draft when it is [owner]'s; an empty id never matches.
  static ApplicationDraft? _ownDraft(ApplicationDraft? draft, String owner) =>
      draft != null && owner.isNotEmpty && draft.ownerUserId == owner
      ? draft
      : null;

  /// Loads the country names for the details' Country row, the level and
  /// field names, and swaps each picked university to
  /// its record with a fee (FR-003a) when Pick universities never loaded
  /// (T027's note under T040). Neither blocks the send; failures are
  /// ignored. It also runs the duplicate check (FR-017), which never
  /// holds the send back: a slow or failed check leaves nothing marked.
  ///
  /// It also looks the programme up again: one the catalogue no longer has
  /// ends the selection with a notice (FR-034). It never holds the send
  /// back either, and any other answer keeps everything.
  ///
  /// And it checks the student's documents (spec 007 US10, FR-023a): only
  /// a confirmed "incomplete" blocks Send; a failed check blocks nothing.
  Future<void> init() async {
    // Not waited for: the names only dress the Country row, and `init` is
    // done when the checks are.
    unawaited(_loadCountryNames());
    await Future.wait([
      _loadLabels(),
      _refreshOfferings(),
      _runDuplicateCheck(),
      _checkProgramme(),
      _checkDocuments(refresh: false),
    ]);
  }

  /// Checks the documents again, from the server, after My documents
  /// closes (FR-023c). Never the cached status: a cached "incomplete" must
  /// not outlive the uploads. A failed check clears the notice, as at
  /// opening: it never blocks.
  Future<void> recheckDocuments() => _checkDocuments(refresh: true);

  // Only a `Right` that says "incomplete" sets the missing types; every
  // `Left` (no connection, a timeout, a server with no documents service,
  // an expired session) leaves Review as it was before this step existed.
  Future<void> _checkDocuments({required bool refresh}) async {
    // Not while sending, nor after: the send's own answer decides then
    // (a refusal names the documents itself).
    if (_sending || state.status == ReviewStatus.sent) return;
    final result = await _getDocumentsStatus(
      GetDocumentsStatusParams(refresh: refresh),
    );
    if (isClosed || _sending || state.status == ReviewStatus.sent) return;
    final missing = switch (result) {
      Right(value: final status) when !status.complete => status.missing,
      _ => null,
    };
    // Incomplete with both slots filled is a server that disagrees with
    // its own list: nothing to name, so nothing is blocked.
    emit(
      state.copyWith(
        documentsMissing: missing == null || missing.isEmpty ? null : missing,
      ),
    );
  }

  Future<void> _checkProgramme() async {
    final selection = state.selection;
    if (selection == null) return;
    final subject = selection.subject;
    final result = await _getProgramme(
      ProgrammeParams(programmeId: subject.id, refresh: true),
    );
    if (isClosed || _sending || state.status == ReviewStatus.sent) return;
    // Only a confirmed "not found"; a network, timeout or server failure
    // proves nothing, so the selection stays and nothing is said.
    if (result.toNullable() is! ProgrammeNotFound) return;
    // The student may have switched programme while the lookup ran.
    if (state.selection?.subject.id != subject.id) return;
    // The notice first: clearing the selection leaves the page, which must
    // still show it (FR-034, as in _onUniversitiesGone).
    emit(state.copyWith(notice: ProgrammeLeftNotice(subject.name)));
    _clearSelection();
  }

  Future<void> _runDuplicateCheck() async {
    final selection = state.selection;
    if (selection == null) return;
    final found = await _checkDuplicates(selection);
    if (isClosed || _sendStarted) return;
    emit(state.copyWith(duplicates: found));
  }

  // The details' Country row names the country in the shown language; until
  // the names load (or if they never do) it shows the code.
  Future<void> _loadCountryNames() async {
    final names = (await _loadCountries(const NoParams())).toNullable();
    if (!isClosed && names != null) {
      emit(state.copyWith(countryNames: names));
    }
  }

  Future<void> _loadLabels() async {
    final labels = await _getLabels();
    if (!isClosed) emit(state.copyWith(labels: labels));
  }

  Future<void> _refreshOfferings() async {
    final selection = state.selection;
    if (selection == null) return;
    final params = FindOfferingsParams(
      subject: selection.subject,
      startUniversityId: selection.startUniversityId,
    );
    final cached = _findOfferings.cached(params);
    if (cached != null) {
      _refreshSelection(cached);
      return;
    }
    final found = (await _findOfferings(params)).toNullable();
    // Not while sending: the request already names its universities.
    if (found != null && !isClosed && !_sending) _refreshSelection(found);
  }

  /// Sends the application; Try again calls it too (AP.11, AP.12).
  Future<void> send() async {
    // Send is also disabled in the page; this guards a tap that was already
    // on its way when the notice appeared (FR-023a).
    if (_sending || state.isLocked || state.needsDocuments) return;
    final selection = state.selection;
    final draft = state.draft;
    if (selection == null || draft == null) return;
    final params = _paramsOf(selection, draft);
    if (params == null) {
      // The form checks both fields first; this only guards a draft that
      // changed under it. Back to the form to fix them.
      emit(state.copyWith(backToForm: _invalidFields(draft)));
      return;
    }

    _sending = true;
    _sendStarted = true;
    try {
      emit(state.copyWith(status: ReviewStatus.sending, backToForm: null));
      // After a lost reply, look before sending again (FR-018). Without a
      // baseline there is nothing safe to compare with: send again.
      final lostReply = _mayHaveArrived && state.duplicates.checked;
      _mayHaveArrived = false;
      if (lostReply) {
        final arrived = await _findArrived(
          selection,
          state.duplicates.seenRecordIds,
        );
        if (isClosed) return;
        if (arrived) {
          _onSent(selection);
          return;
        }
      }
      final result = await _submit(params);
      if (isClosed) return;
      switch (result) {
        case Right(value: ApplicationSent()):
          _onSent(selection);
        case Right(value: NotSentOffline()):
          emit(state.copyWith(status: ReviewStatus.offline));
        case Right(value: UniversitiesGone()):
          await _onUniversitiesGone(selection);
        case Right(value: DocumentsMissing(:final types)):
          // Not an error (FR-023b): the notice, everything kept.
          emit(
            state.copyWith(
              status: ReviewStatus.ready,
              documentsMissing: types.isEmpty ? null : types,
            ),
          );
        case Left(value: final failure):
          _mayHaveArrived =
              failure is NetworkFailure || failure is TimeoutFailure;
          emit(_onFailure(failure));
      }
    } finally {
      _sending = false;
    }
  }

  void _onSent(Selection selection) {
    // Sent first, so the page leaves for AP.13 rather than for Explore
    // when the selection goes (FR-015).
    emit(
      state.copyWith(
        status: ReviewStatus.sent,
        sent: SentApplication(
          programmeName: selection.subject.name,
          universities: selection.universities,
        ),
      ),
    );
    _clearSelection();
  }

  Future<void> _onUniversitiesGone(Selection selection) async {
    final missing = (await _findMissing(selection.universities)).toNullable();
    if (isClosed) return;
    if (missing == null || missing.isEmpty) {
      // Nothing to remove: a plain failure, everything kept.
      emit(state.copyWith(status: ReviewStatus.failed));
      return;
    }
    // The names come from the offerings, which removing them drops.
    final names = [
      for (final o in selection.universities)
        if (missing.contains(o.universityId)) o.universityName,
    ];
    // The notice first: removing the last one ends the selection, and the
    // page then leaves with the notice shown (FR-034).
    emit(
      state.copyWith(
        status: ReviewStatus.ready,
        notice: UniversitiesRemovedNotice(names),
      ),
    );
    missing.forEach(_removeUniversity.call);
  }

  ReviewState _onFailure(Failure failure) => switch (failure) {
    ValidationFailure(:final fieldErrors) => _rejected(fieldErrors.keys),
    // The session ended: the router opens Sign in, and brings the student
    // back here afterwards (research R5).
    UnauthorizedFailure() => state.copyWith(status: ReviewStatus.ready),
    // A request that was on its way may have arrived (FR-018); send() looks
    // before sending again.
    NetworkFailure() ||
    TimeoutFailure() ||
    ServerFailure() ||
    CacheFailure() ||
    UnknownFailure() => state.copyWith(status: ReviewStatus.failed),
  };

  // The details go back to the form, marked (FR-016); a rejected list of
  // universities (the `universities` key, R16) is a failure here, the app
  // having checked it.
  ReviewState _rejected(Iterable<String> keys) {
    final fields = {
      for (final key in keys)
        if (_fieldOf(key) case final ApplyField field) field,
    };
    return fields.isEmpty
        ? state.copyWith(status: ReviewStatus.failed)
        : state.copyWith(status: ReviewStatus.ready, backToForm: fields);
  }

  static ApplyField? _fieldOf(String key) => switch (key.toLowerCase()) {
    'fullname' => ApplyField.fullName,
    'phone' => ApplyField.phone,
    // The server's 400 "Unknown country code" is keyed `country` by the
    // repository; the raw key is accepted too.
    'country' || 'countrycode' => ApplyField.country,
    _ => null,
  };

  static ApplyParams? _paramsOf(Selection selection, ApplicationDraft draft) {
    final name = FullNameInput.dirty(draft.fullName);
    final phone = PhoneRules.toE164(draft.countryIso, draft.phoneDigits);
    if (name.isNotValid || phone == null || _countryBlank(draft)) return null;
    return ApplyParams(
      fullName: name.trimmed,
      phoneE164: phone,
      // Every item is checked against this one department (contracts §2.1).
      departmentId: selection.subject.departmentId,
      countryCode: draft.effectiveCountryIso,
      items: [
        for (final o in selection.universities)
          ApplyItem(programmeId: o.programme.id, universityId: o.universityId),
      ],
    );
  }

  static Set<ApplyField> _invalidFields(ApplicationDraft draft) => {
    if (FullNameInput.dirty(draft.fullName).isNotValid) ApplyField.fullName,
    if (PhoneRules.toE164(draft.countryIso, draft.phoneDigits) == null)
      ApplyField.phone,
    if (_countryBlank(draft)) ApplyField.country,
  };

  // A draft with no country at all: the form checks it first, so this only
  // guards a draft that changed under it.
  static bool _countryBlank(ApplicationDraft draft) =>
      draft.effectiveCountryIso.trim().isEmpty;

  void _onSelection(Selection? selection) {
    // After a send the selection is cleared; the summary is what shows.
    if (state.status == ReviewStatus.sent || selection == state.selection) {
      return;
    }
    emit(state.copyWith(selection: selection));
  }

  @override
  Future<void> close() async {
    await _selection.cancel();
    return super.close();
  }
}
