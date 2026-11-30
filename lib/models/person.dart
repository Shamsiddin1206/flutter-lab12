class Person {
  const Person({
    required this.uuid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.city,
    required this.country,
    required this.postcode,
    required this.nat,
    required this.age,
    required this.thumbnail,
    required this.picture,
    // T4
    required this.birthday,
    required this.latitude,
    required this.longitude,
    this.idValue,
  });

  final String uuid;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String city;
  final String country;
  final String postcode;
  final String nat;
  final int age;
  final String thumbnail;
  final String picture;

  // T4: extra fields
  final DateTime birthday;
  final double latitude;
  final double longitude;
  final String? idValue; // some nationalities send id.value = null

  String get fullName => '$firstName $lastName';

  factory Person.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as Map<String, dynamic>; // 1. flatten on purpose
    final location = json['location'] as Map<String, dynamic>;
    final coordinates = location['coordinates'] as Map<String, dynamic>;
    final picture = json['picture'] as Map<String, dynamic>;
    final dob = json['dob'] as Map<String, dynamic>;
    final id = json['id'] as Map<String, dynamic>?;

    return Person(
      uuid: (json['login'] as Map<String, dynamic>)['uuid'] as String, // 2. identity
      firstName: name['first'] as String,
      lastName: name['last'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      city: location['city'] as String,
      country: location['country'] as String,
      postcode: location['postcode'].toString(), // 3. int OR String -> String
      nat: json['nat'] as String,
      age: dob['age'] as int,
      thumbnail: picture['thumbnail'] as String,
      picture: picture['large'] as String,
      // T4
      birthday: DateTime.parse(dob['date'] as String),
      latitude: _toDouble(coordinates['latitude']),
      longitude: _toDouble(coordinates['longitude']),
      idValue: id?['value'] as String?,
    );
  }

  static double _toDouble(Object? value) => double.parse(value.toString());
}