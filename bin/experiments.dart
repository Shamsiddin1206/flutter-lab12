// ignore_for_file: avoid_print
import 'dart:convert';
import 'package:http/http.dart' as http;

Future<void> main() async {
  print('=== Q1: same seed twice ===');
  print(await _names({'results': '3', 'seed': 'lab12'}));
  print(await _names({'results': '3', 'seed': 'lab12'}));

  print('\n=== Q1: no seed twice ===');
  print(await _names({'results': '3'}));
  print(await _names({'results': '3'}));

  print('\n=== Q3: postcode types for nat=us,gb,nl ===');
  final mixed = await _fetch({'results': '20', 'nat': 'us,gb,nl', 'seed': 'lab12'});
  for (final p in mixed['results'] as List) {
    final pc = p['location']['postcode'];
    print('${p['nat']}  ${pc.runtimeType}  $pc');
  }

  print('\n=== Q4: gender=female + seed ===');
  final female = await _fetch({'results': '10', 'seed': 'lab12', 'gender': 'female'});
  for (final p in female['results'] as List) {
    print('${p['name']['first']}  ${p['gender']}');
  }

  print('\n=== Q5: info ===');
  print(female['info']);
}

Future<Map<String, dynamic>> _fetch(Map<String, String> query) async {
  final response = await http.get(Uri.https('randomuser.me', '/api/1.4/', query));
  return jsonDecode(response.body) as Map<String, dynamic>;
}

Future<String> _names(Map<String, String> query) async {
  final json = await _fetch(query);
  return (json['results'] as List)
      .map((p) => '${p['name']['first']} ${p['name']['last']}')
      .join(', ');
}