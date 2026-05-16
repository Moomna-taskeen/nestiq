import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/dio_client.dart';
import '../../domain/entities/property.dart';
import '../../domain/entities/property_filter.dart';

final propertyRepositoryProvider = Provider<PropertyRepository>((ref) {
  return PropertyRepository(ref.read(dioProvider));
});

final similarPropertiesProvider = FutureProvider.family<List<Property>, String>((ref, id) async {
  final repo = ref.read(propertyRepositoryProvider);
  return repo.getSimilarProperties(id);
});

class PropertyRepository {
  final Dio _dio;
  
  PropertyRepository(this._dio);

  Future<List<Property>> getSimilarProperties(String id) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      return Property.mocks.where((p) => p.id != id).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> saveProperty(Map<String, dynamic> propertyData) async {
    try {
      await Future.delayed(const Duration(seconds: 2)); // Emulate network save
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> bookVisit(String propertyId, DateTime date, TimeOfDay time) async {
    try {
      await Future.delayed(const Duration(seconds: 1));
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<Property>> searchProperties(PropertyFilter filter) async {
    try {
      // Simulate network request: GET /api/properties/search?q=...
      await Future.delayed(const Duration(milliseconds: 1500));
      
      List<Property> results = List.from(Property.mocks);

      if (filter.query.isNotEmpty) {
        results = results.where((p) => 
          p.title.toLowerCase().contains(filter.query.toLowerCase()) || 
          p.location.toLowerCase().contains(filter.query.toLowerCase())
        ).toList();
      }

      if (filter.propertyTypes.isNotEmpty) {
        results = results.where((p) => filter.propertyTypes.contains(p.propertyType) || filter.propertyTypes.any((t) => t.toLowerCase() == p.propertyType)).toList();
      }

      if (filter.minBedrooms > 0) results = results.where((p) => p.bedrooms >= filter.minBedrooms).toList();
      if (filter.minBathrooms > 0) results = results.where((p) => p.bathrooms >= filter.minBathrooms).toList();
      
      results = results.where((p) => p.price >= filter.priceRange.start && p.price <= filter.priceRange.end).toList();

      if (filter.sortBy == 'Price Low-High') {
        results.sort((a, b) => a.price.compareTo(b.price));
      } else if (filter.sortBy == 'Price High-Low') {
        results.sort((a, b) => b.price.compareTo(a.price));
      }

      return results;
    } catch (e) {
      throw Exception('Search failed');
    }
  }
}
