import 'package:dio/dio.dart';
import 'package:earthquake/models/earthquake_model.dart';
import 'package:earthquake/services/hive_service.dart';
import 'package:intl/intl.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://earthquake.usgs.gov/fdsnws/event/1',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  // Fetch recent earthquakes
  Future<EarthquakeModel> getRecentEarthquakes({
    double minMagnitude = 2.0,
    String orderBy = 'time',
    int limit = 100,
    int daysAgo = 7,
  }) async {
    final now = DateTime.now();
    final startTime = now.subtract(Duration(days: daysAgo));
    
    final DateFormat formatter = DateFormat('yyyy-MM-dd');
    final startStr = formatter.format(startTime);
    final endStr = formatter.format(now);

    try {
      final response = await _dio.get(
        '/query',
        queryParameters: {
          'format': 'geojson',
          'starttime': startStr,
          'endtime': endStr,
          'minmagnitude': minMagnitude.toString(),
          'orderby': orderBy,
          'limit': limit.toString(),
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = EarthquakeModel.fromJson(response.data as Map<String, dynamic>);
        // Cache the response locally
        await HiveService.cacheEarthquakes(data);
        return data;
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Failed to load earthquakes from server',
        );
      }
    } catch (e) {
      // Fallback to cache on error (e.g. offline)
      final cached = HiveService.getCachedEarthquakes();
      if (cached != null) {
        return cached;
      }
      rethrow;
    }
  }
}
