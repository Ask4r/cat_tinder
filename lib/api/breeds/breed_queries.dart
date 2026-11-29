import 'package:cached_query/cached_query.dart';

import '../cat_api.dart';
import 'breed.dart';
import 'breed_page.dart';

QueryConfig<T> _queryConfig<T>({bool retain = false}) => QueryConfig<T>(
  staleDuration: const Duration(minutes: 5),
  ignoreCacheDuration: retain,
  refetchOnResume: false,
  refetchOnConnection: false,
);

class BreedQueries {
  const BreedQueries(this.api, this.cache);
  final CatApi api;
  final CachedQuery cache;

  Query<BreedPage> catalog({required int page, required int limit}) =>
      Query<BreedPage>(
        key: ['breed-catalog', page, limit],
        cache: cache,
        config: _queryConfig(),
        queryFn: () async {
          api.requireAccess();
          final response = await api.request(
            (token) => api.client.get<dynamic>(
              'breeds',
              queryParameters: {'page': page, 'limit': limit, 'order': 'ASC'},
              cancelToken: token,
            ),
          );
          final total = int.tryParse(
            response.headers.value('pagination-count') ?? '',
          );
          if (response.data is! List || total == null || total <= 0) {
            throw const ContentFailure('Breed catalog could not be read.');
          }
          final breeds = (response.data as List)
              .whereType<Map<String, dynamic>>()
              .map(Breed.fromJson)
              .where((breed) => breed.id.isNotEmpty && breed.name.isNotEmpty)
              .toList();
          if (breeds.isEmpty) {
            throw const ContentFailure('No usable breeds are available.');
          }
          return BreedPage(breeds: List.unmodifiable(breeds), total: total);
        },
      );

  Query<String?> photograph(Breed breed) => Query<String?>(
    key: ['breed-photograph', breed.id, breed.imageUrl, breed.referenceImageId],
    cache: cache,
    config: _queryConfig(retain: true),
    queryFn: () async {
      if (breed.imageUrl != null) return breed.imageUrl;
      if (breed.referenceImageId == null) return null;
      api.requireAccess();
      final response = await api.request(
        (token) => api.client.get<dynamic>(
          'images/${Uri.encodeComponent(breed.referenceImageId!)}',
          cancelToken: token,
        ),
      );
      final data = response.data;
      final url = data is Map ? data['url'] : null;
      final uri = url is String ? Uri.tryParse(url) : null;
      if (uri == null || uri.scheme != 'https' || !uri.hasAuthority) {
        throw const ContentFailure('This breed photograph is unavailable.');
      }
      return url as String;
    },
  );

  Query<Breed> details(String id) => Query<Breed>(
    key: ['breed', id],
    cache: cache,
    config: _queryConfig(),
    queryFn: () async {
      api.requireAccess();
      final response = await api.request(
        (token) => api.client.get<dynamic>(
          'breeds/${Uri.encodeComponent(id)}',
          cancelToken: token,
        ),
      );
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw const ContentFailure('Breed information could not be read.');
      }
      final breed = Breed.fromJson(data);
      if (breed.id != id || breed.name.isEmpty) {
        throw const ContentFailure('Breed information is unavailable.');
      }
      return breed;
    },
  );
}
