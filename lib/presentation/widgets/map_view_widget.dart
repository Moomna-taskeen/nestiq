import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_cluster_manager/google_maps_cluster_manager.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/property.dart';
import 'property_card.dart';

Future<BitmapDescriptor> getCustomMarker(String text, bool isCluster) async {
  final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(pictureRecorder);
  
  final Paint paint = Paint()..color = isCluster ? Colors.blue.shade700 : const Color(0xFF006C5B);
  
  const double width = 120;
  const double height = 50;
  
  if (isCluster) {
    canvas.drawCircle(const Offset(40, 40), 40, paint);
    
    TextPainter painter = TextPainter(textDirection: TextDirection.ltr);
    painter.text = TextSpan(
      text: text,
      style: const TextStyle(fontSize: 28.0, color: Colors.white, fontWeight: FontWeight.bold),
    );
    painter.layout();
    painter.paint(canvas, Offset(40 - (painter.width / 2), 40 - (painter.height / 2)));
    
    final img = await pictureRecorder.endRecording().toImage(80, 80);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
  } else {
    final RRect rrect = RRect.fromRectAndRadius(const Rect.fromLTWH(0.0, 0.0, width, height), const Radius.circular(12.0));
    canvas.drawRRect(rrect, paint);
    
    final Path path = Path();
    path.moveTo(width / 2 - 8, height);
    path.lineTo(width / 2 + 8, height);
    path.lineTo(width / 2, height + 10);
    path.close();
    canvas.drawPath(path, paint);

    TextPainter painter = TextPainter(textDirection: TextDirection.ltr);
    painter.text = TextSpan(
      text: text,
      style: const TextStyle(fontSize: 18.0, color: Colors.white, fontWeight: FontWeight.bold),
    );
    painter.layout();
    painter.paint(canvas, Offset((width - painter.width) / 2, (height - painter.height) / 2));

    final img = await pictureRecorder.endRecording().toImage(width.toInt(), (height + 10).toInt());
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
  }
}

class MapPropertyItem with ClusterItem {
  final Property property;

  MapPropertyItem(this.property);

  @override
  LatLng get location => LatLng(property.latitude, property.longitude);
}

class MapViewWidget extends StatefulWidget {
  final List<Property> properties;

  const MapViewWidget({super.key, required this.properties});

  @override
  State<MapViewWidget> createState() => _MapViewWidgetState();
}

class _MapViewWidgetState extends State<MapViewWidget> {
  late ClusterManager _manager;
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _manager = _initClusterManager();
  }

  @override
  void didUpdateWidget(covariant MapViewWidget oldWidget) {
    if (oldWidget.properties != widget.properties) {
      _manager.setItems(widget.properties.map((p) => MapPropertyItem(p)).toList());
    }
    super.didUpdateWidget(oldWidget);
  }

  ClusterManager _initClusterManager() {
    return ClusterManager<MapPropertyItem>(
      widget.properties.map((p) => MapPropertyItem(p)).toList(),
      _updateMarkers,
      markerBuilder: _markerBuilder,
      initialZoom: 10.0,
      stopClusteringZoom: 14.0,
    );
  }

  void _updateMarkers(Set<Marker> markers) {
    if (!mounted) return;
    setState(() {
      _markers = markers;
    });
  }

  Future<Marker> _markerBuilder(Cluster<MapPropertyItem> cluster) async {
    final isCluster = cluster.isMultiple;
    final formatCurrency = NumberFormat.compactCurrency(locale: 'en_US', symbol: r'$');
    
    String label = isCluster 
        ? cluster.count.toString() 
        : formatCurrency.format(cluster.items.first.property.price);

    final BitmapDescriptor descriptor = await getCustomMarker(label, isCluster);

    return Marker(
      markerId: MarkerId(cluster.getId()),
      position: cluster.location,
      onTap: () {
        if (isCluster) {
          _mapController?.animateCamera(CameraUpdate.newLatLngZoom(cluster.location, 14.0));
        } else {
          _showPropertyPreview(cluster.items.first.property);
        }
      },
      icon: descriptor,
    );
  }

  void _showPropertyPreview(Property property) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24.0),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PropertyCard(
                property: property,
                width: double.infinity,
                onTap: () {
                  Navigator.pop(context); // close bottom sheet
                  context.push('/property/${property.id}');
                },
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  context.push('/property/${property.id}');
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
                child: const Text('View Details', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _requestLocation() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      try {
        final position = await Geolocator.getCurrentPosition();
        _mapController?.animateCamera(CameraUpdate.newLatLngZoom(
          LatLng(position.latitude, position.longitude),
          14.0,
        ));
      } catch (e) {
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to retrieve location automatically.')));
        }
      }
    } else {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Location Permission Needed'),
            content: const Text('We need location permission to show properties near your exact position. Please enable it in Settings.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              FilledButton(onPressed: () {
                openAppSettings();
                Navigator.pop(context);
              }, child: const Text('Open Settings')),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: const CameraPosition(
            target: LatLng(34.0522, -118.2437),
            zoom: 10,
          ),
          markers: _markers,
          onMapCreated: (GoogleMapController controller) {
            _mapController = controller;
            _manager.setMapId(controller.mapId);
          },
          onCameraMove: _manager.onCameraMove,
          onCameraIdle: _manager.updateMap,
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
        ),
        Positioned(
          bottom: 24,
          right: 24,
          child: FloatingActionButton(
            onPressed: _requestLocation,
            child: const Icon(Icons.my_location),
          ),
        ),
      ],
    );
  }
}
