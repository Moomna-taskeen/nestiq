import 'package:flutter/material.dart';

class PropertyFilter {
  final String query;
  final String listingType;
  final List<String> propertyTypes;
  final RangeValues priceRange;
  final int minBedrooms;
  final int minBathrooms;
  final double minArea;
  final double maxArea;
  final List<String> amenities;
  final String sortBy;

  const PropertyFilter({
    this.query = '',
    this.listingType = 'Buy',
    this.propertyTypes = const [],
    this.priceRange = const RangeValues(0, 5000000),
    this.minBedrooms = 0,
    this.minBathrooms = 0,
    this.minArea = 0,
    this.maxArea = 10000,
    this.amenities = const [],
    this.sortBy = 'Newest',
  });

  PropertyFilter copyWith({
    String? query,
    String? listingType,
    List<String>? propertyTypes,
    RangeValues? priceRange,
    int? minBedrooms,
    int? minBathrooms,
    double? minArea,
    double? maxArea,
    List<String>? amenities,
    String? sortBy,
  }) {
    return PropertyFilter(
      query: query ?? this.query,
      listingType: listingType ?? this.listingType,
      propertyTypes: propertyTypes ?? this.propertyTypes,
      priceRange: priceRange ?? this.priceRange,
      minBedrooms: minBedrooms ?? this.minBedrooms,
      minBathrooms: minBathrooms ?? this.minBathrooms,
      minArea: minArea ?? this.minArea,
      maxArea: maxArea ?? this.maxArea,
      amenities: amenities ?? this.amenities,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}
