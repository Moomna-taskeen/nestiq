import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/search_provider.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/property_card.dart';
import '../widgets/map_view_widget.dart';
import '../../domain/entities/property_filter.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _isMapView = false;

  @override
  void initState() {
    super.initState();
    final initialQuery = ref.read(filterProvider).query;
    _searchController.text = initialQuery;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      ref.read(filterProvider.notifier).state = ref.read(filterProvider).copyWith(query: query);
    });
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const FilterBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchResultsAsync = ref.watch(searchResultsProvider);
    // Ignore direct watch requirement of filters locally, the query drives API fetching.

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_isMapView ? Icons.list : Icons.map),
            onPressed: () => setState(() => _isMapView = !_isMapView),
            tooltip: 'Toggle View',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Search areas, property titles...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                InkWell(
                  onTap: _showFilters,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.tune, color: Theme.of(context).colorScheme.primary),
                  ),
                ),
              ],
            ),
          ),

          // Sort Options
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
              children: [
                _buildSortChip('Newest'),
                const SizedBox(width: 8),
                _buildSortChip('Price Low-High'),
                const SizedBox(width: 8),
                _buildSortChip('Price High-Low'),
                const SizedBox(width: 8),
                _buildSortChip('Most Popular'),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Results Area
          Expanded(
            child: searchResultsAsync.when(
              data: (properties) {
                if (_isMapView) {
                   return MapViewWidget(properties: properties);
                }
                
                if (properties.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 80, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        const Text('No properties found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        const Text('Try adjusting your filters', style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: () {
                            _searchController.clear();
                            ref.read(filterProvider.notifier).state = const PropertyFilter();
                          },
                          child: const Text('Reset Filters'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  itemCount: properties.length,
                  itemBuilder: (context, index) {
                    final p = properties[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: PropertyCard(
                        property: p,
                        isLoading: false,
                        width: double.infinity, // Automatically conform to listview boundaries
                        onTap: () => context.push('/property/${p.id}'),
                      ),
                    );
                  },
                );
              },
              loading: () => ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                itemCount: 4,
                itemBuilder: (context, index) => const Padding(
                  padding: EdgeInsets.only(bottom: 16.0),
                  child: PropertyCard(isLoading: true, width: double.infinity),
                ),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 60, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Failed to load results: $error'),
                    TextButton(
                      onPressed: () => ref.refresh(searchResultsProvider), 
                      child: const Text('Retry')
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortChip(String label) {
    final currentSort = ref.watch(filterProvider).sortBy;
    final isSelected = currentSort == label;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (v) {
        if (v) ref.read(filterProvider.notifier).state = ref.read(filterProvider).copyWith(sortBy: label);
      },
      showCheckmark: false,
    );
  }
}
