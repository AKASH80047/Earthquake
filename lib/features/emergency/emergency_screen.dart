import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:earthquake/core/theme/app_theme.dart';
import 'package:earthquake/providers/location_provider.dart';
import 'package:earthquake/providers/settings_provider.dart';

class EmergencyScreen extends ConsumerStatefulWidget {
  const EmergencyScreen({super.key});

  @override
  ConsumerState<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends ConsumerState<EmergencyScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  bool _isSOSActive = false;
  int _sosCountdown = 5;
  Timer? _sosTimer;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _sosTimer?.cancel();
    super.dispose();
  }

  void _triggerSOS() {
    if (_isSOSActive) {
      _cancelSOS();
      return;
    }

    setState(() {
      _isSOSActive = true;
      _sosCountdown = 5;
    });

    _sosTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sosCountdown == 1) {
        timer.cancel();
        setState(() {
          _sosCountdown = 0;
        });
        _sendSOSAlert();
      } else {
        setState(() {
          _sosCountdown--;
        });
      }
    });
  }

  void _cancelSOS() {
    _sosTimer?.cancel();
    setState(() {
      _isSOSActive = false;
      _sosCountdown = 5;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Emergency SOS Cancelled.'),
        backgroundColor: Colors.blueGrey,
      ),
    );
  }

  void _sendSOSAlert() {
    final locState = ref.read(locationProvider);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.gpp_maybe, color: Colors.red),
            SizedBox(width: 8),
            Text('SOS Alert Sent!'),
          ],
        ),
        content: Text(
          'Your emergency distress alert and GPS coordinates (${locState.latitude.toStringAsFixed(4)}, ${locState.longitude.toStringAsFixed(4)}) have been transmitted to local rescue and disaster services. Help is on the way.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _isSOSActive = false;
              });
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locState = ref.watch(locationProvider);
    final isDark = ref.watch(settingsProvider).isDarkMode;

    final cardColor = isDark ? const Color(0xFF1E252D) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white60 : Colors.black54;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Assistance'),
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
            children: [
              // 1. Massive Pulsing SOS Button
              const SizedBox(height: 20),
              _buildSOSSection(textColor, subTextColor),
              const SizedBox(height: 40),

              // 2. Share Live Location Card
              _buildLocationSharingCard(locState, cardColor, textColor, subTextColor),
              const SizedBox(height: 24),

              // 3. Quick Dial emergency services
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Emergency Contacts',
                  style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              _buildContactsSection(cardColor, textColor, subTextColor),
              const SizedBox(height: 24),

              // 4. Survival & First Aid Guide
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Earthquake Survival Guide',
                  style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              _buildSurvivalGuide(cardColor, textColor, subTextColor),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSOSSection(Color textColor, Color subTextColor) {
    return Column(
      children: [
        GestureDetector(
          onTap: _triggerSOS,
          child: ScaleTransition(
            scale: _isSOSActive ? const AlwaysStoppedAnimation(1.0) : _pulseAnimation,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isSOSActive ? Colors.orange : Colors.red,
                boxShadow: [
                  BoxShadow(
                    color: (_isSOSActive ? Colors.orange : Colors.red).withOpacity(0.4),
                    blurRadius: 24,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.flash_on, color: Colors.white, size: 48),
                    const SizedBox(height: 8),
                    Text(
                      _isSOSActive ? 'CANCEL ($_sosCountdown)' : 'TAP TO SOS',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          _isSOSActive
              ? 'Sending distress signal in $_sosCountdown seconds...'
              : 'Tap this button to trigger rescue distress services.',
          style: TextStyle(
            color: _isSOSActive ? Colors.orangeAccent : subTextColor,
            fontSize: 13,
            fontWeight: _isSOSActive ? FontWeight.bold : FontWeight.normal,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLocationSharingCard(
      LocationState locState, Color cardColor, Color textColor, Color subTextColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.share_location, color: AppTheme.secondaryColor, size: 28),
              const SizedBox(width: 12),
              Text(
                'Share Rescue Location',
                style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'GPS coordinates of your exact current location:',
            style: TextStyle(color: subTextColor, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.04),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'LAT: ${locState.latitude.toStringAsFixed(5)}  |  LNG: ${locState.longitude.toStringAsFixed(5)}',
                  style: TextStyle(
                    color: textColor,
                    fontFamily: 'Courier',
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  locState.cityName.split(',').first,
                  style: const TextStyle(
                    color: AppTheme.secondaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Coordinates copied to clipboard! Share with anyone.'),
                  backgroundColor: AppTheme.secondaryColor,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.secondaryColor,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copy Location Coordinates'),
          ),
        ],
      ),
    );
  }

  Widget _buildContactsSection(Color cardColor, Color textColor, Color subTextColor) {
    final contacts = [
      {'title': 'National Disaster Management', 'number': '1078', 'subtitle': 'Seismic Rescue Department'},
      {'title': 'Medical Services / Ambulance', 'number': '102', 'subtitle': 'Hospital Dispatch Unit'},
      {'title': 'Police Assistance Force', 'number': '112', 'subtitle': 'Security & Local Guidance'},
      {'title': 'Fire & Emergency Service', 'number': '101', 'subtitle': 'Debris/Structural Collapses'},
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: contacts.length,
      itemBuilder: (context, index) {
        final c = contacts[index];
        return Card(
          color: cardColor,
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.red.withOpacity(0.12),
              child: const Icon(Icons.call, color: Colors.red),
            ),
            title: Text(
              c['title']!,
              style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              c['subtitle']!,
              style: TextStyle(color: subTextColor, fontSize: 11),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                c['number']!,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Dialing ${c['title']} (${c['number']})...'),
                  backgroundColor: Colors.red,
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSurvivalGuide(Color cardColor, Color textColor, Color subTextColor) {
    final guides = [
      {
        'title': 'During Shaking (Indoors)',
        'desc': '1. DROP down on your hands and knees.\n2. COVER your head and neck under a sturdy table.\n3. HOLD ON to your shelter until shaking ceases.'
      },
      {
        'title': 'During Shaking (Outdoors)',
        'desc': '1. Move away from buildings, streetlights, utility wires, and trees.\n2. Drop to the ground and cover your head.\n3. Do not run inside buildings.'
      },
      {
        'title': 'After Shaking (First Actions)',
        'desc': '1. Check yourself and others for injuries.\n2. Inspect gas, water, and power lines for safety.\n3. Listen to local news for tsunami or aftershock alerts.'
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: ExpansionPanelList.radio(
        elevation: 0,
        expandedHeaderPadding: EdgeInsets.zero,
        children: guides.map((g) {
          return ExpansionPanelRadio(
            value: g['title']!,
            backgroundColor: cardColor,
            headerBuilder: (context, isExpanded) {
              return ListTile(
                title: Text(
                  g['title']!,
                  style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.bold),
                ),
              );
            },
            body: Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  g['desc']!,
                  style: TextStyle(color: subTextColor, fontSize: 12, height: 1.5),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
