import 'package:flutter/foundation.dart';

import '../data/models/favorite_dto.dart';
import '../data/models/tmdb_movie_dto.dart';
import '../data/models/api_failure.dart';
import '../data/services/favorite_api_service.dart';
import '../data/services/tmdb_movie_service.dart';
import 'auth_view_model.dart';

enum FavoritesPhase { idle, loading, success, error }

class FavoritesViewModel extends ChangeNotifier {
  FavoritesViewModel(this.service, this.movies, this.auth)
    : _session = auth.sessionVersion {
    auth.addListener(_authChanged);
  }
  final FavoriteApiService service;
  final TmdbMovieService movies;
  final AuthViewModel auth;
  int _session;
  int _generation = 0;
  bool _disposed = false;
  final Map<int, bool> states = {};
  final Set<int> busy = {};
  final Map<int, String> errors = {};
  final Map<int, TmdbMovieDto> movieCache = {};
  List<FavoriteDto> items = const [];
  FavoritesPhase phase = FavoritesPhase.idle;
  String? message;
  bool _current(int v) =>
      !_disposed && auth.isCurrent(v) && auth.status == AuthStatus.signedIn;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _authChanged() {
    if (_session != auth.sessionVersion) {
      _session = auth.sessionVersion;
      _generation++;
      states.clear();
      busy.clear();
      errors.clear();
      items = const [];
      message = null;
      phase = FavoritesPhase.idle;
      _notify();
    }
  }

  Future<void> check(int id) async {
    if (busy.contains(id) || !_current(auth.sessionVersion)) return;
    final v = auth.sessionVersion;
    busy.add(id);
    errors.remove(id);
    _notify();
    try {
      final value = await service.check(id);
      if (_current(v)) states[id] = value;
    } catch (e) {
      await auth.handleFailure(e, v);
      if (_current(v)) errors[id] = ApiFailure.from(e).message;
    } finally {
      if (_current(v)) {
        busy.remove(id);
        _notify();
      }
    }
  }

  Future<void> toggle(int id, {TmdbMovieDto? movie}) async {
    if (busy.contains(id) || !_current(auth.sessionVersion)) return;
    if (!states.containsKey(id)) {
      await check(id);
      return;
    }
    final v = auth.sessionVersion;
    final original = states[id]!;
    busy.add(id);
    errors.remove(id);
    _notify();
    try {
      if (original) {
        await service.remove(id);
        if (!_current(v)) return;
        states[id] = false;
        items = items.where((e) => e.movieId != id).toList();
      } else {
        final added = await service.add(id);
        if (!_current(v)) return;
        states[id] = true;
        items = [...items.where((e) => e.movieId != id), added];
        if (movie != null) movieCache[id] = movie;
      }
    } catch (e) {
      await auth.handleFailure(e, v);
      if (!_current(v)) return;
      final failure = ApiFailure.from(e);
      if (failure.code == 'FAVORITE409_1' || failure.code == 'FAVORITE404_1') {
        try {
          final value = await service.check(id);
          if (_current(v)) states[id] = value;
        } catch (recheck) {
          await auth.handleFailure(recheck, v);
          if (_current(v)) errors[id] = ApiFailure.from(recheck).message;
        }
      } else {
        errors[id] = failure.message;
      }
    } finally {
      if (_current(v)) {
        busy.remove(id);
        _notify();
      }
    }
  }

  Future<void> load() async {
    if (phase == FavoritesPhase.loading || !_current(auth.sessionVersion)) {
      return;
    }
    final g = ++_generation;
    final v = auth.sessionVersion;
    phase = FavoritesPhase.loading;
    message = null;
    _notify();
    try {
      final result = await service.fetchAll();
      if (!_current(v) || g != _generation) return;
      items = result;
      for (final item in result) {
        states[item.movieId] = true;
      }
      // Bound TMDB enrichment to three requests at a time, retaining every favorite on failure.
      for (var i = 0; i < result.length; i += 3) {
        await Future.wait(
          result.skip(i).take(3).map((item) async {
            if (movieCache.containsKey(item.movieId)) return;
            try {
              final movie = await movies.findMovieById(item.movieId);
              if (_current(v) && g == _generation && movie != null) {
                movieCache[item.movieId] = movie;
              }
            } catch (_) {
              /* Use a placeholder and retry enrichment next time. */
            }
          }),
        );
        if (!_current(v) || g != _generation) return;
      }
      phase = FavoritesPhase.success;
    } catch (e) {
      await auth.handleFailure(e, v);
      if (!_current(v) || g != _generation) return;
      phase = FavoritesPhase.error;
      message = ApiFailure.from(e).message;
    }
    if (_current(v) && g == _generation) _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    auth.removeListener(_authChanged);
    super.dispose();
  }
}
