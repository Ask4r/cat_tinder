/// The Cat API breed record. Optional invalid values stay unknown.
class Breed {
  const Breed({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    this.referenceImageId,
    this.origin,
    this.lifeSpan,
    this.temperament,
    this.coat,
    this.history,
    this.alternativeNames,
    this.adaptability,
    this.affection,
    this.catFriendly,
    this.dogFriendly,
    this.energy,
    this.grooming,
    this.healthIssues,
    this.intelligence,
    this.shedding,
    this.socialNeeds,
    this.strangerFriendly,
    this.vocalisation,
    this.childFriendly,
    this.indoor,
    this.lap,
    this.hypoallergenic,
    this.hairless,
    this.rare,
    this.rex,
    this.natural,
    this.experimental,
    this.shortLegs,
    this.suppressedTail,
    this.weightMetric,
    this.weightImperial,
    this.heightMetric,
    this.heightImperial,
    this.bredFor,
    this.perfectFor,
  });
  final String id;
  final String name;
  final String? description;
  final String? imageUrl;
  final String? referenceImageId;
  final String? origin;
  final String? lifeSpan;
  final String? temperament;
  final String? coat;
  final String? history;
  final String? alternativeNames;
  final int? adaptability;
  final int? affection;
  final int? catFriendly;
  final int? dogFriendly;
  final int? energy;
  final int? grooming;
  final int? healthIssues;
  final int? intelligence;
  final int? shedding;
  final int? socialNeeds;
  final int? strangerFriendly;
  final int? vocalisation;
  final int? childFriendly;
  final bool? indoor;
  final bool? lap;
  final bool? hypoallergenic;
  final bool? hairless;
  final bool? rare;
  final bool? rex;
  final bool? natural;
  final bool? experimental;
  final bool? shortLegs;
  final bool? suppressedTail;
  final String? weightMetric;
  final String? weightImperial;
  final String? heightMetric;
  final String? heightImperial;
  final String? bredFor;
  final String? perfectFor;
  factory Breed.fromJson(Map<String, dynamic> json) {
    final weight = json['weight'];
    final height = json['height'];
    return Breed(
      id: _text(json['id']) ?? '',
      name: _text(json['name']) ?? '',
      description: _text(json['description']),
      imageUrl: json['image'] is Map
          ? _imageUrl((json['image'] as Map)['url'])
          : null,
      referenceImageId: _text(json['reference_image_id']),
      origin: _text(json['origin']),
      lifeSpan: _text(json['life_span']),
      temperament: _text(json['temperament']),
      coat: _text(json['breed_group']),
      history: _text(json['history']),
      alternativeNames: _text(json['alt_names']),
      adaptability: _rating(json['adaptability']),
      affection: _rating(json['affection_level']),
      catFriendly: _rating(json['cat_friendly']),
      dogFriendly: _rating(json['dog_friendly']),
      energy: _rating(json['energy_level']),
      grooming: _rating(json['grooming']),
      healthIssues: _rating(json['health_issues']),
      intelligence: _rating(json['intelligence']),
      shedding: _rating(json['shedding_level']),
      socialNeeds: _rating(json['social_needs']),
      strangerFriendly: _rating(json['stranger_friendly']),
      vocalisation: _rating(json['vocalisation']),
      childFriendly: _rating(json['child_friendly']),
      indoor: _flag(json['indoor']),
      lap: _flag(json['lap']),
      hypoallergenic: _flag(json['hypoallergenic']),
      hairless: _flag(json['hairless']),
      rare: _flag(json['rare']),
      rex: _flag(json['rex']),
      natural: _flag(json['natural']),
      experimental: _flag(json['experimental']),
      shortLegs: _flag(json['short_legs']),
      suppressedTail: _flag(json['suppressed_tail']),
      weightMetric: weight is Map ? _text(weight['metric']) : null,
      weightImperial: weight is Map ? _text(weight['imperial']) : null,
      heightMetric: height is Map ? _text(height['metric']) : null,
      heightImperial: height is Map ? _text(height['imperial']) : null,
      bredFor: _text(json['bred_for']),
      perfectFor: _text(json['perfect_for']),
    );
  }
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'image': imageUrl == null ? null : {'url': imageUrl},
    'reference_image_id': referenceImageId,
    'origin': origin,
    'life_span': lifeSpan,
    'temperament': temperament,
    'breed_group': coat,
    'history': history,
    'alt_names': alternativeNames,
    'adaptability': adaptability,
    'affection_level': affection,
    'cat_friendly': catFriendly,
    'dog_friendly': dogFriendly,
    'energy_level': energy,
    'grooming': grooming,
    'health_issues': healthIssues,
    'intelligence': intelligence,
    'shedding_level': shedding,
    'social_needs': socialNeeds,
    'stranger_friendly': strangerFriendly,
    'vocalisation': vocalisation,
    'child_friendly': childFriendly,
    'indoor': indoor,
    'lap': lap,
    'hypoallergenic': hypoallergenic,
    'hairless': hairless,
    'rare': rare,
    'rex': rex,
    'natural': natural,
    'experimental': experimental,
    'short_legs': shortLegs,
    'suppressed_tail': suppressedTail,
    'weight': {'metric': weightMetric, 'imperial': weightImperial},
    'height': {'metric': heightMetric, 'imperial': heightImperial},
    'bred_for': bredFor,
    'perfect_for': perfectFor,
  };

  /// Enrichment must not erase usable facts supplied with the discovery image.
  Breed withFallback(Breed seed) {
    final values = toJson()..removeWhere((key, value) => value == null);
    values['weight'] = {
      'metric': weightMetric ?? seed.weightMetric,
      'imperial': weightImperial ?? seed.weightImperial,
    };
    values['height'] = {
      'metric': heightMetric ?? seed.heightMetric,
      'imperial': heightImperial ?? seed.heightImperial,
    };
    return Breed.fromJson({...seed.toJson(), ...values});
  }
}

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;
int? _rating(Object? value) =>
    value is int && value >= 1 && value <= 5 ? value : null;
bool? _flag(Object? value) => switch (value) {
  true || 1 => true,
  false || 0 => false,
  _ => null,
};

String? _imageUrl(Object? value) {
  final text = _text(value);
  final uri = text == null ? null : Uri.tryParse(text);
  return uri != null && uri.scheme == 'https' && uri.hasAuthority ? text : null;
}
