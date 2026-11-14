import 'package:cached_query/cached_query.dart';
import 'package:cat_tinder/api/breeds/breed.dart';
import 'package:cat_tinder/api/breeds/breed_queries.dart';
import 'package:flutter_test/flutter_test.dart';

import 'internal/fake_transport.dart';

void main() {
  test('partial breed facts retain unknowns and supplied negative values', () {
    final seed = Breed.fromJson({
      'id': 'abys',
      'name': 'Abyssinian',
      'origin': 'Egypt',
      'weight': {'metric': '3 - 5', 'imperial': '7 - 10'},
      'height': {'metric': '25-30', 'imperial': '10-12'},
    });
    final breed = Breed.fromJson({
      'id': 'abys',
      'name': 'Abyssinian',
      'description': 'An active cat.',
      'breed_group': 'Short-haired',
      'history': 'Supplied history.',
      'temperament': 'Active, Curious',
      'indoor': false,
      'lap': 1,
      'hairless': 0,
      'rare': 'unknown',
      'adaptability': 5,
      'energy_level': 0,
      'grooming': 7,
      'description_extra': {'unrecognized': true},
    }).withFallback(seed);
    expect(breed.origin, 'Egypt');
    expect(breed.description, 'An active cat.');
    expect(breed.coat, 'Short-haired');
    expect(breed.history, 'Supplied history.');
    expect(breed.temperament, 'Active, Curious');
    expect(breed.weightMetric, '3 - 5');
    expect(breed.weightImperial, '7 - 10');
    expect(breed.heightMetric, '25-30');
    expect(breed.heightImperial, '10-12');
    expect(breed.indoor, false);
    expect(breed.lap, true);
    expect(breed.hairless, false);
    expect(breed.rare, isNull);
    expect(breed.hypoallergenic, isNull);
    expect(breed.adaptability, 5);
    expect(breed.energy, isNull);
    expect(breed.grooming, isNull);
    expect(breed.childFriendly, isNull);
  });

  test('details share a request, reject a different breed and recover independently', () async {
    final transport = FakeTransport();
    final api = transport.attach();
    final cache = CachedQuery.asNewInstance();
    addTearDown(() async {
      api.close();
      await cache.dispose();
    });
    final queries = BreedQueries(api, cache);
    transport.respond = (_) async => jsonBody({'id': 'beng', 'name': 'Bengal'});
    final first = queries.details('abys');
    final results = await Future.wait([
      first.fetch(),
      queries.details('abys').fetch(),
    ]);
    expect(results.every((r) => r.isError), true);
    expect(transport.requests.length, 1);
    transport.respond = (_) async => jsonBody({
      'id': 'abys',
      'name': 'Abyssinian',
      'description': 'Available information',
    });
    final recovered = await first.refetch();
    expect(recovered.isSuccess, true);
    expect(recovered.data?.description, 'Available information');
    expect(transport.requests.map((r) => r.path), [
      'breeds/abys',
      'breeds/abys',
    ]);
  });
}
