import 'package:freezed_annotation/freezed_annotation.dart';

part 'search_result.freezed.dart';
part 'search_result.g.dart';

@freezed
abstract class SearchResult with _$SearchResult {
  const factory SearchResult({
    required String id,
    required String name,
    required String symbol,
    required String image,
    int? rank,
  }) = _SearchResult;

  factory SearchResult.fromJson(Map<String, Object?> json) => _$SearchResultFromJson(json);
}
