import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person person(String uuid, {String first = 'Ann', String last = 'Lee'}) => Person(
      uuid: uuid,
      firstName: first,
      lastName: last,
      email: '$uuid@example.com',
      phone: '000',
      city: 'Tashkent',
      country: 'Uzbekistan',
      postcode: '100000',
      nat: 'TR',
      age: 30,
      thumbnail: 't.jpg',
      picture: 'p.jpg',
      birthday: DateTime.utc(1996, 1, 1),
      latitude: 41.3,
      longitude: 69.2,
    );

void main() {
  late FavouritesDb db;

  setUpAll(sqfliteFfiInit); // once: load SQLite for the PC

  setUp(() async {
    // A fresh database in RAM for every test.
    db = await FavouritesDb.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
  });

  tearDown(() => db.close());

  test('all() returns newest first, and adding the same person twice keeps count at 2', () async {
    await db.add(person('a'), savedAt: DateTime(2026, 1, 1));
    await db.add(person('b'), savedAt: DateTime(2026, 1, 2));

    expect((await db.all()).map((p) => p.uuid), ['b', 'a']);

    await db.add(person('a')); // same primary key -> replace, not a duplicate
    expect(await db.count(), 2);
  });

  test('after remove, isFavourite is false', () async {
    await db.add(person('a'));
    expect(await db.isFavourite('a'), isTrue);

    await db.remove('a');
    expect(await db.isFavourite('a'), isFalse);
  });

  test("search with ? arguments handles O'Brien and a row round-trips", () async {
    await db.add(person('a', first: 'Liam', last: "O'Brien"));
    await db.add(person('b', first: 'Emma', last: 'Jensen'));

    final found = await db.search("O'Bri");
    expect(found.map((p) => p.uuid), ['a']);
    expect(found.single.latitude, 41.3);
    expect(found.single.birthday, DateTime.utc(1996, 1, 1));
  });
}