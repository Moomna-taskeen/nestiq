import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../domain/entities/property.dart';
import '../../data/repositories/property_repository.dart';

class PropertyDraftState {
  final int currentStep;
  final String existingPropertyId;

  // Step 1
  final String title;
  final String description;
  final String category;
  final String listingType;
  final double price;

  // Step 2
  final int bedrooms;
  final int bathrooms;
  final double areaSqft;
  final int floorNumber;
  final String furnishingStatus;

  // Step 3
  final String address;
  final String city;
  final double? latitude;
  final double? longitude;

  // Step 4
  final List<String> amenities;

  // Step 5
  final List<String> localImagePaths; 
  final List<String> uploadedImageUrls;
  final Map<String, double> uploadProgress; 

  final bool isPublishing;
  final bool isDraftLoaded;

  PropertyDraftState({
    this.currentStep = 0,
    this.existingPropertyId = '',
    this.title = '',
    this.description = '',
    this.category = 'Apartment',
    this.listingType = 'Buy',
    this.price = 0,
    this.bedrooms = 1,
    this.bathrooms = 1,
    this.areaSqft = 0,
    this.floorNumber = 0,
    this.furnishingStatus = 'Unfurnished',
    this.address = '',
    this.city = '',
    this.latitude,
    this.longitude,
    this.amenities = const [],
    this.localImagePaths = const [],
    this.uploadedImageUrls = const [],
    this.uploadProgress = const {},
    this.isPublishing = false,
    this.isDraftLoaded = false,
  });

  Map<String, dynamic> toJson() => {
    'currentStep': currentStep,
    'existingPropertyId': existingPropertyId,
    'title': title,
    'description': description,
    'category': category,
    'listingType': listingType,
    'price': price,
    'bedrooms': bedrooms,
    'bathrooms': bathrooms,
    'areaSqft': areaSqft,
    'floorNumber': floorNumber,
    'furnishingStatus': furnishingStatus,
    'address': address,
    'city': city,
    'latitude': latitude,
    'longitude': longitude,
    'amenities': amenities,
    'localImagePaths': localImagePaths,
    'uploadedImageUrls': uploadedImageUrls,
  };

  factory PropertyDraftState.fromJson(Map<String, dynamic> json) => PropertyDraftState(
    currentStep: json['currentStep'] ?? 0,
    existingPropertyId: json['existingPropertyId'] ?? '',
    title: json['title'] ?? '',
    description: json['description'] ?? '',
    category: json['category'] ?? 'Apartment',
    listingType: json['listingType'] ?? 'Buy',
    price: (json['price'] ?? 0).toDouble(),
    bedrooms: json['bedrooms'] ?? 1,
    bathrooms: json['bathrooms'] ?? 1,
    areaSqft: (json['areaSqft'] ?? 0).toDouble(),
    floorNumber: json['floorNumber'] ?? 0,
    furnishingStatus: json['furnishingStatus'] ?? 'Unfurnished',
    address: json['address'] ?? '',
    city: json['city'] ?? '',
    latitude: json['latitude'],
    longitude: json['longitude'],
    amenities: List<String>.from(json['amenities'] ?? []),
    localImagePaths: List<String>.from(json['localImagePaths'] ?? []),
    uploadedImageUrls: List<String>.from(json['uploadedImageUrls'] ?? []),
    isDraftLoaded: true,
  );

  PropertyDraftState copyWith({
    int? currentStep,
    String? existingPropertyId,
    String? title,
    String? description,
    String? category,
    String? listingType,
    double? price,
    int? bedrooms,
    int? bathrooms,
    double? areaSqft,
    int? floorNumber,
    String? furnishingStatus,
    String? address,
    String? city,
    double? latitude,
    double? longitude,
    List<String>? amenities,
    List<String>? localImagePaths,
    List<String>? uploadedImageUrls,
    Map<String, double>? uploadProgress,
    bool? isPublishing,
    bool? isDraftLoaded,
  }) {
    return PropertyDraftState(
      currentStep: currentStep ?? this.currentStep,
      existingPropertyId: existingPropertyId ?? this.existingPropertyId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      listingType: listingType ?? this.listingType,
      price: price ?? this.price,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      areaSqft: areaSqft ?? this.areaSqft,
      floorNumber: floorNumber ?? this.floorNumber,
      furnishingStatus: furnishingStatus ?? this.furnishingStatus,
      address: address ?? this.address,
      city: city ?? this.city,
      latitude: latitude != null ? latitude : this.latitude,
      longitude: longitude != null ? longitude : this.longitude,
      amenities: amenities ?? this.amenities,
      localImagePaths: localImagePaths ?? this.localImagePaths,
      uploadedImageUrls: uploadedImageUrls ?? this.uploadedImageUrls,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      isPublishing: isPublishing ?? this.isPublishing,
      isDraftLoaded: isDraftLoaded ?? this.isDraftLoaded,
    );
  }
}

