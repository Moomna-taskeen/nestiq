import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/property.dart';
import '../../data/repositories/property_repository.dart';
import '../../data/repositories/chat_repository.dart';
import '../providers/favorites_provider.dart';
import '../widgets/property_card.dart';

class PropertyDetailScreen extends ConsumerStatefulWidget {
  final String propertyId;

  const PropertyDetailScreen({super.key, required this.propertyId});

  @override
  ConsumerState<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends ConsumerState<PropertyDetailScreen> {
  late final Property _property;
  bool _isDescriptionExpanded = false;
  bool _showSqft = true; // true = Sqft, false = Sqm
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    // In a real app we'd fetch property by ID, assuming we mock it directly:
    _property = Property.mocks.firstWhere((p) => p.id == widget.propertyId, orElse: () => Property.mocks.first);
  }

  void _bookVisit() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (date == null) return;
    
    if(!mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return;

    if(!mounted) return;

    // Show loading indicator
    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));

    final repo = ref.read(propertyRepositoryProvider);
    final success = await repo.bookVisit(_property.id, date, time);

    if(!mounted) return;
    context.pop(); // dismiss loading

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? 'Booking Request Submitted!' : 'Booking failed. Try again later.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFav = ref.watch(favoritesProvider).contains(_property.id);
    final formatCurrency = NumberFormat.currency(locale: 'en_US', symbol: '\$');

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.white.withOpacity(0.8),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => context.pop(),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ref.read(favoritesProvider.notifier).toggleFavorite(_property.id);
        },
        backgroundColor: Colors.white,
        child: Icon(
          isFav ? Icons.favorite : Icons.favorite_border,
          color: isFav ? Colors.red : Colors.grey,
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), offset: const Offset(0, -4), blurRadius: 10),
          ],
        ),
        child: FilledButton(
          onPressed: _bookVisit,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: const Text('Book a Visit', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Image Gallery
            SizedBox(
              height: 350,
              child: Stack(
                children: [
                  PhotoViewGallery.builder(
                    itemCount: _property.images.length,
                    builder: (context, index) {
                      return PhotoViewGalleryPageOptions(
                        imageProvider: CachedNetworkImageProvider(_property.images[index]),
                        initialScale: PhotoViewComputedScale.covered,
                        minScale: PhotoViewComputedScale.covered,
                        maxScale: PhotoViewComputedScale.covered * 2,
                      );
                    },
                    scrollPhysics: const BouncingScrollPhysics(),
                    backgroundDecoration: const BoxDecoration(color: Colors.black),
                    onPageChanged: (index) => setState(() => _currentImageIndex = index),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _property.images.length,
                        (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _currentImageIndex == index ? Theme.of(context).colorScheme.primary : Colors.white54,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2. Title & Price
                  Text(_property.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: Colors.grey, size: 16),
                          const SizedBox(width: 4),
                          Text(_property.location, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey)),
                        ],
                      ),
                      Text(
                        formatCurrency.format(_property.price),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 3. Quick Stats Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStatItem(Icons.bed, '${_property.bedrooms} Beds'),
                      _buildStatItem(Icons.bathtub, '${_property.bathrooms} Baths'),
                      _buildStatItem(Icons.garage, '${_property.garages} Grge'),
                      GestureDetector(
                        onTap: () => setState(() => _showSqft = !_showSqft),
                        child: _buildStatItem(
                          Icons.square_foot, 
                          _showSqft ? '${(_property.areaSqm * 10.7639).round()} sqft' : '${_property.areaSqm.round()} sqm'
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // 4. Description
                  Text('Description', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    _property.description,
                    maxLines: _isDescriptionExpanded ? null : 3,
                    overflow: _isDescriptionExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey[700], height: 1.5),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _isDescriptionExpanded = !_isDescriptionExpanded),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        _isDescriptionExpanded ? 'Read Less' : 'Read More',
                        style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 5. Agent Card
                  Text('Listing Agent', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade200),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundImage: CachedNetworkImageProvider(_property.agent.avatarUrl),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_property.agent.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.star, color: Colors.amber, size: 16),
                                  const SizedBox(width: 4),
                                  Text('${_property.agent.rating} (${_property.agent.reviewsCount} reviews)', style: const TextStyle(color: Colors.grey)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              style: IconButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primaryContainer),
                              icon: Icon(Icons.call, color: Theme.of(context).colorScheme.primary),
                              onPressed: () {},
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              style: IconButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary),
                              icon: const Icon(Icons.message, color: Colors.white),
                              onPressed: () async {
                                 final repo = ref.read(chatRepositoryProvider);
                                 final cId = await repo.createConversation(_property.id, _property.agent.id);
                                 if(context.mounted) context.push('/chat/$cId');
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 6. Map Integration
                  Text('Location', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      height: 200,
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: LatLng(_property.latitude, _property.longitude),
                          zoom: 15,
                        ),
                        markers: {
                          Marker(
                            markerId: const MarkerId('propertyLoc'),
                            position: LatLng(_property.latitude, _property.longitude),
                          ),
                        },
                        zoomControlsEnabled: false,
                        mapToolbarEnabled: false,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 7. Similar Properties
                  Text('Similar Properties', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            
            // Render similar properties outside horizontal padding for bleeding edge effect
            SizedBox(
              height: 280,
              child: Consumer(
                builder: (context, ref, child) {
                  final similarAsync = ref.watch(similarPropertiesProvider(_property.id));
                  
                  return similarAsync.when(
                    data: (properties) {
                      if (properties.isEmpty) {
                        return const Center(child: Text('No similar properties found.'));
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        scrollDirection: Axis.horizontal,
                        itemCount: properties.length,
                        itemBuilder: (context, index) {
                          return PropertyCard(
                            property: properties[index],
                            onTap: () => context.push('/property/${properties[index].id}'),
                          );
                        },
                      );
                    },
                    loading: () => ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        scrollDirection: Axis.horizontal,
                        itemCount: 3,
                        itemBuilder: (context, index) => const PropertyCard(isLoading: true),
                    ),
                    error: (error, stack) => Center(child: Text('Error: $error')),
                  );
                },
              ),
            ),
            const SizedBox(height: 48), // Bottom padding
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.grey[700]),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }
}
