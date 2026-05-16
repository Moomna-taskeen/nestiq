import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/property_filter.dart';
import '../../domain/entities/property.dart';
import '../../data/repositories/property_repository.dart';

final filterProvider = StateProvider<PropertyFilter>((ref) => const PropertyFilter());

class SearchResultsNotifier extends AsyncNotifier<List<Property>> {
  @override
  Future<List<Property>> build() async {
    final filter = ref.watch(filterProvider);
    return _fetchResults(filter);
  }

  Future<List<Property>> _fetchResults(PropertyFilter filter) async {
    final repo = ref.read(propertyRepositoryProvider);
    return await repo.searchProperties(filter);
  }
}

final searchResultsProvider = AsyncNotifierProvider<SearchResultsNotifier, List<Property>>(() {
  return SearchResultsNotifier();
});
