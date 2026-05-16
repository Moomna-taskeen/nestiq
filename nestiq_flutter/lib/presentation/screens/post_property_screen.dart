import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../providers/posting_provider.dart';

class PostPropertyScreen extends ConsumerStatefulWidget {
  const PostPropertyScreen({super.key});

  @override
  ConsumerState<PostPropertyScreen> createState() => _PostPropertyScreenState();
}

class _PostPropertyScreenState extends ConsumerState<PostPropertyScreen> {
  final PageController _pageController = PageController();

  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  
  final _categories = ['Apartment', 'Villa', 'Studio', 'Penthouse', 'Land', 'Commercial'];
  final _furnishing = ['Unfurnished', 'Semi-Furnished', 'Fully Furnished'];
  final _amenitiesList = ['Parking', 'Pool', 'Gym', 'Garden', 'Security', 'Elevator', 'Balcony', 'AC', 'Heating'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncControllers();
    });
  }

  void _syncControllers() {
    final state = ref.read(postingProvider);
    if (_titleController.text.isEmpty) _titleController.text = state.title;
    if (_descController.text.isEmpty) _descController.text = state.description;
    if (_priceController.text.isEmpty && state.price > 0) _priceController.text = state.price.toString();
    if (_addressController.text.isEmpty) _addressController.text = state.address;
    if (_cityController.text.isEmpty) _cityController.text = state.city;
  }

  @override
  void dispose() {
    _pageController.dispose();
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _nextStep() {
    FocusScope.of(context).unfocus();
    final act = ref.read(postingProvider.notifier);
    final current = ref.read(postingProvider).currentStep;
    if (current < 5) {
      act.updateStep(current + 1);
      _pageController.animateToPage(current + 1, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  void _prevStep() {
    FocusScope.of(context).unfocus();
    final act = ref.read(postingProvider.notifier);
    final current = ref.read(postingProvider).currentStep;
    if (current > 0) {
      act.updateStep(current - 1);
      _pageController.animateToPage(current - 1, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      context.pop();
    }
  }
  
  void _jumpTo(int step) {
     FocusScope.of(context).unfocus();
     ref.read(postingProvider.notifier).updateStep(step);
     _pageController.animateToPage(step, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  void _saveInputs() {
    ref.read(postingProvider.notifier).updateField(
      title: _titleController.text,
      description: _descController.text,
      price: double.tryParse(_priceController.text) ?? 0,
      address: _addressController.text,
      city: _cityController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(postingProvider);

    if (!state.isDraftLoaded) {
       return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Post Property'),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (state.currentStep + 1) / 6,
            minHeight: 6,
            backgroundColor: Colors.grey.shade200,
            color: Theme.of(context).colorScheme.primary,
          ),
          
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStep1(state),
                _buildStep2(state),
                _buildStep3(state),
                _buildStep4(state),
                _buildStep5(state),
                _buildStep6(state),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
            ),
            child: Row(
              children: [
                if (state.currentStep > 0 && !state.isPublishing)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                         _saveInputs();
                         _prevStep();
                      },
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      child: const Text('Back'),
                    ),
                  ),
                if (state.currentStep > 0) const SizedBox(width: 16),
                
                if (state.currentStep < 5)
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        _saveInputs();
                        _nextStep();
                      },
                      style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      child: const Text('Next Step', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  )
                else
                  Expanded(
                    child: FilledButton(
                      onPressed: state.isPublishing ? null : () async {
                         _saveInputs();
                         final success = await ref.read(postingProvider.notifier).publish();
                         if (success && mounted) {
                             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Property Published Successfully!')));
                             context.pop();
                         } else if (mounted) {
                             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to publish.')));
                         }
                      },
                      style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      child: state.isPublishing 
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Publish Property', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
          )
        ],
      ),
    );
  }

  // --- Step 1: Basic Info ---
  Widget _buildStep1(PropertyDraftState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Basic Information', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Buy', label: Text('Sell')),
              ButtonSegment(value: 'Rent', label: Text('Rent')),
            ],
            selected: {state.listingType},
            onSelectionChanged: (val) => ref.read(postingProvider.notifier).updateField(listingType: val.first),
            style: SegmentedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            value: state.category,
            decoration: const InputDecoration(labelText: 'Property Category', border: OutlineInputBorder()),
            items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => ref.read(postingProvider.notifier).updateField(category: v),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Property Title', hintText: 'e.g. Modern Villa in Beverly Hills', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _priceController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Price', prefixText: r'$ ', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _descController,
            maxLines: 5,
            decoration: const InputDecoration(labelText: 'Description', alignLabelWithHint: true, border: OutlineInputBorder()),
          ),
        ],
      ),
    );
  }

  // --- Step 2: Details ---
  Widget _buildStep2(PropertyDraftState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Property Details', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: _buildStepperCtrl(
                   'Bedrooms', state.bedrooms, 
                   (v) => ref.read(postingProvider.notifier).updateField(bedrooms: v)
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStepperCtrl(
                   'Bathrooms', state.bathrooms, 
                   (v) => ref.read(postingProvider.notifier).updateField(bathrooms: v)
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: state.areaSqft.toString(),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Area (sqft)', border: OutlineInputBorder()),
                  onChanged: (v) => ref.read(postingProvider.notifier).updateField(areaSqft: double.tryParse(v) ?? 0),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  initialValue: state.floorNumber.toString(),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Floor Number', border: OutlineInputBorder()),
                  onChanged: (v) => ref.read(postingProvider.notifier).updateField(floorNumber: int.tryParse(v) ?? 0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          DropdownButtonFormField<String>(
            value: state.furnishingStatus,
            decoration: const InputDecoration(labelText: 'Furnishing Status', border: OutlineInputBorder()),
            items: _furnishing.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => ref.read(postingProvider.notifier).updateField(furnishingStatus: v),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStepperCtrl(String label, int value, Function(int) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          height: 48,
          decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(icon: const Icon(Icons.remove), onPressed: () => onChanged(value > 0 ? value - 1 : 0)),
              Text('$value', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              IconButton(icon: const Icon(Icons.add), onPressed: () => onChanged(value + 1)),
            ],
          ),
        ),
      ],
    );
  }

  // --- Step 3: Location ---
  Widget _buildStep3(PropertyDraftState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Location Details', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),

          TextField(
            controller: _addressController,
            decoration: const InputDecoration(labelText: 'Street Address', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          
          TextField(
            controller: _cityController,
            decoration: const InputDecoration(labelText: 'City / Region', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 24),

          const Text('Pin Location on Map', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            height: 300,
            decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(12)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: state.latitude != null ? LatLng(state.latitude!, state.longitude!) : const LatLng(34.0522, -118.2437),
                  zoom: 12,
                ),
                onTap: (latlng) {
                   ref.read(postingProvider.notifier).updateLocation(latlng);
                },
                markers: state.latitude != null ? {
                  Marker(
                    markerId: const MarkerId('selected_pin'),
                    position: LatLng(state.latitude!, state.longitude!),
                    infoWindow: const InfoWindow(title: 'Selected Location'),
                  )
                } : {},
                zoomGesturesEnabled: true,
                zoomControlsEnabled: false,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Step 4: Amenities ---
  Widget _buildStep4(PropertyDraftState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Amenities', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Select all features that apply to your property.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _amenitiesList.map((am) {
              final isSelected = state.amenities.contains(am);
              return FilterChip(
                label: Text(am),
                selected: isSelected,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                onSelected: (_) => ref.read(postingProvider.notifier).toggleAmenity(am),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // --- Step 5: Media ---
  Widget _buildStep5(PropertyDraftState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Property Media', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Upload up to 12 images. Try prioritizing wide-shots and clear ambient lighting.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),

          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              // Uploaded Images
              ...state.uploadedImageUrls.map((url) => _buildImageTile(url, false)),
              // Local Images
              ...state.localImagePaths.map((path) => _buildImageTile(path, true, progress: state.uploadProgress[path])),
              // Add Button
              if (state.uploadedImageUrls.length + state.localImagePaths.length < 12)
                InkWell(
                  onTap: () async {
                    final picker = ImagePicker();
                    final files = await picker.pickMultiImage(imageQuality: 85);
                    if (files.isNotEmpty) {
                      final current = ref.read(postingProvider).localImagePaths;
                      final newPaths = files.map((f) => f.path).toList();
                      ref.read(postingProvider.notifier).setLocalImages([...current, ...newPaths].take(12 - state.uploadedImageUrls.length).toList());
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                    ),
                    child: const Icon(Icons.add_a_photo, color: Colors.grey, size: 32),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImageTile(String source, bool isLocal, {double? progress}) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 100,
            height: 100,
            child: isLocal 
              ? Image.file(File(source), fit: BoxFit.cover)
              : Image.network(source, fit: BoxFit.cover),
          ),
        ),
        if (progress != null && progress < 1.0)
          Positioned.fill(
            child: Container(
              color: Colors.black54,
              child: Center(
                child: CircularProgressIndicator(value: progress, color: Colors.white),
              ),
            ),
          ),
        Positioned(
          top: -8,
          right: -8,
          child: IconButton(
            icon: const Icon(Icons.remove_circle, color: Colors.red),
            onPressed: () {
              if (isLocal) {
                ref.read(postingProvider.notifier).removeLocalImage(source);
              } else {
                ref.read(postingProvider.notifier).removeUploadedImage(source);
              }
            },
          ),
        ),
      ],
    );
  }

  // --- Step 6: Review ---
  Widget _buildStep6(PropertyDraftState state) {
    _saveInputs(); // Ensure latest text is captured natively out of view cycle
    final fmt = NumberFormat.compactCurrency(locale: 'en_US', symbol: r'$');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Review & Publish', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          
          _buildReviewCard('Basic Info', 0, [
            Text('Title: ${state.title.isNotEmpty ? state.title : "N/A"}'),
            Text('Price: ${fmt.format(state.price)}'),
            Text('Category: ${state.category} for ${state.listingType}'),
          ]),
          const SizedBox(height: 16),

          _buildReviewCard('Details', 1, [
            Text('${state.bedrooms} Beds, ${state.bathrooms} Baths'),
            Text('Area: ${state.areaSqft} sqft, Floor: ${state.floorNumber}'),
            Text('Status: ${state.furnishingStatus}'),
          ]),
          const SizedBox(height: 16),

          _buildReviewCard('Location', 2, [
            Text(state.address.isNotEmpty ? state.address : 'No address'),
            Text(state.city.isNotEmpty ? state.city : 'No city'),
            Text(state.latitude != null ? 'Map Pin: Included' : 'Map Pin: Missing', style: TextStyle(color: state.latitude != null ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 16),

          _buildReviewCard('Amenities & Media', 3, [
             Text('${state.amenities.length} Amenities Selected'),
             Text('${state.localImagePaths.length + state.uploadedImageUrls.length} Images Added'),
          ]),
        ],
      ),
    );
  }

  Widget _buildReviewCard(String title, int stepIndex, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              TextButton(onPressed: () => _jumpTo(stepIndex), child: const Text('Edit')),
            ],
          ),
          const Divider(),
          const SizedBox(height: 8),
          ...children.map((c) => Padding(padding: const EdgeInsets.only(bottom: 4), child: c)),
        ],
      ),
    );
  }
}
