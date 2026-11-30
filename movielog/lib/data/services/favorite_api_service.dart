import 'package:dio/dio.dart';

import '../models/favorite_dto.dart';
import '../models/api_failure.dart';
import '../models/common_response.dart';

class FavoriteApiService {
  FavoriteApiService(this.dio, {required this.sessionVersion});
  final Dio dio;
  final int Function() sessionVersion;
  Options get options =>
      Options(extra: {'expectedSessionVersion': sessionVersion()});
  Object? _result(Response<Map<String, dynamic>> response, int status) {
    final c = CommonResponse<Object?>.fromJson(response.data!, (v) => v);
    if (response.statusCode != status || !c.isSuccess) {
      throw ApiFailure(c.message, code: c.code, status: response.statusCode);
    }
    return c.result;
  }

  Future<List<FavoriteDto>> fetchAll() async {
    try {
      return (_result(
            await dio.get<Map<String, dynamic>>(
              '/v8/favorites',
              options: options,
            ),
            200,
          ) as List)
          .map((v) => FavoriteDto.fromJson(v as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }

  Future<bool> check(int movieId) async {
    try {
      return (_result(
            await dio.get<Map<String, dynamic>>(
              '/v8/favorites/$movieId',
              options: options,
            ),
            200,
          ) as Map<String, dynamic>)['isFavorite']
          as bool;
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }

  Future<FavoriteDto> add(int movieId) async {
    try {
      return FavoriteDto.fromJson(
        _result(
          await dio.post<Map<String, dynamic>>(
            '/v8/favorites',
            data: {'movieId': movieId},
            options: options,
          ),
          201,
        ) as Map<String, dynamic>,
      );
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }

  Future<void> remove(int movieId) async {
    try {
      final result = _result(
        await dio.delete<Map<String, dynamic>>(
          '/v8/favorites/$movieId',
          options: options,
        ),
        200,
      );
      if (result != null) {
        throw const FormatException('삭제 응답 result가 null이 아닙니다.');
      }
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }
}
