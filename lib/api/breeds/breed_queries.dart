import 'package:cached_query/cached_query.dart';

import '../cat_api.dart';
import 'breed.dart';

class BreedQueries {
  const BreedQueries(this.api, this.cache);
  final CatApi api;
  final CachedQuery cache;

  Query<Breed> details(String id) => Query<Breed>(
    key: ['breed', id],
    cache: cache,
    config: QueryConfig(
      staleDuration: const Duration(minutes: 5),
      refetchOnResume: false,
      refetchOnConnection: false,
    ),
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
