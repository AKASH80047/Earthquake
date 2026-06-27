import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:earthquake/core/theme/app_theme.dart';
import 'package:earthquake/providers/earthquake_provider.dart';
import 'package:earthquake/providers/settings_provider.dart';
import 'package:earthquake/utils/helper_function.dart';
import 'package:earthquake/models/earthquake_model.dart';

class DetailsScreen extends ConsumerStatefulWidget {
  const DetailsScreen({super.key});

  @override
  ConsumerState<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends ConsumerState<DetailsScreen> {
  // Checklists states
  final List<Map<String, dynamic>> _safetyChecklist = [
    {'text': 'Drop, Cover, and Hold On immediately.', 'checked': false},
    {'text': 'Stay away from windows and heavy furniture.', 'checked': false},
    {'text': 'If indoors, do not run outside until shaking stops.', 'checked': false},
    {'text': 'If outdoors, find a clear spot away from buildings/wires.', 'checked': false},
    {'text': 'Prepare first aid kit and emergency contacts list.', 'checked': false},
    {'text': 'Check gas, water, and electricity lines for leaks/damage.', 'checked': false},
  ];

  void _shareDetails(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Alert details copied to clipboard!'),
        backgroundColor: AppTheme.secondaryColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eqState = ref.watch(earthquakeProvider);
    final eq = eqState.selectedEarthquake;
    final isDark = ref.watch(settingsProvider).isDarkMode;

    if (eq == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Report')),
        body: const Center(
          child: Text('No earthquake selected.'),
        ),
      );
    }

    final magColor = AppTheme.getMagnitudeColor(eq.magnitude);
    final cardColor = isDark ? const Color(0xFF1E252D) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white60 : Colors.black54;

    final shareText = '⚠️ EARTHQUAKE ALERT:\nMagnitude: ${eq.magnitude}\nLocation: ${eq.place}\nDepth: ${eq.depth} km\nTime: ${eq.time}\nStay safe!';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytical Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareDetails(shareText),
          ),
        ],
      ),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Magnitude Header Card
              _buildMagnitudeHeaderCard(eq, magColor, cardColor, textColor, subTextColor),
              const SizedBox(height: 20),

              // 2. Tsunami Alert Warning Card
              _buildTsunamiCard(eq.hasTsunami, cardColor, textColor),
              const SizedBox(height: 20),

              // 3. Technical Parameters (Depth vertical gauge, Epicenter, Coordinates)
              Text(
                'Technical Details',
                style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildTechnicalSection(eq, cardColor, textColor, subTextColor),
              const SizedBox(height: 24),

              // 4. Interactive Safety Checklist
              Text(
                'Seismic Safety Checklist',
                style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Complete these precautions to minimize risks:',
                style: TextStyle(color: subTextColor, fontSize: 12),
              ),
              const SizedBox(height: 12),
              _buildSafetyChecklistCard(cardColor, textColor, subTextColor),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMagnitudeHeaderCard(
      EarthquakeFeature eq, Color magColor, Color cardColor, Color textColor, Color subTextColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Circular Badge
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: magColor.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(color: magColor, width: 3),
            ),
            child: Center(
              child: Text(
                eq.magnitude.toStringAsFixed(1),
                style: TextStyle(
                  color: magColor,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            eq.place,
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            getFormatedDateTime(eq.timeMs, 'EEEE, dd MMMM yyyy - hh:mm a'),
            style: TextStyle(
              color: subTextColor,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: magColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${eq.riskLevel} Level Risk',
              style: TextStyle(
                color: magColor,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTsunamiCard(bool hasTsunami, Color cardColor, Color textColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: hasTsunami ? const Color(0xFFD32F2F) : Colors.green[700],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(
            hasTsunami ? Icons.warning_amber_rounded : Icons.check_circle_outline,
            color: Colors.white,
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasTsunami ? 'TSUNAMI WARNING ACTIVE' : 'NO TSUNAMI WARNING',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hasTsunami
                      ? 'Coastal areas should evacuate to higher ground immediately.'
                      : 'No sea wave notifications are associated with this event.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTechnicalSection(
      EarthquakeFeature eq, Color cardColor, Color textColor, Color subTextColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: Vertical Depth Gauge
          Column(
            children: [
              Text(
                'DEPTH',
                style: TextStyle(color: subTextColor, fontSize: 10, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              // Gauge rail
              Container(
                width: 12,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Stack(
                  children: [
                    // Fill based on depth proportion
                    // Max standard earthquake depth is ~700km
                    Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        width: 12,
                        height: (eq.depth / 700.0 * 120.0).clamp(10.0, 120.0),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${eq.depth.toStringAsFixed(1)} km',
                style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(width: 32),
          // Right: Details labels
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTechLabel('Latitude', '${eq.latitude.toStringAsFixed(4)}° N', textColor, subTextColor),
                const SizedBox(height: 16),
                _buildTechLabel('Longitude', '${eq.longitude.toStringAsFixed(4)}° E', textColor, subTextColor),
                const SizedBox(height: 16),
                _buildTechLabel('Event ID', eq.id ?? 'N/A', textColor, subTextColor),
                const SizedBox(height: 16),
                _buildTechLabel('Data Source', propertiesTitle(eq.properties), textColor, subTextColor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String propertiesTitle(EarthquakeProperties? prop) {
    if (prop == null) return 'USGS';
    return prop.magType != null ? 'USGS (Type: ${prop.magType!.toUpperCase()})' : 'USGS (Seismograph)';
  }

  Widget _buildTechLabel(String label, String value, Color textColor, Color subTextColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: subTextColor, fontSize: 11, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildSafetyChecklistCard(Color cardColor, Color textColor, Color subTextColor) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _safetyChecklist.length,
        itemBuilder: (context, index) {
          final item = _safetyChecklist[index];
          return CheckboxListTile(
            value: item['checked'] as bool,
            title: Text(
              item['text'] as String,
              style: TextStyle(
                color: textColor,
                fontSize: 13,
                decoration: (item['checked'] as bool) ? TextDecoration.lineThrough : null,
              ),
            ),
            activeColor: AppTheme.primaryColor,
            checkColor: Colors.white,
            onChanged: (val) {
              setState(() {
                _safetyChecklist[index]['checked'] = val;
              });
            },
            controlAffinity: ListTileControlAffinity.leading,
          );
        },
      ),
    );
  }
}
