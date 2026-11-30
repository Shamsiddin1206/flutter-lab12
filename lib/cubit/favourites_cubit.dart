import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite/sqflite.dart';

import '../data/favourites_db.dart';
import '../models/person.dart';
import 'favourites_state.dart';

export 'favourites_state.dart';

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());
  final FavouritesDb _db;

  String _query = '';

  Future<void> load() async {
    try {
      final all = await _db.all();
      final shown = _query.isEmpty ? all : await _db.search(_query);
      final count = await _db.count();
      if (isClosed) return;
      emit(FavouritesLoaded(
        people: shown,
        uuids: {for (final p in all) p.uuid},
        count: count,
        query: _query,
      ));
    } on DatabaseException catch (e) {
      if (!isClosed) emit(FavouritesError('Could not read favourites: $e'));
    }
  }

  /// T18: add or remove, then reload. The DB is the single source of truth.
  Future<void> toggle(Person person) async {
    final current = state;
    final isFav = current is FavouritesLoaded
        ? current.isFavourite(person.uuid)
        : await _db.isFavourite(person.uuid);
    if (isFav) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  /// Swipe to delete. Flutter needs the dismissed row gone IMMEDIATELY,
  /// so we drop it from the state first, then delete it in the DB.
  Future<void> remove(String uuid) async {
    final current = state;
    if (current is FavouritesLoaded) {
      emit(FavouritesLoaded(
        people: current.people.where((p) => p.uuid != uuid).toList(),
        uuids: {...current.uuids}..remove(uuid),
        count: current.count - 1,
        query: current.query,
      ));
    }
    await _db.remove(uuid);
    await load();
  }

  Future<void> search(String text) async {
    _query = text.trim();
    await load();
  }
}