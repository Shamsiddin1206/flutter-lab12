import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/people_screen.dart';

Future<void> main() async {
  // 4. Plugins talk to Android/iOS, so the binding must exist first.
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance(); // loads all values once
  runApp(PeopleBookApp(api: PeopleApi(), settings: SettingsStore(prefs)));
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({super.key, required this.api, required this.settings});

  final PeopleApi api;
  final SettingsStore settings;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: api),
        RepositoryProvider.value(value: settings),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => SettingsCubit(context.read<SettingsStore>())),
          BlocProvider(
            create: (context) =>
                PeopleCubit(context.read<PeopleApi>(), context.read<SettingsStore>())..load(),
          ),
        ],
        // T14: when page size or nationalities change, reload the list.
        child: BlocListener<SettingsCubit, Settings>(
          listenWhen: (prev, next) =>
              prev.pageSize != next.pageSize ||
              !listEquals(prev.nationalities, next.nationalities),
          listener: (context, _) => context.read<PeopleCubit>().load(),
          // T13: MaterialApp.themeMode follows the Cubit.
          child: BlocBuilder<SettingsCubit, Settings>(
            buildWhen: (prev, next) => prev.darkMode != next.darkMode,
            builder: (context, s) => MaterialApp(
              title: 'People Book',
              theme: ThemeData(colorSchemeSeed: Colors.indigo),
              darkTheme: ThemeData(colorSchemeSeed: Colors.indigo, brightness: Brightness.dark),
              themeMode: s.darkMode ? ThemeMode.dark : ThemeMode.light,
              home: const PeopleScreen(),
            ),
          ),
        ),
      ),
    );
  }
}