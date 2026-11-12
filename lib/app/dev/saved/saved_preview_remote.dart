import 'dart:async';

import 'package:apply_uni_app/app/dev/compare/compare_preview_samples.dart';
import 'package:apply_uni_app/app/dev/saved_compare/preview_scenario.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/saved/data/datasources/saved_remote_data_source.dart';
import 'package:apply_uni_app/features/saved/data/models/wishlist_entry_model.dart';
import 'package:apply_uni_app/features/saved/data/models/wishlist_item_model.dart';
import 'package:apply_uni_app/features/saved/data/models/wishlist_program_model.dart';

/// The `Wishlist` endpoints, in memory (spec 006, T079): the real
/// repository and store run over it, so the optimistic row, the pending
/// heart and F.8's rollback are the app's own.
///
/// It keeps the list the way the server does: a save adds the item and a
/// removal drops it, so the quiet reload that follows a save finds what
/// was saved instead of undoing it. Sends nothing; the app's session and
/// its Saved list are never touched.
class PreviewSavedRemote implements SavedRemoteDataSource {
  /// Creates the stub for the entry's scenario.
  PreviewSavedRemote(this._scenario) {
    for (final id in _scenario.rows) {
      _items.add(_itemOf(ComparePreviewSamples.programme(id)));
    }
  }

  final PreviewScenario _scenario;
  final List<WishlistItemModel> _items = [];
  final Completer<Never> _never = Completer<Never>();
  int _lastEntryId = 0;
  int _lists = 0;

  WishlistItemModel _itemOf(Programme programme) => WishlistItemModel(
    id: ++_lastEntryId,
    programId: programme.id,
    createdDate: DateTime.now().toUtc().toIso8601String(),
    program: WishlistProgramModel(
      id: programme.id,
      name: programme.name,
      universityId: programme.university.id,
      universityName: programme.university.name,
      feePerYear: programme.fee,
      degreeId: programme.level.id,
      degreeName: programme.level.name,
      departmentId: programme.departmentId,
      departmentName: programme.departmentName,
    ),
  );

  @override
  Future<List<WishlistItemModel>> list() async {
    _lists++;
    switch (_scenario.list) {
      case PreviewList.loading:
        return _never.future;
      case PreviewList.error:
        throw const ServerException(500, null);
      case PreviewList.offline:
        throw const NetworkException();
      case PreviewList.refreshFails when _lists > 1:
        throw const ServerException(500, null);
      case PreviewList.empty:
        return const [];
      case PreviewList.ok || PreviewList.refreshFails:
        return List.of(_items);
    }
  }

  @override
  Future<WishlistEntryModel?> add(int programmeId) async {
    switch (_scenario.add) {
      case PreviewWrite.hang:
        return _never.future;
      case PreviewWrite.fail:
        throw const ServerException(500, null);
      case PreviewWrite.gone:
        return null;
      case PreviewWrite.ok:
        break;
    }
    final existing = _items.where((i) => i.programId == programmeId);
    final item = existing.isNotEmpty
        ? existing.first
        : _itemOf(ComparePreviewSamples.programme(programmeId));
    if (existing.isEmpty) _items.insert(0, item);
    return WishlistEntryModel(
      id: item.id,
      programId: programmeId,
      createdDate: item.createdDate,
    );
  }

  @override
  Future<void> remove(int programmeId) async {
    switch (_scenario.remove) {
      case PreviewWrite.hang:
        await _never.future;
      case PreviewWrite.fail:
        throw const ServerException(500, null);
      case PreviewWrite.ok || PreviewWrite.gone:
        _items.removeWhere((i) => i.programId == programmeId);
    }
  }
}
