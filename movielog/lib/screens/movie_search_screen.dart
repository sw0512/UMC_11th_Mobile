import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../view_models/movie_search_view_model.dart';
import '../widgets/tmdb_movie_card.dart';
import '../widgets/movielog_button.dart';

class MovieSearchScreen extends StatefulWidget {
  const MovieSearchScreen({super.key});
  @override
  State<MovieSearchScreen> createState() => _MovieSearchScreenState();
}

class _MovieSearchScreenState extends State<MovieSearchScreen> {
  final _query = TextEditingController();
  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<MovieSearchViewModel>().search(_query.text);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MovieSearchViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('영화 검색')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              key: const Key('movie-search-query'),
              controller: _query,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: '검색어',
                hintText: '영화 제목을 입력하세요',
                suffixIcon: IconButton(
                  tooltip: '검색',
                  onPressed: _submit,
                  icon: const Icon(Icons.search),
                ),
              ),
            ),
          ),
          Expanded(
            child: vm.movies.isEmpty
                ? (vm.loading
                      ? const Center(child: CircularProgressIndicator())
                      : vm.error != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(vm.error!),
                              MovieLogButton(
                                label: '다시 시도',
                                onPressed: vm.next,
                              ),
                            ],
                          ),
                        )
                      : Center(
                          child: Text(
                            vm.query.isEmpty ? '검색어를 입력해 주세요.' : '검색 결과가 없어요.',
                          ),
                        ))
                : ListView(
                    children: [
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.48,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 16,
                            ),
                        itemCount: vm.movies.length,
                        itemBuilder: (c, i) =>
                            TmdbMovieCard(movie: vm.movies[i]),
                      ),
                      if (vm.error != null) Text(vm.error!),
                      if (vm.hasMore || vm.error != null)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: MovieLogButton(
                            label: vm.error == null ? '더 보기' : '다시 시도',
                            isLoading: vm.loading,
                            onPressed: vm.loading ? null : vm.next,
                          ),
                        )
                      else
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            '마지막 결과입니다.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }
}
