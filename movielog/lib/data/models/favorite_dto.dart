class FavoriteDto {
  const FavoriteDto({
    required this.favoriteId,
    required this.movieId,
    required this.createdAt,
  });
  final int favoriteId;
  final int movieId;
  final DateTime createdAt;
  factory FavoriteDto.fromJson(Map<String, dynamic> json) => FavoriteDto(
    favoriteId: (json['favoriteId'] as num).toInt(),
    movieId: (json['movieId'] as num).toInt(),
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
