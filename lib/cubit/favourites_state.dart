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
    this.notes = const {},
    this.query = '',
  });

  final List<Person> people;   // shown list (filtered by search)
  final Set<String> uuids;     // ALL favourite uuids, for the stars
  final int count;

  /// uuid -> note, for favourites that have one (T19).
  final Map<String, String> notes;

  final String query;

  bool isFavourite(String uuid) => uuids.contains(uuid);
}