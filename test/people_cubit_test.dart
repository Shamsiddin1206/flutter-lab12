import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/cubit/people_cubit.dart';
import 'package:people_book/data/people_api.dart';

void main() {
  final fixture = File('test/fixtures/people.json').readAsStringSync();

  // The real server says the body is UTF-8, so the fake one must say it too.
  // Without this header http.Response uses Latin-1 and crashes on names
  // written in other alphabets.
  const jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

  blocTest<PeopleCubit, PeopleState>(
    'load() emits Loading then Loaded',
    build: () => PeopleCubit(
      PeopleApi(
        client: MockClient((_) async => http.Response(fixture, 200, headers: jsonHeaders)),
      ),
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
    ),
    act: (cubit) => cubit.load(),
    expect: () => [isA<PeopleLoading>(), isA<PeopleError>()],
  );
}