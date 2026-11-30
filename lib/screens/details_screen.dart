import 'package:material_ui/material_ui.dart';

import '../models/person.dart';
import '../widgets/favourite_star.dart';
import '../widgets/person_avatar.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(person.fullName),
        actions: [FavouriteStar(person: person)],
      ),
      body: PersonDetails(person: person),
    );
  }
}

class PersonDetails extends StatelessWidget {
  const PersonDetails({super.key, required this.person, this.footer = const []});

  final Person person;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    final b = person.birthday.toLocal();
    final birthday = '${b.year}-${_two(b.month)}-${_two(b.day)}';

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 24),
      children: [
        Center(child: PersonAvatar(url: person.picture, size: 128)),
        const SizedBox(height: 16),
        Center(
          child: Text(person.fullName, style: Theme.of(context).textTheme.headlineSmall),
        ),
        const SizedBox(height: 16),
        _row(Icons.email_outlined, 'Email', person.email),
        _row(Icons.phone_outlined, 'Phone', person.phone),
        _row(Icons.home_outlined, 'Address',
            '${person.city}, ${person.country}, ${person.postcode}'),
        _row(Icons.cake_outlined, 'Birthday', '$birthday (age ${person.age})'),
        _row(Icons.place_outlined, 'Coordinates',
            '${person.latitude.toStringAsFixed(4)}, ${person.longitude.toStringAsFixed(4)}'),
        _row(Icons.flag_outlined, 'Nationality', person.nat),
        if (person.idValue != null) _row(Icons.badge_outlined, 'ID', person.idValue!),
        ...footer,
      ],
    );
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  Widget _row(IconData icon, String label, String value) => ListTile(
        leading: Icon(icon),
        title: Text(value),
        subtitle: Text(label),
      );
}