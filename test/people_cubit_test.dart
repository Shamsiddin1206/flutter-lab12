import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/cubit/people_cubit.dart';
import 'package:people_book/data/people_api.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fixture = File('test/fixtures/people.json').readAsStringSync();
  const jsonHeaders = {'content-type': 'application/json; charset=utf-8'};
  late SettingsStore settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({}); // fake, in-memory preferences
    settings = SettingsStore(await SharedPreferences.getInstance());
  });

  blocTest<PeopleCubit, PeopleState>(
    'load() emits Loading then Loaded',
    build: () => PeopleCubit(
      PeopleApi(
        client: MockClient((_) async => http.Response(fixture, 200, headers: jsonHeaders)),
      ),
      settings,
    ),
    act: (cubit) => cubit.load(),
    expect: () => [isA<PeopleLoading>(), isA<PeopleLoaded>()],
  );

  blocTest<PeopleCubit, PeopleState>(
    'load() emits Loading then Error when the server fails',
    build: () => PeopleCubit(
      PeopleApi(
        client: MockClient((_) async => http.Response('down', 503, headers: jsonHeaders)),
      ),
      settings,
    ),
    act: (cubit) => cubit.load(),
    expect: () => [isA<PeopleLoading>(), isA<PeopleError>()],
  );
}