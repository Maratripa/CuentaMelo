import 'package:flutter/material.dart';
import 'dart:math';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/item.dart';
import '../theme/theme_extension.dart';
import '../screens/map_screen.dart';

class StatsMapSection extends StatelessWidget {
  final Item item;

  const StatsMapSection({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    // Only show map if there are entries with location
    final hasLocations = item.entries.any(
      (e) => e.latitude != null && e.longitude != null,
    );

    if (!hasLocations) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Locations',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: context.theme.text,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: context.theme.bgLight,
              // Add shadow
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                _buildStaticMap(context),
                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => MapScreen(item: item),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaticMap(BuildContext context) {
    final entriesWithLoc = item.entries
        .where((e) => e.latitude != null && e.longitude != null)
        .toList();

    LatLng target;
    double zoom;

    if (entriesWithLoc.isNotEmpty) {
      target = LatLng(
        entriesWithLoc.last.latitude!,
        entriesWithLoc.last.longitude!,
      );
      zoom = 10;

      // Generate simple heatmap for preview
      // Group entries by location to apply logarithmic scaling
      final Map<String, LatLng> uniqueLocations = {};
      final Map<String, double> locationWeights = {};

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
          // This prevents high-frequency locations from overwhelming low-frequency ones
          weight: log(1 + e.value),
        );
      }).toList();

      // Use Lite mode if possible or just disable gestures
      return GoogleMap(
        initialCameraPosition: CameraPosition(target: target, zoom: zoom),
        liteModeEnabled: false, // Heatmaps might not work in lite mode
        zoomControlsEnabled: false,
        zoomGesturesEnabled: false,
        scrollGesturesEnabled: false,
        tiltGesturesEnabled: false,
        rotateGesturesEnabled: false,
        myLocationButtonEnabled: false,
        mapToolbarEnabled: false,
        heatmaps: {
          Heatmap(
            heatmapId: const HeatmapId('preview'),
            data: points,
            radius: HeatmapRadius.fromPixels(20),
            gradient: const HeatmapGradient([
              HeatmapGradientColor(Colors.green, 0.2),
              HeatmapGradientColor(Colors.red, 1.0),
            ]),
          ),
        },
      );
    }

    return Container(color: context.theme.bgLight);
  }
}
