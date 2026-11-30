import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const pageSizes = [10, 20, 50];
  static const nationalityCodes = ['AU', 'BR', 'CA', 'DE', 'DK', 'ES', 'FR', 'GB', 'NL', 'TR', 'US'];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, settings) => ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            SwitchListTile(
              title: const Text('Dark mode'),
              value: settings.darkMode,
              onChanged: cubit.setDarkMode,
            ),
            const Divider(),
            const ListTile(title: Text('People per page')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<int>(
                segments: [
                  for (final size in pageSizes)
                    ButtonSegment(value: size, label: Text('$size')),
                ],
                selected: {settings.pageSize},
                onSelectionChanged: (selection) => cubit.setPageSize(selection.first),
              ),
            ),
            const Divider(),
            const ListTile(
              title: Text('Nationalities'),
              subtitle: Text('None selected = all nationalities'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final code in nationalityCodes)
                    FilterChip(
                      label: Text(code),
                      selected: settings.nationalities.contains(code),
                      onSelected: (_) => cubit.toggleNationality(code),
                    ),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.restore),
                label: const Text('Reset to defaults'),
                onPressed: () async {
                  final people = context.read<PeopleCubit>();
                  await cubit.reset();
                  // Reset also forgets the seed, so always reload the list.
                  await people.load();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}