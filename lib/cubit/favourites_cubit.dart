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
        notes: {
          for (final p in all)
            if (p.note case final String note) p.uuid: note,
        },
        query: _query,
      ));
    } on DatabaseException catch (e) {
      if (!isClosed) emit(FavouritesError('Could not read favourites: $e'));
    }
  }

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

  Future<void> remove(String uuid) async {
    final current = state;
    if (current is FavouritesLoaded) {
      emit(FavouritesLoaded(
        people: current.people.where((p) => p.uuid != uuid).toList(),
        uuids: {...current.uuids}..remove(uuid),
        count: current.count - 1,
        notes: current.notes,
        query: current.query,
      ));
    }
    await _db.remove(uuid);
    await load();
  }

  /// T19
  Future<void> updateNote(String uuid, String note) async {
    await _db.updateNote(uuid, note);
    await load();
  }

  Future<void> search(String text) async {
    _query = text.trim();
    await load();
  }
}