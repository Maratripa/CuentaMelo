import 'package:flutter/material.dart';
import 'dart:math';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/item.dart';
import '../theme/theme_extension.dart';

class MapScreen extends StatefulWidget {
  final Item item;

  const MapScreen({super.key, required this.item});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const double _zoomThreshold = 12.0;
  bool _showHeatmap = true;
  late final Set<Marker> _markers;
  late final Set<Heatmap> _heatmaps;
  late CameraPosition _initialPosition;

  @override
  void initState() {
    super.initState();
    _initialPosition = _calculateInitialPosition();
    _markers = _createMarkers();
    _heatmaps = _createHeatmaps();
  }

  CameraPosition _calculateInitialPosition() {
    final entriesWithLoc = widget.item.entries
        .where((e) => e.latitude != null && e.longitude != null)
        .toList();

    if (entriesWithLoc.isEmpty) {
      // Default to 0,0 if no location data
      return const CameraPosition(target: LatLng(0, 0), zoom: 2);
    }

    final lat = entriesWithLoc.last.latitude!;
    final lng = entriesWithLoc.last.longitude!;

    return CameraPosition(target: LatLng(lat, lng), zoom: 10);
  }

  Set<Marker> _createMarkers() {
    final entries = widget.item.entries
        .where((e) => e.latitude != null && e.longitude != null)
        .toList();

    List<Map<String, dynamic>> clusters = [];

    for (var entry in entries) {
      bool addedToCluster = false;
      for (var cluster in clusters) {
        double dist = _calculateDistance(
          entry.latitude!,
          entry.longitude!,
          cluster['lat'],
          cluster['lng'],
        );

        if (dist <= 50) {
          // 50 meters
          cluster['quantity'] += entry.quantity;
          cluster['count'] += 1; // Number of entries
          // Optional: Update centroid? For simplicity, keep first point's location
          addedToCluster = true;
          break;
        }
      }

      if (!addedToCluster) {
        clusters.add({
          'lat': entry.latitude!,
          'lng': entry.longitude!,
          'quantity': entry.quantity,
          'count': 1,
          'date': entry.date,
        });
      }
    }

    return clusters.map((c) {
      return Marker(
        markerId: MarkerId('${c['lat']}_${c['lng']}'),
        position: LatLng(c['lat'], c['lng']),
        infoWindow: InfoWindow(
          title: '${c['quantity']} ${widget.item.emoji}',
          snippet: c['count'] > 1
              ? '${c['count']} entries nearby'
              : c['date'].toString().substring(0, 16),
        ),
      );
    }).toSet();
  }

  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const p = 0.017453292519943295; // Math.PI / 180
    final a =
        0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a)) * 1000; // 2 * R; R = 6371 km
  }

  Set<Heatmap> _createHeatmaps() {
    // Group entries by location to apply logarithmic scaling
    final Map<String, LatLng> uniqueLocations = {};
    final Map<String, double> locationWeights = {};

    final entriesWithLoc = widget.item.entries.where(
      (e) => e.latitude != null && e.longitude != null,
    );

    for (var e in entriesWithLoc) {
      // Using 4 decimal places gives precision of ~11m
      final key =
          '${e.latitude!.toStringAsFixed(4)},${e.longitude!.toStringAsFixed(4)}';
      if (!uniqueLocations.containsKey(key)) {
        uniqueLocations[key] = LatLng(e.latitude!, e.longitude!);
      }
      locationWeights[key] = (locationWeights[key] ?? 0) + e.quantity;
    }

    final points = locationWeights.entries.map((e) {
      return WeightedLatLng(
        uniqueLocations[e.key]!,
        // Logarithmic scaling: log(1 + total_quantity)
        weight: log(1 + e.value),
      );
    }).toList();

    if (points.isEmpty) return {};

    return {
      Heatmap(
        heatmapId: const HeatmapId('item_heatmap'),
        data: points,
        gradient: const HeatmapGradient([
          HeatmapGradientColor(Colors.green, 0.2),
          HeatmapGradientColor(Colors.yellow, 0.5),
          HeatmapGradientColor(Colors.red, 1.0),
        ]),
        radius: HeatmapRadius.fromPixels(20),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.item.emoji} Map'),
        backgroundColor: context.theme.bg,
        foregroundColor: context.theme.text,
      ),
      body: GoogleMap(
        initialCameraPosition: _initialPosition,
        myLocationEnabled: false,
        myLocationButtonEnabled: false,
        rotateGesturesEnabled: true,
        scrollGesturesEnabled: true,
        tiltGesturesEnabled: true,
        zoomGesturesEnabled: true,
        markers: _showHeatmap ? {} : _markers,
        heatmaps: _showHeatmap ? _heatmaps : {},
        onCameraMove: (position) {
          final showHeatmap = position.zoom < _zoomThreshold;
          if (_showHeatmap != showHeatmap) {
            setState(() {
              _showHeatmap = showHeatmap;
            });
          }
        },
      ),
    );
  }
}
