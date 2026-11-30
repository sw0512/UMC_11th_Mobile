import 'package:flutter/foundation.dart';

import '../data/services/tmdb_movie_service.dart';
import '../data/models/tmdb_movie_dto.dart';

class MovieSearchViewModel extends ChangeNotifier {
  MovieSearchViewModel(this.service);
  final TmdbMovieService service;
  String query = '';
  List<TmdbMovieDto> movies = const [];
  bool loading = false;
  String? error;
  int page = 0;
  int totalPages = 0;
  int _generation = 0;
  bool _disposed = false;
  bool get hasMore => page < totalPages && page < 500;
  Future<void> search(String value) async {
    query = value.trim();
    _generation++;
    movies = const [];
    page = 0;
    totalPages = 0;
    loading = false;
    error = null;
    if (query.isEmpty) {
      notifyListeners();
      return;
    }
    await next();
  }

  Future<void> next() async {
    if (_disposed || loading || query.isEmpty || (page > 0 && !hasMore)) return;
    final g = _generation;
    final nextPage = page + 1;
    final request = query;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await service.searchMovies(request, page: nextPage);
      if (_disposed || g != _generation) return;
      final ids = movies.map((m) => m.id).toSet();
      movies = [...movies, ...result.results.where((m) => ids.add(m.id))];
      page = result.page;
      totalPages = result.totalPages;
    } catch (_) {
      if (!_disposed && g == _generation) {
        error = '검색 결과를 불러오지 못했어요. 다시 시도해 주세요.';
      }
    } finally {
      if (!_disposed && g == _generation) {
        loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
