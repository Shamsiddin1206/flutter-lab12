# Lab 12 – People Book notes

## Part 1

**Q1. Same seed twice / no seed twice?**
With seed=lab12 both runs gave the same people:
- run 1: Douglas Cruz, Ibralina da Mata, ایلیا قاسمی
- run 2: Douglas Cruz, Ibralina da Mata, ایلیا قاسمی

Without a seed every run gave different people:
- run 1: Nurdan Ertepınar, Léonard Richard, Emiliano Ballesteros
- run 2: Petra Hillestad, Kabir Taj, Irma Hall

A seed makes the random generator repeatable. Without it, page 2 is not the
continuation of page 1 (just new random people), and tests could never expect
the same result twice.

**Q2. In people.json:**
- Nested two levels deep: `location.coordinates` (also `location.street`)
- A number sent as a string: `location.coordinates.latitude`, e.g. "-69.8246"
- Unique id for a person: `login.uuid`

**Q3. postcode types with nat=us,gb,nl (20 people, seed=lab12):**
- US → `int` (42973, 42091, 34305, 37577, 30267)
- GB → `String` ("I8O 2PS", "EH5 2SL", "T0N 0BA", ...)
- NL → `String` ("7032 UG", "3414 KM", "1740 WW", ...)

One field has two types depending on the country, so `as String` and
`as int` would both crash sooner or later. The model uses `toString()`.

**Q4. gender=female with a seed:**
Result: Douglas (male), Ibralina (female), ایلیا (male), Kenan (male),
Morgane (female), Elvan (female), Giorgio (male), Dragica (female),
Nora (female), Vickie (female).

The filter was NOT respected: 4 of 10 are male. The first three people are
the same as the plain seed=lab12 request, so the seed decides the people and
gender is ignored. (In Q3, nat WAS respected together with the seed: only
US, GB and NL people came back.) So you can't assume every filter works with
a seed; you have to check each one. The app only combines the seed with nat,
which works.

**Q5. info has no total:**
info = {seed: lab12, results: 10, page: 1, version: 1.4}. There is no total,
so we never know which page is the last one, and "Load more" always stays
visible. The generator never runs out of people, so paging is tracked with
seed + page instead of skip + total.

## Part 2

**Q1. latitude arrives as "-69.8246". What does `as double` do?**
It throws a TypeError at runtime ("String is not a subtype of double"),
because `as` only checks the type, it does not convert. The right call is
`double.parse(value.toString())`.

**Q2. Why ignore login.password and the hashes?**
Every key you parse is a place where the app can crash if the API changes.
Keys you never read cannot break you. Data you don't need (especially
passwords) should not be kept in memory or saved. We don't even request it
(inc=).

## Part 3

**Q1. Retry keeps the seed, pull to refresh changes it. Why?**
Retry means "that attempt failed, do it again", so the user expects the same
list they were about to see. Refresh means "show me something new", and a new
seed is the only way to get new people from this API.

**Q2. Lab 11 needed a second request for details, this lab does not. Why?**
DummyJSON's list returned short items, and the full data needed GET /item/{id}.
randomuser.me returns every field of every person in the list response, and
it has no "get one person by id" endpoint. So we pass the Person object
to the details screen.

## Part 4

**Q1. Belongs in shared_preferences or not?**
- Theme: belongs, one small bool read at startup.
- Login token: does NOT belong, prefs is a plain unencrypted file → use
  flutter_secure_storage (Android Keystore).
- 500 favourite people: does NOT belong, structured records we sort, search
  and count → a database.
- Last seed: belongs, one small string.

**Q2. Misspell a key in one getter.**
The compiler says nothing, a key is just a String. The getter reads a key
that was never written, gets null and returns the default. The user changes
the setting, and after a restart it is back to the default. A silent bug.

**Q3. Where are the values stored?**
File: /data/data/com.example.people_book/shared_prefs/FlutterSharedPreferences.xml
(read with `adb exec-out run-as com.example.people_book cat shared_prefs/FlutterSharedPreferences.xml`)

    <map>
        <string name="flutter.seed">1796019193119</string>
        <boolean name="flutter.dark_mode" value="true" />
    </map>

It is an XML file. Every key gets the prefix "flutter." (my key "seed" is
stored as "flutter.seed"), and each value is stored with its type (string,
boolean, long). page_size and nationalities are missing because I never
changed them: defaults are not written, the getter returns them when the
key is null.

**Q4. Uninstall and install again.**
All settings are gone: the app starts with the default theme, 20 per page,
all nationalities and a new seed (so different people). Uninstalling deletes
the app's whole data folder, including the shared_prefs file and the
database, so the favourites are gone too. Settings that must survive a
reinstall would need a server or a backup.

## Part 5

