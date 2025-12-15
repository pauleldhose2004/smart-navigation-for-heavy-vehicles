import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'constants.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/route_planning_screen.dart';
import 'screens/trip_history_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/fleet_dashboard_screen.dart'; // Import FleetDashboardScreen
import 'screens/search_screen.dart'; // Import SearchScreen
import 'screens/place_view_screen.dart'; // Import PlaceViewScreen
import 'services/route_service.dart';
import 'services/hazard_service.dart';
import 'services/profile_service.dart';
import 'services/fleet_service.dart'; // Import FleetService

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RouteService()),
        ChangeNotifierProvider(create: (_) => HazardService()),
        ChangeNotifierProvider(create: (_) => ProfileService()),
        ChangeNotifierProvider(create: (_) => FleetService()), // Register FleetService
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/route_planning': (context) => const RoutePlanningScreen(),
          '/trip_history': (context) => const TripHistoryScreen(),
          '/settings': (context) => const SettingsScreen(),
          '/fleet_dashboard': (context) => const FleetDashboardScreen(),
          '/search': (context) => const SearchScreen(),
          '/place_view': (context) => const PlaceViewScreen(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
