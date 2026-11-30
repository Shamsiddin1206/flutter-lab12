import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesError extends FavouritesState {
  const FavouritesError(this.message);
  final String message;
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded({
    required this.people,
    required this.uuids,
    required this.count,
    this.query = '',
  });

  /// What the favourites screen shows (filtered by the search, newest first).
  final List<Person> people;

  /// uuids of ALL favourites. Stars check this set: fast, no DB call per row.
  final Set<String> uuids;

  final int count;
  final String query;

  bool isFavourite(String uuid) => uuids.contains(uuid);
}