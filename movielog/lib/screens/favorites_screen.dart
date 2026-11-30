import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../view_models/favorites_view_model.dart';
import '../widgets/tmdb_movie_card.dart';
import '../widgets/movielog_button.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<FavoritesViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FavoritesViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('내 즐겨찾기'), centerTitle: true),
      body: vm.phase == FavoritesPhase.loading
          ? const Center(child: CircularProgressIndicator())
          : vm.phase == FavoritesPhase.error
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(vm.message ?? '목록을 불러오지 못했어요.'),
                  MovieLogButton(label: '다시 시도', onPressed: vm.load),
                ],
              ),
            )
          : vm.items.isEmpty
          ? const Center(child: Text('아직 즐겨찾기한 영화가 없어요.'))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.48,
                crossAxisSpacing: 12,
                mainAxisSpacing: 16,
              ),
              itemCount: vm.items.length,
              itemBuilder: (c, i) {
                final item = vm.items[i];
                final movie = vm.movieCache[item.movieId];
                return InkWell(
                  onTap: () async {
                    await context.push('/movies/${item.movieId}', extra: movie);
                    if (mounted) await vm.load();
                  },
                  child: IgnorePointer(
                    child: movie != null
                        ? TmdbMovieCard(movie: movie)
                        : Card(
                            child: Center(
                              child: Text(
                                '영화 #${item.movieId}\n영화 정보를 불러오지 못했어요.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                  ),
                );
              },
            ),
    );
  }
}
