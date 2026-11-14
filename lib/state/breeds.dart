import 'dart:async';

import 'package:cached_query/cached_query.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cat_tinder/api/breeds/breed_queries.dart';
import 'package:cat_tinder/api/cat_api.dart';

/// Keep read-only breed results across contextual routes in this app session.
/// Cached Query owns data and in-flight work; Riverpod owns session disposal.
final breedQueriesProvider = Provider<BreedQueries>((ref) {
  final api = CatApi();
  final cache = CachedQuery.asNewInstance();
  ref.onDispose(() {
    api.close();
    unawaited(cache.dispose());
  });
  return BreedQueries(api, cache);
});
