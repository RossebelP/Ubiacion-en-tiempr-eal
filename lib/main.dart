import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/route_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/tracking_provider.dart';
import 'repositories/route_repository.dart';
import 'repositories/user_repository.dart';
import 'screens/graph_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/realtime_map_screen.dart';
import 'screens/route_detail_screen.dart';
import 'screens/routes_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/stop_search_screen.dart';
import 'services/auth_service.dart';
import 'services/firebase_bootstrap.dart';
import 'services/location_service.dart';
import 'services/realtime_location_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebase = await FirebaseBootstrap.initialize();
  runApp(BusTrackerApp(firebase: firebase));
}

class BusTrackerApp extends StatelessWidget {
  const BusTrackerApp({super.key, required this.firebase});

  final FirebaseBootstrapResult firebase;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: firebase),
        Provider(create: (_) => AuthService(firebaseReady: firebase.initialized)),
        Provider(create: (_) => UserRepository(firebaseReady: firebase.initialized)),
        Provider(create: (_) => RouteRepository(firebaseReady: firebase.initialized)),
        Provider(create: (_) => LocationService()),
        Provider(
          create: (_) => RealtimeLocationService(firebaseReady: firebase.initialized),
        ),
        ChangeNotifierProvider(
          create: (context) => AuthProvider(
            authService: context.read<AuthService>(),
            userRepository: context.read<UserRepository>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => RouteProvider(context.read<RouteRepository>())..loadRoutes(),
        ),
        ChangeNotifierProvider(
          create: (context) => TrackingProvider(
            locationService: context.read<LocationService>(),
            realtimeService: context.read<RealtimeLocationService>(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: MaterialApp(
        title: 'BusTracker Comunitario',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0F766E),
            primary: const Color(0xFF0F766E),
            secondary: const Color(0xFF2563EB),
            tertiary: const Color(0xFFEAB308),
            surface: const Color(0xFFF7FAF8),
          ),
          scaffoldBackgroundColor: const Color(0xFFF7FAF8),
          cardTheme: const CardThemeData(
            elevation: 0,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
              side: BorderSide(color: Color(0xFFE2E8F0)),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
        initialRoute: SplashScreen.routeName,
        onGenerateRoute: (settings) {
          final route = switch (settings.name) {
            SplashScreen.routeName => const SplashScreen(),
            LoginScreen.routeName => const LoginScreen(),
            RegisterScreen.routeName => const RegisterScreen(),
            HomeScreen.routeName => const HomeScreen(),
            RoutesScreen.routeName => const RoutesScreen(),
            RouteDetailScreen.routeName => RouteDetailScreen.fromSettings(settings),
            RealtimeMapScreen.routeName => RealtimeMapScreen.fromSettings(settings),
            HistoryScreen.routeName => const HistoryScreen(),
            StopSearchScreen.routeName => const StopSearchScreen(),
            GraphScreen.routeName => const GraphScreen(),
            ProfileScreen.routeName => const ProfileScreen(),
            SettingsScreen.routeName => const SettingsScreen(),
            _ => const SplashScreen(),
          };

          return MaterialPageRoute(builder: (_) => route, settings: settings);
        },
      ),
    );
  }
}

class MyApp extends BusTrackerApp {
  MyApp({super.key})
      : super(
          firebase: FirebaseBootstrapResult(
            initialized: false,
            message: 'Modo de prueba para tests de widgets.',
          ),
        );
}
