/// One person from randomuser.me, flattened into a single class.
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
  final DateTime birthday;
  final double latitude;
  final double longitude;
  final String? idValue;

  String get fullName => '$firstName $lastName';

  factory Person.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as Map<String, dynamic>;
    final location = json['location'] as Map<String, dynamic>;
    final coordinates = location['coordinates'] as Map<String, dynamic>;
    final picture = json['picture'] as Map<String, dynamic>;
    final dob = json['dob'] as Map<String, dynamic>;
    final id = json['id'] as Map<String, dynamic>?;

    return Person(
      uuid: (json['login'] as Map<String, dynamic>)['uuid'] as String,
      firstName: name['first'] as String,
      lastName: name['last'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      city: location['city'] as String,
      country: location['country'] as String,
      postcode: location['postcode'].toString(),
      nat: json['nat'] as String,
      age: dob['age'] as int,
      thumbnail: picture['thumbnail'] as String,
      picture: picture['large'] as String,
      birthday: DateTime.parse(dob['date'] as String),
      latitude: _toDouble(coordinates['latitude']),
      longitude: _toDouble(coordinates['longitude']),
      idValue: id?['value'] as String?,
    );
  }

  static double _toDouble(Object? value) => double.parse(value.toString());

  // SQLite only has NULL, INTEGER, REAL, TEXT, BLOB: no bool, no DateTime.
  Map<String, Object?> toMap() => {
        'uuid': uuid,
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'phone': phone,
        'city': city,
        'country': country,
        'postcode': postcode,
        'nat': nat,
        'age': age,
        'thumbnail': thumbnail,
        'picture': picture,
        // T16: DateTime -> ISO-8601 TEXT in UTC, e.g. "1992-03-08T15:13:16.688Z"
        'birthday': birthday.toUtc().toIso8601String(),
        'latitude': latitude,   // REAL
        'longitude': longitude, // REAL
        'id_value': idValue,    // TEXT, may be NULL
      };

  factory Person.fromMap(Map<String, Object?> row) => Person(
        uuid: row['uuid'] as String,
        firstName: row['first_name'] as String,
        lastName: row['last_name'] as String,
        email: row['email'] as String,
        phone: row['phone'] as String,
        city: row['city'] as String,
        country: row['country'] as String,
        postcode: row['postcode'] as String,
        nat: row['nat'] as String,
        age: row['age'] as int,
        thumbnail: row['thumbnail'] as String,
        picture: row['picture'] as String,
        birthday: DateTime.parse(row['birthday'] as String),
        latitude: (row['latitude'] as num).toDouble(),
        longitude: (row['longitude'] as num).toDouble(),
        idValue: row['id_value'] as String?,
      );
}