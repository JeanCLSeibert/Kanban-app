/*import 'package:kanban/features/activities/domain/activity.dart';

import 'explore_filters.dart';
import 'explore_sort.dart';
import 'search_text.dart';

List<Activity> applyExploreFilters({
  required List<Activity> catalog,
  required ExploreFilters filters,
  required Set<String> favoriteIds,
}) {
  final normalizedQuery = normalizeSearchText(filters.query);
  final searchTerms = normalizedQuery.isEmpty
      ? const <String>[]
      : normalizedQuery.split(RegExp(r'\s+'));

  final filtered = catalog.where((activity) {
    //if (filters.onlyFavorites && !favoriteIds.contains(establishment.id)) {
    //  return false;
    //}

    if (filters.status != null &&
        !(filters.status == activity.status)) {
      return false;
    }


    if (searchTerms.isNotEmpty) {
      final searchableContent = normalizeSearchText(
        '${activity.name} ${activity.status.name}',
      );

      final matchesAllTerms = searchTerms.every(
        (term) => searchableContent.contains(term),
      );
      if (!matchesAllTerms) return false;
    }

    return true;
  }).toList();

  // Ordenação determinística com desempate por nome (Slide 6)
  filtered.sort((a, b) {
    final int comparison;

    switch (filters.sort) {
      case ExploreSort.distance:
        comparison = a.distanceKm.compareTo(b.distanceKm);
      case ExploreSort.rating:
        // Nota decrescente (melhor nota primeiro)
        comparison = b.rating.compareTo(a.rating);
      case ExploreSort.name:
        comparison = _compareByName(a, b);
    }

    // Se houve empate no critério principal (comparison == 0), desempata pelo nome
    if (comparison != 0) return comparison;
    return _compareByName(a, b);
  });

  return filtered;
}

int _compareByName(Establishment a, Establishment b) {
  return normalizeSearchText(a.name).compareTo(normalizeSearchText(b.name));
}*/