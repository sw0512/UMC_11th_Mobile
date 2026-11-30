import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movielog/data/models/api_failure.dart';
import 'package:movielog/data/models/tmdb_movie_page.dart';
import 'package:movielog/data/services/tmdb_movie_service.dart';
import 'package:movielog/data/services/app_info_service.dart';
import 'package:movielog/view_models/about_view_model.dart';
import 'package:movielog/view_models/favorites_view_model.dart';
import 'package:movielog/view_models/movie_search_view_model.dart';
import 'package:movielog/view_models/auth_view_model.dart';

import 'helpers/auth_fixture.dart';
import 'helpers/tmdb_fixture_service.dart';
import 'helpers/week6_fixture_services.dart';

class InfoFixture extends AppInfoService {
  Completer<String>? gate;
  bool fail = false;
  @override
  Future<String> getVersionLabel() async {
    if (fail) throw StateError('failed');
    return gate?.future ?? '1.0.0 (1)';
  }
}

class SearchFixture extends TmdbMovieService {
  SearchFixture() : super(Dio());
  final calls = <String>[];
  final gates = <String, Completer<TmdbMoviePageDto>>{};
  bool failNext = false;
  @override
  Future<TmdbMoviePageDto> searchMovies(String query, {int page = 1}) async {
    calls.add('$query:$page');
    if (failNext) {
      failNext = false;
      throw StateError('offline');
    }
    return gates[query]?.future ??
        TmdbMoviePageDto(
          page: page,
          results: [movie(page)],
          totalPages: 2,
          totalResults: 2,
        );
  }
}

void main() {
  test(
    'about reads version, reports failure and ignores a disposed response',
    () async {
      final service = InfoFixture();
      final vm = AboutViewModel(service);
      await vm.load();
      expect(vm.version, '1.0.0 (1)');
      service.fail = true;
      await vm.load();
      expect(vm.error, isNotNull);
      service.fail = false;
      service.gate = Completer<String>();
      final pending = vm.load();
      vm.dispose();
      service.gate!.complete('new');
      await pending;
      expect(vm.version, '1.0.0 (1)');
    },
  );
  test(
    'search ignores blank and stale queries; appends one page at a time',
    () async {
      final service = SearchFixture();
      final vm = MovieSearchViewModel(service);
      await vm.search('  ');
      expect(service.calls, isEmpty);
      service.gates['old'] = Completer<TmdbMoviePageDto>();
      final old = vm.search('old');
      await vm.search('new');
      expect(vm.movies.single.id, 1);
      await vm.next();
      expect(vm.movies.map((m) => m.id), [1, 2]);
      expect(vm.hasMore, false);
      service.gates['old']!.complete(
        TmdbMoviePageDto(
          page: 1,
          results: [movie(999)],
          totalPages: 1,
          totalResults: 1,
        ),
      );
      await old;
      expect(vm.movies.map((m) => m.id), [1, 2]);
      vm.dispose();
    },
  );
  test(
    'search next-page failure preserves cards and retries the same page',
    () async {
      final service = SearchFixture();
      final vm = MovieSearchViewModel(service);
      await vm.search('film');
      service.failNext = true;
      await vm.next();
      expect(vm.page, 1);
      expect(vm.movies.length, 1);
      expect(vm.error, isNotNull);
      await vm.next();
      expect(service.calls, ['film:1', 'film:2', 'film:2']);
      expect(vm.movies.length, 2);
      vm.dispose();
    },
  );
  test(
    'favorite add/remove use server state and logout clears user data',
    () async {
      final auth = signedInAuth();
      final service = FavoriteFixtureService();
      final vm = FavoritesViewModel(service, DetailFixtureService(), auth);
      await vm.check(550);
      expect(vm.states[550], false);
      await vm.toggle(550, movie: movie(550));
      expect(vm.states[550], true);
      await vm.load();
      expect(vm.items.single.movieId, 550);
      await vm.toggle(550);
      expect(vm.items, isEmpty);
      expect(vm.states[550], false);
      await auth.logout();
      expect(vm.states, isEmpty);
      expect(vm.items, isEmpty);
      vm.dispose();
      auth.dispose();
    },
  );
  test('favorite 403 preserves state and session; 401 clears both', () async {
    final auth = signedInAuth();
    final service = FavoriteFixtureService()..favorite = true;
    final vm = FavoritesViewModel(service, DetailFixtureService(), auth);
    await vm.check(550);
    service.failure = const ApiFailure(
      '권한 없음',
      status: 403,
      code: 'FAVORITE403_1',
    );
    await vm.toggle(550);
    expect(auth.status, AuthStatus.signedIn);
    expect(vm.states[550], true);
    expect(vm.errors[550], isNotNull);
    service.failure = const ApiFailure('무효 토큰', status: 401, code: 'AUTH401_3');
    await vm.toggle(550);
    expect(auth.status, AuthStatus.signedOut);
    expect(vm.states, isEmpty);
    expect(vm.busy, isEmpty);
    vm.dispose();
    auth.dispose();
  });
  test(
    'favorite list preserves records when TMDB metadata is missing',
    () async {
      final auth = signedInAuth();
      final service = FavoriteFixtureService()..favorite = true;
      final movies = DetailFixtureService()..missing.add(550);
      final vm = FavoritesViewModel(service, movies, auth);
      await vm.load();
      expect(vm.items.single.movieId, 550);
      expect(vm.movieCache, isEmpty);
      expect(vm.phase, FavoritesPhase.success);
      vm.dispose();
      auth.dispose();
    },
  );
}
