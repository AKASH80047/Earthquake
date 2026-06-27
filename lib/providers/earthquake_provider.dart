import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:earthquake/models/earthquake_model.dart';
import 'package:earthquake/providers/api_provider.dart';

class EarthquakeState {
  final EarthquakeModel? model;
  final List<EarthquakeFeature> earthquakes;
  final bool isLoading;
  final String? errorMessage;
  
  // Filter settings
  final double minMagnitude;
  final String orderBy;
  final String searchQuery;
  final int daysAgo;
  
  // Selected earthquake detail
  final EarthquakeFeature? selectedEarthquake;

  EarthquakeState({
    this.model,
    this.earthquakes = const [],
    this.isLoading = false,
    this.errorMessage,
    this.minMagnitude = 2.0,
    this.orderBy = 'time',
    this.searchQuery = '',
    this.daysAgo = 7,
    this.selectedEarthquake,
  });

  List<EarthquakeFeature> get filteredEarthquakes {
    return earthquakes.where((e) {
      // Filter by magnitude
      if (e.magnitude < minMagnitude) return false;
      // Filter by search query
      if (searchQuery.isNotEmpty &&
          !e.place.toLowerCase().contains(searchQuery.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
  }

  EarthquakeState copyWith({
    EarthquakeModel? model,
    List<EarthquakeFeature>? earthquakes,
    bool? isLoading,
    String? errorMessage,
    double? minMagnitude,
    String? orderBy,
    String? searchQuery,
    int? daysAgo,
    EarthquakeFeature? selectedEarthquake,
    bool clearSelected = false,
  }) {
    return EarthquakeState(
      model: model ?? this.model,
      earthquakes: earthquakes ?? this.earthquakes,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      minMagnitude: minMagnitude ?? this.minMagnitude,
      orderBy: orderBy ?? this.orderBy,
      searchQuery: searchQuery ?? this.searchQuery,
      daysAgo: daysAgo ?? this.daysAgo,
      selectedEarthquake: clearSelected ? null : (selectedEarthquake ?? this.selectedEarthquake),
    );
  }
}

class EarthquakeNotifier extends StateNotifier<EarthquakeState> {
  final Ref _ref;

  EarthquakeNotifier(this._ref) : super(EarthquakeState()) {
    fetchEarthquakes();
  }

  Future<void> fetchEarthquakes() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final apiService = _ref.read(apiServiceProvider);
      final data = await apiService.getRecentEarthquakes(
        minMagnitude: state.minMagnitude,
        orderBy: state.orderBy,
        daysAgo: state.daysAgo,
      );
      state = state.copyWith(
        model: data,
        earthquakes: data.features ?? [],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load earthquakes: ${e.toString()}',
      );
    }
  }

  void updateMinMagnitude(double mag) {
    state = state.copyWith(minMagnitude: mag);
    fetchEarthquakes();
  }

  void updateOrderBy(String order) {
    state = state.copyWith(orderBy: order);
    fetchEarthquakes();
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void updateDaysAgo(int days) {
    state = state.copyWith(daysAgo: days);
    fetchEarthquakes();
  }

  void selectEarthquake(EarthquakeFeature eq) {
    state = state.copyWith(selectedEarthquake: eq);
  }

  void clearSelection() {
    state = state.copyWith(clearSelected: true);
  }
}

final earthquakeProvider = StateNotifierProvider<EarthquakeNotifier, EarthquakeState>((ref) {
  return EarthquakeNotifier(ref);
});
