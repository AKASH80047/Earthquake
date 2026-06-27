import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:earthquake/core/theme/app_theme.dart';
import 'package:earthquake/providers/earthquake_provider.dart';
import 'package:earthquake/providers/settings_provider.dart';
import 'package:earthquake/utils/helper_function.dart';
import 'package:earthquake/models/earthquake_model.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eqState = ref.watch(earthquakeProvider);
    final eqNotifier = ref.read(earthquakeProvider.notifier);
    final isDark = ref.watch(settingsProvider).isDarkMode;

    final cardColor = isDark ? const Color(0xFF1E252D) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white60 : Colors.black54;

    final filteredList = eqState.filteredEarthquakes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seismic Timeline'),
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              // 1. Search Box
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: 'Search regions or cities...',
                  hintStyle: TextStyle(color: subTextColor.withOpacity(0.5)),
                  prefixIcon: Icon(Icons.search, color: subTextColor),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: subTextColor),
                          onPressed: () {
                            _searchController.clear();
                            eqNotifier.updateSearchQuery('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (val) {
                  eqNotifier.updateSearchQuery(val);
                  setState(() {}); // Repaint suffix clear button
                },
              ),
              const SizedBox(height: 16),

              // 2. Magnitude & Sort Filter Row
              Row(
                children: [
                  // Min Magnitude dropdown
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<double>(
                          value: eqState.minMagnitude,
                          dropdownColor: cardColor,
                          style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13),
                          items: [2.0, 3.0, 4.0, 5.0, 6.0].map((val) {
                            return DropdownMenuItem<double>(
                              value: val,
                              child: Text('Mag: ≥${val.toStringAsFixed(1)}'),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              eqNotifier.updateMinMagnitude(val);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Sort dropdown
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: eqState.orderBy,
                          dropdownColor: cardColor,
                          style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13),
                          items: const [
                            DropdownMenuItem(value: 'time', child: Text('Sort: Recent')),
                            DropdownMenuItem(value: 'time-asc', child: Text('Sort: Oldest')),
                            DropdownMenuItem(value: 'magnitude', child: Text('Sort: Highest')),
                            DropdownMenuItem(value: 'magnitude-asc', child: Text('Sort: Lowest')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              eqNotifier.updateOrderBy(val);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 3. Timeline feed list
              Expanded(
                child: eqState.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: AppTheme.primaryColor),
                      )
                    : filteredList.isEmpty
                        ? Center(
                            child: Text(
                              'No earthquakes match your filter criteria.',
                              style: TextStyle(color: subTextColor),
                            ),
                          )
                        : RefreshIndicator(
                            color: AppTheme.primaryColor,
                            onRefresh: () async {
                              await eqNotifier.fetchEarthquakes();
                            },
                            child: ListView.builder(
                              itemCount: filteredList.length,
                              itemBuilder: (context, index) {
                                final eq = filteredList[index];
                                return _buildTimelineItem(eq, cardColor, textColor, subTextColor, index == filteredList.length - 1);
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineItem(
      EarthquakeFeature eq, Color cardColor, Color textColor, Color subTextColor, bool isLast) {
    final magColor = AppTheme.getMagnitudeColor(eq.magnitude);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline indicator column
          Column(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: magColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: magColor.withOpacity(0.4),
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: Colors.grey.withOpacity(0.2),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          // Content Card
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    ref.read(earthquakeProvider.notifier).selectEarthquake(eq);
                    context.push('/details');
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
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
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(Icons.access_time, color: subTextColor, size: 12),
                                  const SizedBox(width: 4),
                                  Text(
                                    getFormatedDateTime(eq.timeMs, 'dd MMM yyyy - hh:mm a'),
                                    style: TextStyle(
                                      color: subTextColor,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.vertical_align_bottom, color: subTextColor, size: 12),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Depth: ${eq.depth.toStringAsFixed(1)} km',
                                    style: TextStyle(
                                      color: subTextColor,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Magnitude Indicator
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: magColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: magColor, width: 1),
                          ),
                          child: Text(
                            eq.magnitude.toStringAsFixed(1),
                            style: TextStyle(
                              color: magColor,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
