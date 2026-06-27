import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:earthquake/core/theme/app_theme.dart';
import 'package:earthquake/providers/earthquake_provider.dart';
import 'package:earthquake/providers/location_provider.dart';
import 'package:earthquake/providers/auth_provider.dart';
import 'package:earthquake/providers/settings_provider.dart';
import 'package:earthquake/utils/helper_function.dart';
import 'package:earthquake/models/earthquake_model.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch location and earthquakes on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(locationProvider.notifier).fetchLocation();
    });
  }

  @override
  Widget build(BuildContext context) {
    final eqState = ref.watch(earthquakeProvider);
    final locState = ref.watch(locationProvider);
    final authState = ref.watch(authProvider);
    final settings = ref.watch(settingsProvider);

    final isDark = settings.isDarkMode;
    final cardColor = isDark ? const Color(0xFF1E252D) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white60 : Colors.black54;

    final latestEvent = eqState.earthquakes.isNotEmpty ? eqState.earthquakes.first : null;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [const Color(0xFF0F1216), const Color(0xFF1A1F26)]
                : [const Color(0xFFEDF1F6), const Color(0xFFF5F7FA)],
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              await ref.read(locationProvider.notifier).fetchLocation();
              await ref.read(earthquakeProvider.notifier).fetchEarthquakes();
            },
            color: AppTheme.primaryColor,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row
                  _buildHeader(authState, textColor, subTextColor),
                  const SizedBox(height: 24),

                  // Location Card
                  _buildLocationCard(locState, cardColor, textColor, subTextColor),
                  const SizedBox(height: 24),

                  // Earthquake Summary Status Card
                  if (eqState.isLoading)
                    _buildLoadingSkeleton(cardColor)
                  else if (eqState.errorMessage != null && eqState.earthquakes.isEmpty)
                    _buildErrorCard(eqState.errorMessage!, cardColor, textColor)
                  else
                    _buildSummaryCard(eqState, cardColor, textColor, subTextColor),

                  const SizedBox(height: 24),

                  // Latest Earthquake Highlight (Stat Grid)
                  if (latestEvent != null && !eqState.isLoading) ...[
                    Text(
                      'Latest Major Event',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildLatestEventGrid(latestEvent, cardColor, textColor, subTextColor),
                    const SizedBox(height: 24),
                  ],

                  // Recent / Nearby Alerts Feed Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Seismic Alerts',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          // Navigate to History Tab
                          context.go('/home?tab=2');
                        },
                        child: const Text(
                          'View All',
                          style: TextStyle(color: AppTheme.primaryColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Alerts list
                  if (eqState.isLoading)
                    const Center(
                      child: CircularProgressIndicator(color: AppTheme.primaryColor),
                    )
                  else if (eqState.earthquakes.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          'No recent earthquakes recorded.',
                          style: TextStyle(color: subTextColor),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: eqState.earthquakes.length > 5 ? 5 : eqState.earthquakes.length,
                      itemBuilder: (context, index) {
                        final eq = eqState.earthquakes[index];
                        return _buildEarthquakeTile(eq, cardColor, textColor, subTextColor);
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      // SOS Quick-action button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Go to emergency tab
          context.go('/home?tab=3');
        },
        backgroundColor: Colors.red,
        icon: const Icon(Icons.sos, color: Colors.white),
        label: const Text(
          'SOS EMERGENCY',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildHeader(AuthState authState, Color textColor, Color subTextColor) {
    final userName = authState.user?.name ?? 'Akash Pandey';
    return Row(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
          backgroundImage: const NetworkImage('https://api.dicebear.com/7.x/adventurer/png?seed=Akash'),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, $userName 👋',
              style: TextStyle(
                color: textColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Stay alert and keep safe.',
              style: TextStyle(
                color: subTextColor,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLocationCard(LocationState locState, Color cardColor, Color textColor, Color subTextColor) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.secondaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_on,
              color: AppTheme.secondaryColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR LOCATION',
                  style: TextStyle(
                    color: subTextColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  locState.cityName,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          if (locState.isLoading)
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryColor),
            )
          else
            IconButton(
              icon: Icon(Icons.my_location, color: textColor.withOpacity(0.6)),
              onPressed: () {
                ref.read(locationProvider.notifier).fetchLocation();
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(EarthquakeState eqState, Color cardColor, Color textColor, Color subTextColor) {
    final list = eqState.earthquakes;
    final alertCount = list.where((e) => e.magnitude >= 4.5).length;
    final maxMag = list.isNotEmpty
        ? list.map((e) => e.magnitude).reduce((a, b) => a > b ? a : b)
        : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFF7043),
            Color(0xFFE64A19),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE64A19).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Live Seismic Status',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    CircleAvatar(
                      radius: 4,
                      backgroundColor: Colors.greenAccent,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Live Feed',
                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryStat('Recent Quakes', '${list.length}'),
              _buildSummaryStat('High Risk (≥4.5)', '$alertCount'),
              _buildSummaryStat('Max Mag', maxMag.toStringAsFixed(1)),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),
          Text(
            maxMag >= 6.0
                ? '⚠️ Danger: High-intensity earthquake recorded recently. Keep SOS ready!'
                : '✅ Safe: No severe earthquake recorded in the last few days.',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildLatestEventGrid(
      EarthquakeFeature eq, Color cardColor, Color textColor, Color subTextColor) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 2.1,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildStatCard(Icons.circle, AppTheme.getMagnitudeColor(eq.magnitude), 'MAGNITUDE',
            eq.magnitude.toStringAsFixed(1), cardColor, textColor, subTextColor),
        _buildStatCard(Icons.explore, Colors.teal, 'EPICENTER',
            eq.place.split(' of ').last, cardColor, textColor, subTextColor),
        _buildStatCard(Icons.vertical_align_bottom, Colors.deepPurple, 'DEPTH',
            '${eq.depth.toStringAsFixed(1)} km', cardColor, textColor, subTextColor),
        _buildStatCard(Icons.access_time, Colors.blue, 'TIME',
            getFormatedDateTime(eq.timeMs, 'hh:mm a'), cardColor, textColor, subTextColor),
      ],
    );
  }

  Widget _buildStatCard(IconData icon, Color iconColor, String label, String value,
      Color cardColor, Color textColor, Color subTextColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: subTextColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarthquakeTile(
      EarthquakeFeature eq, Color cardColor, Color textColor, Color subTextColor) {
    final magColor = AppTheme.getMagnitudeColor(eq.magnitude);
    return Card(
      color: cardColor,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          ref.read(earthquakeProvider.notifier).selectEarthquake(eq);
          context.push('/details');
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Magnitude Badge
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: magColor.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: magColor, width: 1.5),
                ),
                child: Center(
                  child: Text(
                    eq.magnitude.toStringAsFixed(1),
                    style: TextStyle(
                      color: magColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Location Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eq.place,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      getFormatedDateTime(eq.timeMs, 'dd MMM yyyy, hh:mm a'),
                      style: TextStyle(
                        color: subTextColor,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Arrow Icon
              Icon(
                Icons.arrow_forward_ios,
                color: textColor.withOpacity(0.3),
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton(Color cardColor) {
    return Container(
      width: double.infinity,
      height: 150,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      ),
    );
  }

  Widget _buildErrorCard(String error, Color cardColor, Color textColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.redAccent.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 36),
          const SizedBox(height: 10),
          Text(
            error,
            style: TextStyle(color: textColor, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              ref.read(earthquakeProvider.notifier).fetchEarthquakes();
            },
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}