**T16: my choice for birthday:** TEXT with ISO-8601 in UTC
("1992-03-08T15:13:16.688Z"). It is readable in the database, sorts correctly
as text, and DateTime.parse reads it back exactly. The other new columns:
latitude and longitude are REAL, id_value is nullable TEXT.
(My phone never had an older version of the database, so the first install
of Part 5 created the full table and no uninstall was needed.)

**Q1. Search with the text interpolated into the SQL, search O'Brien.**
The SQL becomes `... LIKE '%O'Brien%'`: the apostrophe closes the string
early and SQLite throws "DatabaseException: near "Brien": syntax error".
Worse, crafted input could change the query itself (SQL injection).
With whereArgs the SQL text stays `first_name LIKE ? OR last_name LIKE ?`
and the value is bound separately as data, so any character is safe.
My test `search("O'Bri")` proves it works.

**Q2. After T16 an existing install fails with "no such column". Why?**
onCreate runs only when the DB file does not exist. A phone that already had
the old file never runs the new CREATE TABLE, so the new columns are missing.
Two fixes: (a) uninstall / clear app data so onCreate runs again, or
(b) raise the database version and ALTER the table in onUpgrade.
Only (b) is acceptable for real users, because (a) deletes all their data.
That is what I did in T19: version 2 + `ALTER TABLE favourites ADD COLUMN note TEXT`.

**Q3. Why store the whole person and not only the uuid?**
The API cannot return one person by uuid and stores nothing. With only the
uuid, the favourites screen would have nothing to show, and nothing would
work offline.

**Q4. SELECT nat, COUNT(*) FROM favourites GROUP BY nat**
Ran on a copy of the phone's database (pulled with
`adb exec-out run-as com.example.people_book cat databases/people_book.db`):

| nat | COUNT(*) |
|-----|----------|
| CH  | 1        |
| DE  | 1        |
| FI  | 2        |

GROUP BY puts the rows into one group per nationality and COUNT(*) counts the
rows in each group, so SQLite does the counting and Dart doesn't have to.

**T19 migration check:** the people starred under database version 1 were
still there after upgrading to version 2 without uninstalling, and notes
could be added to them. onUpgrade kept every row.

## Checkpoint questions

**1. Trace one person from the HTTP response to a favourites row, and back
onto the screen after a restart with no network.**
- `lib/data/people_api.dart`: the response body (String) → `jsonDecode` →
  `Map<String, dynamic>`.
- `lib/models/people_page.dart` + `person.dart`: `PeoplePage.fromJson` reads
  `results`, and `Person.fromJson` flattens each nested Map into one `Person`.
- `lib/cubit/people_cubit.dart`: `List<Person>` inside the `PeopleLoaded`
  state → drawn by `PeopleScreen` / `PersonTile`.
- Star tap → `lib/cubit/favourites_cubit.dart` `toggle()` →
  `lib/data/favourites_db.dart` `add()`: `Person.toMap()` →
  `Map<String, Object?>` → one row in the table `favourites`.
- Restart with no network: `main.dart` opens the database →
  `FavouritesCubit.load()` → `FavouritesDb.all()` returns rows
  (`List<Map<String, Object?>>`) → `Person.fromMap` → `FavouritesLoaded`
  state → `FavouritesScreen`. The network is never used on the way back.

**2. Network, shared_preferences and SQLite: one thing each, and why not
in the other two.**
- Network: fresh people. They come from a generator we don't own; keeping
  them all in prefs or SQLite would be stale data and wasted space.
- shared_preferences: theme, page size, nationalities and seed. A few small
  values read at start-up; a table would be overkill, and the API cannot
  store anything.
- SQLite: favourite people. Structured records that we sort, search and
  count; prefs has no queries, and the API is read-only with no get-by-id.

**3. What do seed and page do together, and why does the app save the seed?**
The seed picks one fixed, endless sequence of people, and the page picks a
slice of it (page × results). Together they make paging consistent: page 2
really continues page 1. The app saves the seed so that after a restart the
user sees the same people, not a new random list.

**4. When does onCreate run and when does onUpgrade run? What does a user
lose if the fix for a schema change is to reinstall the app?**
onCreate runs once, when the database file does not exist (first install or
cleared data). onUpgrade runs when the file exists with a lower version than
the code asks for. If the fix is "reinstall", the user loses every favourite,
every note and every setting.

**5. Why must every value in a query go through `?`, and why are preference
keys constants? Give the bug each rule prevents.**
`?` sends the value separately from the SQL text, which prevents SQL
injection and the broken-quote crash (searching O'Brien gives a syntax
error). Constant keys prevent the silent typo bug: a misspelled key still
compiles, reads null and returns the default, so the setting looks like it
was never saved.