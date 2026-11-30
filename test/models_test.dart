import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('the fixture parses into three people with String postcodes and double coordinates', () {
    final raw = File('test/fixtures/people.json').readAsStringSync();
    final page = PeoplePage.fromJson(jsonDecode(raw) as Map<String, dynamic>);

    expect(page.people, hasLength(3));
    for (final person in page.people) {
      expect(person.postcode, isA<String>());
      expect(person.latitude, isA<double>());
      expect(person.longitude, isA<double>());
      expect(person.uuid, isNotEmpty);
    }
  });

  test('a numeric postcode and a null id.value do not crash', () {
    final json = <String, dynamic>{
      'name': {'title': 'Mr', 'first': 'Test', 'last': 'Person'},
      'location': {
        'city': 'Tashkent',
        'country': 'Uzbekistan',
        'postcode': 12345, // a number, not a string
        'coordinates': {'latitude': '-69.8246', 'longitude': '134.8719'},
      },
      'email': 'test@example.com',
      'login': {'uuid': 'abc-123'},
      'dob': {'date': '1990-01-02T03:04:05.000Z', 'age': 36},
      'phone': '123',
      'id': {'name': '', 'value': null}, // null value
      'picture': {'large': 'l.jpg', 'medium': 'm.jpg', 'thumbnail': 't.jpg'},
      'nat': 'TR',
    };

    final person = Person.fromJson(json);

    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.latitude, closeTo(-69.8246, 1e-9));
  });
}