import 'package:go_router/go_router.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/passenger/presentation/screens/passenger_home_screen.dart';
import '../features/passenger/presentation/screens/search_destination_screen.dart';
import '../features/rides/presentation/screens/confirm_ride_screen.dart';
import '../features/rides/presentation/screens/searching_driver_screen.dart';
import '../features/driver/presentation/screens/driver_home_screen.dart';

final pzRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(
      path: '/register',
      builder: (_, state) {
        final role = state.extra as String? ?? 'PASSENGER';
        return RegisterScreen(role: role);
      },
    ),
    GoRoute(path: '/passenger', builder: (_, __) => const PassengerHomeScreen()),
    GoRoute(path: '/passenger/search', builder: (_, __) => const SearchDestinationScreen()),
    GoRoute(path: '/ride/confirm', builder: (_, __) => const ConfirmRideScreen()),
    GoRoute(path: '/ride/searching', builder: (_, __) => const SearchingDriverScreen()),
    GoRoute(path: '/driver', builder: (_, __) => const DriverHomeScreen()),
  ],
);
