import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/property_filter.dart';
import '../providers/search_provider.dart';

class FilterBottomSheet extends ConsumerStatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  ConsumerState<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends ConsumerState<FilterBottomSheet> {
  late PropertyFilter _localFilter;

  final List<String> _propTypeOptions = ['Apartment', 'Villa', 'Studio', 'Penthouse', 'Land', 'Commercial'];
  final List<String> _amenitiesOptions = ['Parking', 'Pool', 'Gym', 'Garden', 'Security', 'AC', 'Heating'];

  @override
  void initState() {
    super.initState();
    _localFilter = ref.read(filterProvider);
  }

  void _apply() {
    ref.read(filterProvider.notifier).state = _localFilter;
    Navigator.of(context).pop();
  }

  void _reset() {
    setState(() => _localFilter = const PropertyFilter());
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Filters', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  TextButton(onPressed: _reset, child: const Text('Reset', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
                ],
              ),
              const Divider(),
              
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    const SizedBox(height: 16),
                    const Text('Listing Type', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'Buy', label: Text('Buy')),
                        ButtonSegment(value: 'Rent', label: Text('Rent')),
                      ],
                      selected: {_localFilter.listingType},
                      onSelectionChanged: (Set<String> newSelection) {
                        setState(() => _localFilter = _localFilter.copyWith(listingType: newSelection.first));
                      },
                    ),

                    const SizedBox(height: 24),
                    const Text('Property Type', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _propTypeOptions.map((type) {
                        final isSelected = _localFilter.propertyTypes.contains(type);
                        return FilterChip(
                          label: Text(type),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              final types = List<String>.from(_localFilter.propertyTypes);
                              if (selected) types.add(type);
                              else types.remove(type);
                              _localFilter = _localFilter.copyWith(propertyTypes: types);
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 24),
                    const Text('Price Range', style: TextStyle(fontWeight: FontWeight.bold)),
                    RangeSlider(
                      values: _localFilter.priceRange,
                      min: 0,
                      max: 5000000,
                      divisions: 50,
                      labels: RangeLabels('\$${_localFilter.priceRange.start.round()}', '\$${_localFilter.priceRange.end.round()}'),
                      onChanged: (values) => setState(() => _localFilter = _localFilter.copyWith(priceRange: values)),
                    ),

                    const SizedBox(height: 24),
                    const Text('Rooms', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _localFilter.minBedrooms,
                            decoration: const InputDecoration(labelText: 'Bedrooms', border: OutlineInputBorder()),
                            items: List.generate(6, (i) => DropdownMenuItem(value: i, child: Text(i == 0 ? 'Any' : '$i+'))),
                            onChanged: (val) => setState(() => _localFilter = _localFilter.copyWith(minBedrooms: val)),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _localFilter.minBathrooms,
                            decoration: const InputDecoration(labelText: 'Bathrooms', border: OutlineInputBorder()),
                            items: List.generate(5, (i) => DropdownMenuItem(value: i, child: Text(i == 0 ? 'Any' : '$i+'))),
                            onChanged: (val) => setState(() => _localFilter = _localFilter.copyWith(minBathrooms: val)),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                    const Text('Area (sqft)', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            initialValue: _localFilter.minArea.toString(),
                            decoration: const InputDecoration(labelText: 'Min', border: OutlineInputBorder()),
                            keyboardType: TextInputType.number,
                            onChanged: (v) => _localFilter = _localFilter.copyWith(minArea: double.tryParse(v) ?? 0.0),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            initialValue: _localFilter.maxArea.toString(),
                            decoration: const InputDecoration(labelText: 'Max', border: OutlineInputBorder()),
                            keyboardType: TextInputType.number,
                            onChanged: (v) => _localFilter = _localFilter.copyWith(maxArea: double.tryParse(v) ?? 10000.0),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                    const Text('Amenities', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _amenitiesOptions.map((am) {
                        final isSelected = _localFilter.amenities.contains(am);
                        return FilterChip(
                          label: Text(am),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              final list = List<String>.from(_localFilter.amenities);
                              if (selected) list.add(am);
                              else list.remove(am);
                              _localFilter = _localFilter.copyWith(amenities: list);
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 48),
                  ],
                ),
              ),

              // Apply Button
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _apply,
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: const Text('Apply Filters', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
