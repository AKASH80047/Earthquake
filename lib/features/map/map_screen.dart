import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import 'package:earthquake/core/theme/app_theme.dart';
import 'package:earthquake/providers/earthquake_provider.dart';
import 'package:earthquake/providers/location_provider.dart';
import 'package:earthquake/providers/settings_provider.dart';
import 'package:earthquake/models/earthquake_model.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final MapController _mapController = MapController();
  
  // Toggles for extra layers
  bool _showHospitals = false;
  bool _showShelters = false;
  bool _showSafeZones = false;

  // Selected marker details overlay
  EarthquakeFeature? _focusedEarthquake;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eqState = ref.watch(earthquakeProvider);
    final locState = ref.watch(locationProvider);
    final isDark = ref.watch(settingsProvider).isDarkMode;

    final userCenter = LatLng(locState.latitude, locState.longitude);

    // List of markers
    final List<Marker> markers = [];

    // 1. User location marker
    markers.add(
      Marker(
        point: userCenter,
        width: 60,
        height: 60,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer pulse circle
            _PulsingMarkerRing(),
            Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
                border: Border(
                  top: BorderSide(color: Colors.white, width: 2),
                  bottom: BorderSide(color: Colors.white, width: 2),
                  left: BorderSide(color: Colors.white, width: 2),
                  right: BorderSide(color: Colors.white, width: 2),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    // 2. Earthquake markers
    for (final eq in eqState.filteredEarthquakes) {
      final lat = eq.latitude;
      final lng = eq.longitude;
      // Skip invalid coordinates
      if (lat < -90 || lat > 90 || lng < -180 || lng > 180) continue;

      final double markerSize = 25.0 + (eq.magnitude * 3);
      final color = AppTheme.getMagnitudeColor(eq.magnitude);

      markers.add(
        Marker(
          point: LatLng(lat, lng),
          width: markerSize,
          height: markerSize,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _focusedEarthquake = eq;
              });
              _mapController.move(LatLng(lat, lng), 6.5);
            },
            child: Container(
              decoration: BoxDecoration(
                color: color.withOpacity(0.35),
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  eq.magnitude.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    // 3. Mock overlays markers (Safe Zones, Hospitals, Shelters)
    if (_showHospitals) {
      markers.addAll(_getMockHospitals(userCenter));
    }
    if (_showShelters) {
      markers.addAll(_getMockShelters(userCenter));
    }
    if (_showSafeZones) {
      markers.addAll(_getMockSafeZones(userCenter));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Earthquake Map'),
        actions: [
          IconButton(
            icon: const Icon(Icons.gps_fixed),
            onPressed: () {
              _mapController.move(userCenter, 5.0);
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // OpenStreetMap
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: userCenter,
              initialZoom: 4.5,
              maxZoom: 18.0,
              minZoom: 2.0,
            ),
            children: [
              TileLayer(
                urlTemplate: isDark
                    // Dark theme map tiles
                    ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'
                    // Light theme map tiles
                    : 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.earthquake.alertapp',
              ),
              MarkerLayer(markers: markers),
            ],
          ),

          // Filters Floating Column (Upper Right)
          Positioned(
            top: 16,
            right: 16,
            child: Column(
              children: [
                _buildMapToggle(
                  Icons.local_hospital,
                  'Hospitals',
                  _showHospitals,
                  Colors.red,
                  () => setState(() => _showHospitals = !_showHospitals),
                ),
                const SizedBox(height: 8),
                _buildMapToggle(
                  Icons.hotel,
                  'Shelters',
                  _showShelters,
                  Colors.blue,
                  () => setState(() => _showShelters = !_showShelters),
                ),
                const SizedBox(height: 8),
                _buildMapToggle(
                  Icons.verified_user,
                  'Safe Zones',
                  _showSafeZones,
                  Colors.green,
                  () => setState(() => _showSafeZones = !_showSafeZones),
                ),
              ],
            ),
          ),

          // Bottom Popup Card for Selected Earthquake
          if (_focusedEarthquake != null)
            Positioned(
              bottom: 24,
              left: 16,
              right: 16,
              child: _buildDetailsCard(_focusedEarthquake!, isDark),
            ),
        ],
      ),
    );
  }

  Widget _buildMapToggle(
      IconData icon, String tooltip, bool active, Color color, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: active ? color : Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(
          icon,
          color: active ? Colors.white : Colors.grey[800],
        ),
        tooltip: tooltip,
        onPressed: onTap,
      ),
    );
  }

  Widget _buildDetailsCard(EarthquakeFeature eq, bool isDark) {
    final magColor = AppTheme.getMagnitudeColor(eq.magnitude);
    return Card(
      color: isDark ? const Color(0xFF1C2229) : Colors.white,
      elevation: 8,
      shadowColor: Colors.black.withOpacity(0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: Colors.white.withOpacity(isDark ? 0.08 : 0.4),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Magnitude display
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: magColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: magColor),
                  ),
                  child: Text(
                    'M ${eq.magnitude.toStringAsFixed(1)}',
                    style: TextStyle(
                      color: magColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    eq.place,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () {
                    setState(() {
                      _focusedEarthquake = null;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatLabel('Depth', '${eq.depth.toStringAsFixed(1)} km', isDark),
                _buildStatLabel('Tsunami', eq.hasTsunami ? '⚠️ YES' : 'No Warning', isDark),
                _buildStatLabel('Time', DateTime.fromMillisecondsSinceEpoch(eq.timeMs).toString().substring(11, 16), isDark),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ref.read(earthquakeProvider.notifier).selectEarthquake(eq);
                context.push('/details');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('View Full Analytical Report'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatLabel(String label, String value, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.white60 : Colors.black54,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Generate Mock Markers around user location
  List<Marker> _getMockHospitals(LatLng center) {
    return [
      LatLng(center.latitude + 0.15, center.longitude - 0.25),
      LatLng(center.latitude - 0.22, center.longitude + 0.35),
    ].map((pos) {
      return Marker(
        point: pos,
        width: 32,
        height: 32,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.red,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.local_hospital, color: Colors.white, size: 18),
        ),
      );
    }).toList();
  }

  List<Marker> _getMockShelters(LatLng center) {
    return [
      LatLng(center.latitude + 0.32, center.longitude + 0.12),
      LatLng(center.latitude - 0.11, center.longitude - 0.42),
    ].map((pos) {
      return Marker(
        point: pos,
        width: 32,
        height: 32,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.blue,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.hotel, color: Colors.white, size: 18),
        ),
      );
    }).toList();
  }

  List<Marker> _getMockSafeZones(LatLng center) {
    return [
      LatLng(center.latitude - 0.25, center.longitude - 0.15),
      LatLng(center.latitude + 0.28, center.longitude - 0.35),
    ].map((pos) {
      return Marker(
        point: pos,
        width: 32,
        height: 32,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.green,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.verified_user, color: Colors.white, size: 18),
        ),
      );
    }).toList();
  }
}

// User location pulsing marker ring animation
class _PulsingMarkerRing extends StatefulWidget {
  @override
  State<_PulsingMarkerRing> createState() => _PulsingMarkerRingState();
}

class _PulsingMarkerRingState extends State<_PulsingMarkerRing> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _animation = Tween<double>(begin: 12.0, end: 40.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: _animation.value,
          height: _animation.value,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.blue.withOpacity(1.0 - (_animation.value / 40.0)),
          ),
        );
      },
    );
  }
}
