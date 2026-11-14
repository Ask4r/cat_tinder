import 'package:flutter/material.dart';
import 'package:cat_tinder/api/breeds/breed.dart';

import '../../widgets/breed_photograph.dart';
import 'breed_details_page.dart';

class CatalogDetailsPage extends StatelessWidget {
  const CatalogDetailsPage({
    super.key,
    required this.breed,
    required this.onBack,
  });
  final Breed breed;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => BreedDetailsPage(
    breed: breed,
    scrollKey: 'catalog-details-${breed.id}',
    onBack: onBack,
    photograph: BreedPhotograph(breed: breed),
  );
}
