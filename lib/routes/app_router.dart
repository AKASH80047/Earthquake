import 'package:go_router/go_router.dart';

// Screens
import 'package:earthquake/features/splash/splash_screen.dart';
import 'package:earthquake/features/auth/auth_screen.dart';
import 'package:earthquake/features/main_navigation_wrapper.dart';
import 'package:earthquake/features/details/details_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // Splash Route
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    
    // Auth Route
    GoRoute(
      path: '/auth',
      builder: (context, state) => const AuthScreen(),
    ),
    
    // Main navigation wrapper enclosing tabs: Dashboard (index 0), Map (index 1), History (index 2), SOS (index 3), Profile (index 4)
    GoRoute(
      path: '/home',
      builder: (context, state) {
        final tabStr = state.uri.queryParameters['tab'];
        final initialTab = tabStr != null ? int.tryParse(tabStr) ?? 0 : 0;
        return MainNavigationWrapper(initialTab: initialTab);
      },
    ),

    // Earthquake Details Route
    GoRoute(
      path: '/details',
      builder: (context, state) => const DetailsScreen(),
    ),
  ],
);
