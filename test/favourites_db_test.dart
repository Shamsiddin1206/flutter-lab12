import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' show join;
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

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await FavouritesDb.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
  });

  tearDown(() => db.close());

  test('all() returns newest first, and adding the same person twice keeps count at 2', () async {
    await db.add(person('a'), savedAt: DateTime(2026, 1, 1));
    await db.add(person('b'), savedAt: DateTime(2026, 1, 2));

    expect((await db.all()).map((p) => p.uuid), ['b', 'a']);

    await db.add(person('a'));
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

  test('updateNote stores a note and an empty note clears it', () async {
    await db.add(person('a'));
    await db.updateNote('a', 'Met at Startup Week');
    expect((await db.all()).single.note, 'Met at Startup Week');

    await db.updateNote('a', '   ');
    expect((await db.all()).single.note, isNull);
  });

  test('onUpgrade: a version 1 database keeps its rows and gets the note column', () async {
    // A real temp FILE, because an in-memory DB disappears when closed.
    final dir = await Directory.systemTemp.createTemp('pb_migration');
    final path = join(dir.path, 'people_book.db');

    // 1. Pretend to be the OLD app: version 1 table (no note) with one row.
    final v1 = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (oldDb, _) => oldDb.execute('''
          CREATE TABLE favourites (
            uuid TEXT PRIMARY KEY, first_name TEXT NOT NULL, last_name TEXT NOT NULL,
            email TEXT NOT NULL, phone TEXT NOT NULL, city TEXT NOT NULL,
            country TEXT NOT NULL, postcode TEXT NOT NULL, nat TEXT NOT NULL,
            age INTEGER NOT NULL, thumbnail TEXT NOT NULL, picture TEXT NOT NULL,
            birthday TEXT NOT NULL, latitude REAL NOT NULL, longitude REAL NOT NULL,
            id_value TEXT, saved_at INTEGER NOT NULL
          )'''),
      ),
    );
    final oldRow = person('old').toMap()..remove('note');
    await v1.insert('favourites', {...oldRow, 'saved_at': 1});
    await v1.close();

    final upgraded = await FavouritesDb.open(factory: databaseFactoryFfi, path: path);
    expect((await upgraded.all()).map((p) => p.uuid), ['old']); // row survived
    await upgraded.updateNote('old', 'still here');              // new column works
    expect((await upgraded.all()).single.note, 'still here');

    await upgraded.close();
    await dir.delete(recursive: true);
  });
}