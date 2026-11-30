import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../view_models/favorites_view_model.dart';
import '../data/models/tmdb_movie_dto.dart';

class FavoriteButton extends StatefulWidget {
  const FavoriteButton({super.key, required this.movie});
  final TmdbMovieDto movie;
  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<FavoritesViewModel>().check(widget.movie.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FavoritesViewModel>();
    final id = widget.movie.id;
    final loading = vm.busy.contains(id);
    final value = vm.states[id];
    return OutlinedButton.icon(
      onPressed: loading
          ? null
          : () async {
              await vm.toggle(id, movie: widget.movie);
              if (!context.mounted) return;
              final error = vm.errors[id];
              if (error != null) {
                ScaffoldMessenger.of(context)
                  ..clearSnackBars()
                  ..showSnackBar(SnackBar(content: Text(error)));
              }
            },
      icon: loading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(value == true ? Icons.bookmark : Icons.bookmark_border),
      label: Text(
        value == null
            ? '즐겨찾기 다시 확인'
            : value
            ? '즐겨찾기 해제'
            : '즐겨찾기',
      ),
    );
  }
}
