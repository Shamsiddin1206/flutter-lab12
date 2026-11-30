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