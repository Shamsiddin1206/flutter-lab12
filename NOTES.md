# Lab 12 – People Book notes

## Part 1

**Q1. Same seed twice / no seed twice?**
With seed=lab12 both runs gave the same people: <paste names>.
Without a seed every run gave different people: <paste names>.
A seed makes the random generator repeatable. Without it, page 2 is not the
continuation of page 1 (just new random people), and tests could never expect
the same result twice.

**Q2. In people.json:**
- Nested two levels deep: `location.coordinates` (also `location.street`)
- A number sent as a string: `location.coordinates.latitude`, e.g. "-69.8246"
- Unique id for a person: `login.uuid`

**Q3. postcode types with nat=us,gb,nl:**
<paste output> → I saw `int` and `String`. One field can have two types,
so the model must accept both (toString()).

**Q4. gender=female with a seed:**
<paste output> → the filter <was / was not> respected. A filter changes the
result set, so the app must send the same seed AND the same filters for every page.

**Q5. info has no total:**
info only has seed, results, page and version. We never know the last page,
so "Load more" always stays visible. The generator never runs out of people.

## Part 2

**Q1. latitude arrives as "-69.8246". What does `as double` do?**
It throws a TypeError at runtime ("String is not a subtype of double"),
because `as` only checks the type, it does not convert. The right call is
`double.parse(value.toString())`.

**Q2. Why ignore login.password and the hashes?**
Every key you parse is a place where the app can crash if the API changes.
Keys you never read cannot break you. Data you don't need (especially
passwords) should not be kept in memory or saved. We don't even request it (inc=).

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

**Q3. Device Explorer.**
/data/data/com.example.people_book/shared_prefs/FlutterSharedPreferences.xml
It is an XML file. Every key has the prefix "flutter.", e.g.
<boolean name="flutter.dark_mode" value="true" />  <paste what you saw>

**Q4. Uninstall and install again.**
All settings were gone (defaults and a new seed), because uninstalling deletes
the app's data folder, including the prefs file. <confirm on your phone>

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