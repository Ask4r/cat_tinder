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
  test('catalog pages preserve server order and totals, share retrieval and recover', () async {
    final transport = FakeTransport();
    final api = transport.attach();
    final cache = CachedQuery.asNewInstance();
    addTearDown(() async {
      api.close();
      await cache.dispose();
    });
    final queries = BreedQueries(api, cache);
    transport.respond = (_) async => jsonBody([
      {'id': 'abys', 'name': 'Abyssinian'},
      {'id': 'bad', 'name': null},
      null,
      {'id': 'beng', 'name': 'Bengal'},
    ])..headers['pagination-count'] = ['7'];
    final catalog = queries.catalog(page: 0, limit: 6);
    final results = await Future.wait([
      catalog.fetch(),
      queries.catalog(page: 0, limit: 6).fetch(),
    ]);
    expect(results.first.data?.breeds.map((b) => b.name), [
      'Abyssinian',
      'Bengal',
    ]);
    expect(results.last.data?.total, 7);
    expect(transport.requests.single.queryParameters, {
      'page': 0,
      'limit': 6,
      'order': 'ASC',
    });

    transport.respond = (_) async => jsonBody([
      {'id': 'siam', 'name': 'Siamese'},
    ])..headers['pagination-count'] = ['7'];
    final second = await queries.catalog(page: 1, limit: 6).fetch();
    expect(second.data?.breeds.single.name, 'Siamese');
    expect(second.data?.total, 7);
    expect(transport.requests.last.queryParameters, {
      'page': 1,
      'limit': 6,
      'order': 'ASC',
    });
    expect((await catalog.fetch()).data?.breeds.first.name, 'Abyssinian');
    expect(transport.requests.length, 2);

    transport.respond = (_) async => jsonBody({'invalid': 'structure'});
    final failed = await catalog.refetch();
    expect(failed.isError, true);
    expect(failed.data?.breeds.length, 2);
    transport.respond = (_) async => jsonBody([
      {'id': 'beng', 'name': 'Bengal'},
    ]);
    expect((await catalog.refetch()).isError, true);
    transport.respond = (_) async => jsonBody([
      {'id': 'beng', 'name': 'Bengal'},
    ])..headers['pagination-count'] = ['7'];
    final recovered = await catalog.refetch();
    expect(recovered.isSuccess, true);
    expect(recovered.data?.breeds.single.id, 'beng');
    expect(transport.requests.every((r) => r.path == 'breeds'), true);
  });

  test('representative images use supplied URLs or references without requiring a photograph', () async {
    final transport = FakeTransport();
    final api = transport.attach();
    final cache = CachedQuery.asNewInstance();
    addTearDown(() async {
      api.close();
      await cache.dispose();
    });
    final queries = BreedQueries(api, cache);
    const supplied = Breed(
      id: 'abys',
      name: 'Abyssinian',
      imageUrl: 'https://images.example/supplied.png',
    );
    expect(
      (await queries.photograph(supplied).fetch()).data,
      supplied.imageUrl,
    );
    expect(
      (await queries
              .photograph(const Breed(id: 'none', name: 'No photo'))
              .fetch())
          .isSuccess,
      true,
    );
    expect(transport.requests, isEmpty);
    const referenced = Breed(
      id: 'beng',
      name: 'Bengal',
      referenceImageId: 'reference',
    );
    transport.respond = (_) async =>
        jsonBody({'url': 'http://images.example/insecure.png'});
    final query = queries.photograph(referenced);
    expect((await query.fetch()).isError, true);
    transport.respond = (_) async =>
        jsonBody({'url': 'https://images.example/reference.png'});
    expect(
      (await query.refetch()).data,
      'https://images.example/reference.png',
    );
    expect(transport.requests.map((r) => r.path), [
      'images/reference',
      'images/reference',
    ]);
  });
}
