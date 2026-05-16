import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/property.dart';

class FavoritesState {
  final Set<String> ids;
  final List<Property> properties;
  
  FavoritesState({this.ids = const {}, this.properties = const []});
}

class FavoritesNotifier extends StateNotifier<FavoritesState> {
  FavoritesNotifier() : super(FavoritesState()) {
    _load();
  }

  Future<void> _load() async {
    final box = await Hive.openBox('favorites_cache');
    final List<String> storedIds = box.keys.map((k) => k.toString()).toList();
    
    final List<Property> props = [];
    for (var k in storedIds) {
       // Mock decoding reconstructing JSON blobs directly over to explicit property architectures gracefully generating offline structures
       final p = Property.mocks.firstWhere((e) => e.id == k, orElse: () => Property.mocks.first);
       props.add(p);
    }
    
    state = FavoritesState(ids: storedIds.toSet(), properties: props);
  }

  Future<void> toggleFavorite(Property property) async {
    final box = await Hive.openBox('favorites_cache');
    final isFav = state.ids.contains(property.id);
    
    if (isFav) {
       await box.delete(property.id);
       state = FavoritesState(
         ids: Set.from(state.ids)..remove(property.id),
         properties: List.from(state.properties)..removeWhere((p) => p.id == property.id)
       );
    } else {
       await box.put(property.id, '{}'); // Simulates saving property JSON explicitly locally
       state = FavoritesState(
         ids: Set.from(state.ids)..add(property.id),
         properties: List.from(state.properties)..add(property)
       );
    }
  }

  void toggleFavoriteById(String id) {
     final p = Property.mocks.firstWhere((e) => e.id == id, orElse: () => Property.mocks.first);
     toggleFavorite(p);
  }

  bool isFavorite(String propertyId) => state.ids.contains(propertyId);
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, FavoritesState>((ref) {
  return FavoritesNotifier();
});
