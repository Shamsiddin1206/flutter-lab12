import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class FavouriteStar extends StatelessWidget {
  const FavouriteStar({super.key, required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<FavouritesCubit, FavouritesState, bool>(
      selector: (state) => state is FavouritesLoaded && state.isFavourite(person.uuid),
      builder: (context, isFavourite) => IconButton(
        tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites',
        icon: Icon(isFavourite ? Icons.star : Icons.star_border),
        color: isFavourite ? Colors.amber : null,
        onPressed: () => context.read<FavouritesCubit>().toggle(person),
      ),
    );
  }
}