final postingProvider = StateNotifierProvider<PostingNotifier, PropertyDraftState>((ref) {
  return PostingNotifier(ref.read(propertyRepositoryProvider));
});

class PostingNotifier extends StateNotifier<PropertyDraftState> {
  final PropertyRepository repo;
  Timer? _draftTimer;

  PostingNotifier(this.repo) : super(PropertyDraftState()) {
    _initDraft();
    _draftTimer = Timer.periodic(const Duration(seconds: 30), (_) => _saveDraft());
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    super.dispose();
  }

  Future<void> _initDraft() async {
    try {
      final box = await Hive.openBox('property_drafts');
      final draftStr = box.get('current_draft');
      if (draftStr != null) {
        final map = jsonDecode(draftStr);
        state = PropertyDraftState.fromJson(map);
      } else {
        state = state.copyWith(isDraftLoaded: true);
      }
    } catch (e) {
      state = state.copyWith(isDraftLoaded: true);
    }
  }

  void loadExistingProperty(Property property) {
    state = PropertyDraftState(
      existingPropertyId: property.id,
      title: property.title,
      description: property.description,
      category: property.propertyType,
      listingType: 'Buy',
      price: property.price,
      bedrooms: property.bedrooms,
      bathrooms: property.bathrooms,
      areaSqft: property.areaSqm * 10.7639,
      floorNumber: 0,
      furnishingStatus: 'Unfurnished',
      address: property.location,
      city: property.city,
      latitude: property.latitude,
      longitude: property.longitude,
      amenities: const [],
      localImagePaths: const [],
      uploadedImageUrls: List.from(property.images),
      isDraftLoaded: true,
    );
  }

  Future<void> _saveDraft() async {
    if (!state.isDraftLoaded || state.existingPropertyId.isNotEmpty) return;
    try {
      final box = await Hive.openBox('property_drafts');
      await box.put('current_draft', jsonEncode(state.toJson()));
    } catch(e) {}
  }

  Future<void> clearDraft() async {
    try {
      final box = await Hive.openBox('property_drafts');
      await box.delete('current_draft');
    } catch(e) {}
    state = PropertyDraftState(isDraftLoaded: true);
  }

  void updateStep(int step) => state = state.copyWith(currentStep: step);
  
  void updateField({
    String? title, String? description, String? category, String? listingType, double? price,
    int? bedrooms, int? bathrooms, double? areaSqft, int? floorNumber, String? furnishingStatus,
    String? address, String? city,
  }) {
    state = state.copyWith(
      title: title, description: description, category: category, listingType: listingType, price: price,
      bedrooms: bedrooms, bathrooms: bathrooms, areaSqft: areaSqft, floorNumber: floorNumber, furnishingStatus: furnishingStatus,
      address: address, city: city,
    );
  }

  void updateLocation(LatLng coord) => state = state.copyWith(latitude: coord.latitude, longitude: coord.longitude);

  void toggleAmenity(String amenity) {
    final list = List<String>.from(state.amenities);
    if (list.contains(amenity)) list.remove(amenity);
    else list.add(amenity);
    state = state.copyWith(amenities: list);
  }

  void setLocalImages(List<String> paths) {
    state = state.copyWith(localImagePaths: paths);
  }

  void removeLocalImage(String path) {
    state = state.copyWith(localImagePaths: List.from(state.localImagePaths)..remove(path));
  }

  void removeUploadedImage(String url) {
    state = state.copyWith(uploadedImageUrls: List.from(state.uploadedImageUrls)..remove(url));
  }
  
  void _updateProgress(String path, double progress) {
    state = state.copyWith(
      uploadProgress: Map.from(state.uploadProgress)..[path] = progress,
    );
  }

  Future<bool> publish() async {
    state = state.copyWith(isPublishing: true);
    
    List<String> finalUrls = List.from(state.uploadedImageUrls);
    
    if (state.localImagePaths.isNotEmpty) {
      try {
        final cloudinary = CloudinaryPublic('demo_cloud', 'demo_preset', cache: false);
        for (var path in state.localImagePaths) {
          final res = await cloudinary.uploadFile(
            CloudinaryFile.fromFile(path, folder: 'properties'),
            onProgress: (count, total) => _updateProgress(path, count / total),
          );
          finalUrls.add(res.secureUrl);
        }
      } catch (e) {
        state = state.copyWith(isPublishing: false);
        return false;
      }
    }

    final payload = state.toJson();
    payload['uploadedImageUrls'] = finalUrls; // ensure fully uploaded urls

    final success = await repo.saveProperty(payload);
    
    state = state.copyWith(isPublishing: false);
    if (success) {
      await clearDraft();
    }
    return success;
  }
}
