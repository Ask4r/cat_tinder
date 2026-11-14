import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'application_shell.dart';
import '../pages/breed_details/discovery_details_page.dart';
import '../pages/breed_details/catalog_details_page.dart';

import 'package:cat_tinder/api/breeds/breed.dart';

import 'package:cat_tinder/state/discovery.dart';
import 'package:cat_tinder/api/images/cat_image.dart';

const _views = {'discover', 'breeds', 'settings'};

@immutable
class TabLocation {
  TabLocation(Iterable<String> history, {this.details, this.catalogDetails})
    : history = List.unmodifiable(history);
  final List<String> history;
  final Encounter? details;
  final Breed? catalogDetails;
  bool get hasDetails => details != null || catalogDetails != null;
  String get selected => history.last;
}

class TabRouteParser extends RouteInformationParser<TabLocation> {
  const TabRouteParser();

  @override
  Future<TabLocation> parseRouteInformation(RouteInformation routeInformation) {
    final path = routeInformation.uri.pathSegments.firstOrNull ?? 'discover';
    final selected = _views.contains(path) ? path : 'discover';
    final stored = routeInformation.state;
    final state = stored is Map ? stored['history'] : stored;
    Encounter? details;
    Breed? catalogDetails;
    if (stored is Map &&
        stored['image'] is Map &&
        stored['encounter'] is int &&
        routeInformation.uri.pathSegments.length == 3 &&
        routeInformation.uri.pathSegments[1] == 'details' &&
        selected == 'discover') {
      final image = CatImage.fromJson(
        Map<String, dynamic>.from(stored['image'] as Map),
      );
      if (image.usable && image.id == routeInformation.uri.pathSegments.last) {
        details = Encounter(stored['encounter'] as int, image);
      }
    }
    if (stored is Map &&
        stored['breed'] is Map &&
        selected == 'breeds' &&
        routeInformation.uri.pathSegments.length == 3 &&
        routeInformation.uri.pathSegments[1] == 'details') {
      final breed = Breed.fromJson(
        Map<String, dynamic>.from(stored['breed'] as Map),
      );
      if (breed.id == routeInformation.uri.pathSegments.last &&
          breed.name.isNotEmpty) {
        catalogDetails = breed;
      }
    }
    if (state is List &&
        state.isNotEmpty &&
        state.every((entry) => entry is String && _views.contains(entry)) &&
        state.last == selected) {
      return SynchronousFuture(
        TabLocation(
          state.cast<String>(),
          details: details,
          catalogDetails: catalogDetails,
        ),
      );
    }
    return SynchronousFuture(
      TabLocation(['discover', if (selected != 'discover') selected]),
    );
  }

  @override
  RouteInformation restoreRouteInformation(TabLocation configuration) =>
      RouteInformation(
        uri: Uri(
          pathSegments: [
            '',
            configuration.selected,
            if (configuration.details != null) ...[
              'details',
              configuration.details!.image.id,
            ],
            if (configuration.catalogDetails != null) ...[
              'details',
              configuration.catalogDetails!.id,
            ],
          ],
        ),
        state: configuration.catalogDetails != null
            ? {
                'history': configuration.history,
                'breed': configuration.catalogDetails!.toJson(),
              }
            : configuration.details == null
            ? configuration.history
            : {
                'history': configuration.history,
                'encounter': configuration.details!.number,
                'image': {
                  'id': configuration.details!.image.id,
                  'url': configuration.details!.image.url,
                  'breeds': configuration.details!.image.breeds
                      .map((b) => b.toJson())
                      .toList(),
                },
              },
      );
}

class ApplicationRouter extends RouterDelegate<TabLocation>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<TabLocation> {
  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  TabLocation _location = TabLocation(['discover']);

  @override
  TabLocation get currentConfiguration => _location;

  void _select(String view) {
    if (!_views.contains(view) ||
        (view == _location.selected && !_location.hasDetails)) {
      return;
    }
    _location = TabLocation([
      ..._location.history,
      if (view != _location.selected) view,
    ]);
    notifyListeners();
  }

  void _closeDetails() {
    if (!_location.hasDetails) return;
    _location = TabLocation(_location.history);
    notifyListeners();
  }

  @override
  Future<void> setNewRoutePath(TabLocation configuration) {
    _location = configuration;
    return SynchronousFuture(null);
  }

  @override
  Future<bool> popRoute() async {
    if (await super.popRoute()) return true;
    if (_location.history.length == 1) return false;
    _location = TabLocation(
      _location.history.take(_location.history.length - 1),
    );
    notifyListeners();
    return true;
  }

  @override
  Widget build(BuildContext context) => Navigator(
    key: navigatorKey,
    pages: [
      MaterialPage<void>(
        key: const ValueKey('application'),
        child: ApplicationShell(
          selected: _location.selected,
          onDetails: (encounter) {
            if (_location.hasDetails) return;
            Router.navigate(context, () {
              _location = TabLocation(_location.history, details: encounter);
              notifyListeners();
            });
          },
          onBreedDetails: (breed) {
            if (_location.hasDetails) return;
            Router.navigate(context, () {
              _location = TabLocation(_location.history, catalogDetails: breed);
              notifyListeners();
            });
          },
          onSelected: (view) {
            if (view == _location.selected && !_location.hasDetails) return;
            Router.navigate(context, () => _select(view));
          },
        ),
      ),
      if (_location.details case final encounter?)
        MaterialPage<void>(
          key: ValueKey(
            'discovery-details-${encounter.number}-${encounter.image.id}',
          ),
          child: DiscoveryDetailsPage(
            encounter: encounter,
            onBack: () => navigatorKey.currentState!.pop(),
          ),
        ),
      if (_location.catalogDetails case final breed?)
        MaterialPage<void>(
          key: ValueKey('catalog-details-${breed.id}'),
          child: CatalogDetailsPage(
            breed: breed,
            onBack: () => navigatorKey.currentState!.pop(),
          ),
        ),
    ],
    onDidRemovePage: (page) {
      if (page.key ==
              ValueKey(
                'discovery-details-${_location.details?.number}-${_location.details?.image.id}',
              ) ||
          page.key ==
              ValueKey('catalog-details-${_location.catalogDetails?.id}')) {
        _closeDetails();
      }
    },
  );
}
