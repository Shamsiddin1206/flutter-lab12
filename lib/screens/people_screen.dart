import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/people_cubit.dart';
import '../models/person.dart';
import '../widgets/favourite_star.dart';
import '../widgets/person_tile.dart';
import 'details_screen.dart';
import 'favourites_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('People'),
        actions: [
          IconButton(
            tooltip: 'Favourites',
            icon: const Icon(Icons.star_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const FavouritesScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      // The screen only DRAWS states. It never calls the API itself.
      body: BlocBuilder<PeopleCubit, PeopleState>(
        builder: (context, state) => switch (state) {
          PeopleLoading() => const Center(child: CircularProgressIndicator()),
          PeopleError(:final message) => _ErrorView(message: message),
          final PeopleLoaded loaded => _PeopleList(state: loaded),
        },
      ),
    );
  }
}

class _PeopleList extends StatelessWidget {
  const _PeopleList({required this.state});
  final PeopleLoaded state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PeopleCubit>();
    return RefreshIndicator(
      onRefresh: cubit.refresh, // T9: new seed -> new people
      child: ListView.builder(
        itemCount: state.people.length + 1, // +1 for the "Load more" row
        itemBuilder: (context, index) {
          if (index == state.people.length) {
            return _LoadMoreButton(shown: state.people.length, loading: state.loadingMore);
          }
          final person = state.people[index];
          return PersonTile(
            person: person,
            trailing: FavouriteStar(person: person),
            onTap: () => _openDetails(context, person),
          );
        },
      ),
    );
  }

  void _openDetails(BuildContext context, Person person) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => DetailsScreen(person: person)),
    );
  }
}

class _LoadMoreButton extends StatelessWidget {
  const _LoadMoreButton({required this.shown, required this.loading});
  final int shown;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: loading
            ? const CircularProgressIndicator()
            : OutlinedButton(
                onPressed: () => context.read<PeopleCubit>().loadMore(),
                child: Text('Load more ($shown shown)'),
              ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              // Retry = load() with the same stored seed -> the same people.
              onPressed: () => context.read<PeopleCubit>().load(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}