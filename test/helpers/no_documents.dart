import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_cubit.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetStatus extends Mock implements GetDocumentsStatusUseCase {}

class _MockWatchStatus extends Mock implements WatchDocumentsStatusUseCase {}

/// Registers a [DocumentsSummaryCubit] factory in [locator] (the app's `sl`
/// by default) that never asks the server, so a signed-in Profile (spec 007
/// US4) builds its "My documents" row: the read fails, so the row shows its
/// title alone.
///
/// For tests that open Profile as a signed-in student but check something
/// else. The row is tested in `documents_entry_row_test.dart` and
/// `tab_root_page_test.dart`. Nothing is registered when a
/// [DocumentsSummaryCubit] already is.
void registerNoDocuments([GetIt? locator]) {
  final l = locator ?? sl;
  if (l.isRegistered<DocumentsSummaryCubit>()) return;
  l.registerFactory<DocumentsSummaryCubit>(noDocumentsCubit);
}

/// A [DocumentsSummaryCubit] that never asks the server: for a test that
/// provides the cubit itself, or [registerNoDocuments].
DocumentsSummaryCubit noDocumentsCubit() {
  registerFallbackValue(const NoParams());
  registerFallbackValue(const GetDocumentsStatusParams());
  final get = _MockGetStatus();
  when(
    () => get(any()),
  ).thenAnswer(
    (_) async => const Left<Failure, DocumentsStatus>(Failure.network()),
  );
  final watch = _MockWatchStatus();
  when(() => watch(any())).thenAnswer((_) => const Stream.empty());
  return DocumentsSummaryCubit(getStatus: get, watchStatus: watch);
}
