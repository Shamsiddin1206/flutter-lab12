import 'package:material_ui/material_ui.dart';

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.url, this.size = 48});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(Icons.person, size: size * 0.6);
    return CircleAvatar(
      radius: size / 2,
      child: ClipOval(
        child: Image.network(
          url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => fallback,
        ),
      ),
    );
  }
}