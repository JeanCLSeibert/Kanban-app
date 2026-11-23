
import 'package:kanban/features/activities/domain/activity_status.dart';
import 'package:kanban/features/explore/domain/explore_sort.dart';

class ExploreFilters {
  final String query;
  final ActivityStatus? status;
  final ExploreSort? sort;

  const ExploreFilters({
    this.query = '',
    this.status,
    this.sort,
  });

  ExploreFilters copyWith({
    String? query,
    ActivityStatus? status,
    ExploreSort? sort,
  }) {
    return ExploreFilters(
      query: query ?? this.query,
      status: status ?? this.status,
      sort: sort ?? this.sort,
    );
  }

  int get activeCount {
    int count = 0;
    if (query.trim().isNotEmpty) count++;
    if (status!=null) count++;

    return count;
  }

  ExploreFilters cleared() {
    return ExploreFilters(sort: sort);
  }

  @override
  bool operator ==(Object other) {
    return other is ExploreFilters &&
        other.query == query &&
        other.status == status &&
        other.sort == sort;
  }

  @override
  int get hashCode => Object.hash(
    query,
    status,
    sort,
  );
}
