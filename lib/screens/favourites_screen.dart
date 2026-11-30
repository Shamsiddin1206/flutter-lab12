import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import '../widgets/favourite_star.dart';
import '../widgets/person_tile.dart';
import 'details_screen.dart';

/// T18: count, search, newest first, swipe to delete. Works offline.
class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<FavouritesCubit>().search(''); // start with an empty search
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) {
        final count = state is FavouritesLoaded ? state.count : 0;
        return Scaffold(
          appBar: AppBar(title: Text('Favourites ($count)')),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  controller: _search,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search by first or last name',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: context.read<FavouritesCubit>().search,
                ),
              ),
              Expanded(child: _body(context, state)),
            ],
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, FavouritesState state) {
    return switch (state) {
      FavouritesLoading() => const Center(child: CircularProgressIndicator()),
      FavouritesError(:final message) => Center(child: Text(message)),
      FavouritesLoaded(:final people, :final query) when people.isEmpty => Center(
          child: Text(query.isEmpty ? 'No favourites yet. Tap a star.' : 'Nobody matches "$query".'),
        ),
      FavouritesLoaded(:final people) => ListView.builder(
          itemCount: people.length,
          itemBuilder: (context, index) => _row(context, people[index]),
        ),
    };
  }

  Widget _row(BuildContext context, Person person) {
    return Dismissible(
      key: ValueKey(person.uuid), // tells Flutter WHICH row was swiped
      direction: DismissDirection.endToStart,
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Icon(Icons.delete_outline),
      ),
      onDismissed: (_) {
        context.read<FavouritesCubit>().remove(person.uuid);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('${person.fullName} removed')));
      },
      child: PersonTile(
        person: person,
        trailing: FavouriteStar(person: person),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => DetailsScreen(person: person)),
        ),
      ),
    );
  }
}