import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cat_tinder/api/images/photograph_query.dart';
import 'package:cat_tinder/state/breeds.dart';
import 'package:cat_tinder/state/discovery.dart';

import 'breed_details_page.dart';
import '../../widgets/detail_photograph.dart';

class DiscoveryDetailsPage extends ConsumerWidget {
  const DiscoveryDetailsPage({
    super.key,
    required this.encounter,
    required this.onBack,
  });
  final Encounter encounter;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queries = ref.read(breedQueriesProvider);
    final breed = encounter.image.breeds.first;
    return BreedDetailsPage(
      breed: breed,
      scrollKey: 'discovery-details-${encounter.number}',
      onBack: onBack,
      photograph: DetailPhotograph(
        url: encounter.image.url,
        bytes: encounter.bytes,
        breedName: breed.name,
        query: photographQuery(queries.api, queries.cache, encounter.image.url),
      ),
    );
  }
}
