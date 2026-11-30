import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/data/people_api.dart';

void main() {
  test('status 200 with {"error": "down"} throws ApiException', () {
    final api = PeopleApi(
      client: MockClient((request) async => http.Response('{"error": "down"}', 200)),
    );

    expect(api.getPeople(seed: 'lab12'), throwsA(isA<ApiException>()));
  });

  test('status 500 throws ApiException', () {
    final api = PeopleApi(client: MockClient((_) async => http.Response('oops', 500)));

    expect(api.getPeople(seed: 'lab12'), throwsA(isA<ApiException>()));
  });

  test('a body that is not JSON throws ApiException', () {
    final api = PeopleApi(client: MockClient((_) async => http.Response('<html>', 200)));

    expect(api.getPeople(seed: 'lab12'), throwsA(isA<ApiException>()));
  });
}