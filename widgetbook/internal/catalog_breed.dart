import 'dart:convert';

import 'package:cat_tinder/api/breeds/breed.dart';

// An offline image fixture, deliberately independent of production configuration.
const catalogPhotoBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGO4s6XiPwAHgAMINIH6RAAAAABJRU5ErkJggg==';
final catalogPhotoBytes = base64Decode(catalogPhotoBase64);
const catalogPhotoUrl = 'data:image/png;base64,$catalogPhotoBase64';

Breed catalogBreed({
  String name = 'Abyssinian',
  bool full = true,
  bool photo = true,
}) => Breed(
  id: 'catalog-breed',
  name: name,
  imageUrl: photo ? catalogPhotoUrl : null,
  description: full
      ? 'Curious, active and affectionate. This offline example is used to explore long content, text selection and responsive layouts.'
      : null,
  origin: full ? 'Egypt' : null,
  lifeSpan: full ? '12 – 15' : null,
  temperament: full
      ? 'Active, Affectionate, Curious, Intelligent, Playful'
      : null,
  coat: full ? 'Short' : null,
  history: full
      ? 'A representative history paragraph for the catalog. Resize the preview or enlarge text to check how the information flows.'
      : null,
  adaptability: full ? 5 : null,
  energy: full ? 4 : null,
  grooming: full ? 1 : null,
  affection: full ? 5 : null,
  weightMetric: full ? '3 – 5' : null,
  weightImperial: full ? '7 – 11' : null,
  heightMetric: full ? '20 – 25' : null,
  heightImperial: full ? '8 – 10' : null,
  alternativeNames: full ? 'Aby' : null,
  indoor: full ? true : null,
  rare: full ? false : null,
);
