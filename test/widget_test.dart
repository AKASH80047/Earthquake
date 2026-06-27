import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:earthquake/main.dart';
import 'package:earthquake/services/hive_service.dart';
import 'package:earthquake/providers/location_provider.dart';
import 'package:earthquake/providers/earthquake_provider.dart';

// Mock location notifier to avoid calling native Geolocator APIs in tests
class MockLocationNotifier extends LocationNotifier {
  MockLocationNotifier() : super();

  @override
  Future<void> fetchLocation() async {
    // Immediate completion with stubbed location to prevent timers
    state = LocationState(
      latitude: 37.7749,
      longitude: -122.4194,
      cityName: 'San Francisco, USA (Mock)',
      isLoading: false,
    );
  }
}

// Mock earthquake notifier to prevent HTTP network requests in tests
class MockEarthquakeNotifier extends EarthquakeNotifier {
  MockEarthquakeNotifier(super.ref);

  @override
  Future<void> fetchEarthquakes() async {
    // Immediate completion with empty list to prevent Dio timers
    state = EarthquakeState(
      earthquakes: const [],
      isLoading: false,
    );
  }
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('quake_tests_');
    Hive.init(tempDir.path);
    await Hive.openBox(HiveService.earthquakeBoxName);
    await Hive.openBox(HiveService.settingsBoxName);
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('App initialization smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          locationProvider.overrideWith((ref) => MockLocationNotifier()),
          earthquakeProvider.overrideWith((ref) => MockEarthquakeNotifier(ref)),
        ],
        child: const MyApp(),
      ),
    );

    // Verify that the widget tree builds successfully.
    expect(find.byType(MyApp), findsOneWidget);

    // Fast-forward past the 2.5s splash navigation timer
    await tester.pump(const Duration(milliseconds: 2600));

    // Unmount the app to dispose all widgets
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
