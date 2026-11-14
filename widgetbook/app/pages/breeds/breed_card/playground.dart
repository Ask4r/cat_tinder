import 'dart:async';

import 'package:cached_query/cached_query.dart';
import 'package:cat_tinder/api/breeds/breed_queries.dart';
import 'package:cat_tinder/api/cat_api.dart';
import 'package:cat_tinder/app/pages/breeds/breed_card.dart';
import 'package:cat_tinder/state/breeds.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../internal/catalog_breed.dart';
import '../../../../internal/catalog_theme.dart';
import '../../../../internal/focus_preview.dart';

Widget buildBreedCardPlayground(BuildContext context) {
  final knobs = context.knobs;
  final name = knobs.string(label: 'Breed name', initialValue: 'Abyssinian');
  final full = knobs.boolean(
    label: 'Optional information provided',
    initialValue: true,
  );
  final photo = knobs.boolean(label: 'Photo provided', initialValue: true);
  final width = knobs.double.slider(
    label: 'Preview width',
    initialValue: 384,
    min: 240,
    max: 640,
  );
  return buildCatalogTheme(
    dark: knobs.boolean(label: 'Dark theme'),
    child: ProviderScope(
      overrides: [
        breedQueriesProvider.overrideWith((ref) {
          final api = CatApi();
          final cache = CachedQuery.asNewInstance();
          // Browser uses the data URI; native image requests are fulfilled locally.
          api.photographs.interceptors.add(
            InterceptorsWrapper(
              onRequest: (request, handler) {
                handler.resolve(
                  Response(
                    requestOptions: request,
                    data: catalogPhotoBytes,
                    statusCode: 200,
                  ),
                );
              },
            ),
          );
          ref.onDispose(() {
            api.close();
            unawaited(cache.dispose());
          });
          return BreedQueries(api, cache);
        }),
      ],
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: width,
            child: _CardPreview(name: name, full: full, photo: photo),
          ),
        ),
      ),
    ),
  );
}

class _CardPreview extends StatefulWidget {
  const _CardPreview({
    required this.name,
    required this.full,
    required this.photo,
  });
  final String name;
  final bool full, photo;
  @override
  State<_CardPreview> createState() => _CardPreviewState();
}

class _CardPreviewState extends State<_CardPreview> {
  int _opened = 0;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      Text('View breed details callback: $_opened'),
      FocusPreview(
        child: BreedCard(
          key: ValueKey((widget.name, widget.full, widget.photo)),
          breed: catalogBreed(
            name: widget.name,
            full: widget.full,
            photo: widget.photo,
          ),
          onOpen: () => setState(() => _opened++),
        ),
      ),
    ],
  );
}
