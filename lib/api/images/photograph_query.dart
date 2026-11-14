import 'dart:typed_data';

import 'package:cached_query/cached_query.dart';
import 'package:dio/dio.dart';

import '../cat_api.dart';

Query<Uint8List> photographQuery(CatApi api, CachedQuery cache, String url) =>
    Query<Uint8List>(
      key: ['photograph', url],
      cache: cache,
      config: QueryConfig(
        staleDuration: const Duration(minutes: 5),
        cacheDuration: const Duration(seconds: 30),
        refetchOnResume: false,
        refetchOnConnection: false,
      ),
      queryFn: () async {
        final result = await api.request(
          (token) => api.photographs.get<List<int>>(
            url,
            options: Options(responseType: ResponseType.bytes),
            cancelToken: token,
          ),
        );
        if (result.data == null || result.data!.isEmpty) {
          throw const ContentFailure('This photograph is unavailable.');
        }
        return Uint8List.fromList(result.data!);
      },
    );
