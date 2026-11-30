import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('an empty store gives the defaults', () async {
    final store = SettingsStore(await SharedPreferences.getInstance());

    expect(store.darkMode, isFalse);
    expect(store.pageSize, 20);
    expect(store.nationalities, isEmpty);
  });

  test('values written by one store are read back by a second store', () async {
    final first = SettingsStore(await SharedPreferences.getInstance());
    await first.setPageSize(50);
    await first.setNationalities(['GB', 'US']);

    // A brand-new store = the app after a restart.
    final second = SettingsStore(await SharedPreferences.getInstance());
    expect(second.pageSize, 50);
    expect(second.nationalities, ['GB', 'US']);
  });

  test('the seed stays the same; reset() forgets it', () async {
    final store = SettingsStore(await SharedPreferences.getInstance());
    final seed = store.seed;
    expect(store.seed, seed); // same value on the second read

    await store.setPageSize(10);
    await store.reset();
    expect(store.pageSize, 20); // back to default
    expect((await SharedPreferences.getInstance()).getString('seed'), isNull);
  });
}