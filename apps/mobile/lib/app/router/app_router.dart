import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/screens/choose_role_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/driver/presentation/screens/driver_home_screen.dart';
import '../../features/passenger/presentation/screens/passenger_home_screen.dart';
import '../../features/passenger/presentation/screens/ride_preview_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import 'route_names.dart';

final _routerRefreshProvider = Provider<ValueNotifier<int>>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen<AuthState>(authControllerProvider, (_, __) {
    refresh.value++;
  });
  ref.onDispose(refresh.dispose);
  return refresh;
});

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: ref.read(_routerRefreshProvider),
    routes: [
      GoRoute(path: RouteNames.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: RouteNames.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: RouteNames.chooseRole, builder: (_, __) => const ChooseRoleScreen()),
      GoRoute(
        path: RouteNames.register,
        builder: (_, state) => RegisterScreen(role: (state.extra as String?) ?? 'PASSENGER'),
      ),
      GoRoute(path: RouteNames.passengerHome, builder: (_, __) => const PassengerHomeScreen()),
      GoRoute(path: RouteNames.passengerRidePreview, builder: (_, __) => const RidePreviewScreen()),
      GoRoute(path: RouteNames.driverHome, builder: (_, __) => const DriverHomeScreen()),
      GoRoute(path: RouteNames.profile, builder: (_, __) => const ProfileScreen()),
    ],
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final location = state.uri.path;
      final authStatus = authState.status;
      final user = authState.user;

      if (authStatus == AuthStatus.initial || authStatus == AuthStatus.loading) {
        return location == RouteNames.splash ? null : RouteNames.splash;
      }

      if (authStatus == AuthStatus.unauthenticated) {
        if (location == RouteNames.login || location == RouteNames.chooseRole || location == RouteNames.register) {
          return null;
        }
        return RouteNames.login;
      }

      if (authStatus == AuthStatus.authenticated && user != null) {
        if (user.role == 'PASSENGER') {
          if (location == RouteNames.passengerHome || location == RouteNames.passengerRidePreview || location == RouteNames.profile) return null;
          return RouteNames.passengerHome;
        }
        if (user.role == 'DRIVER') {
          if (location == RouteNames.driverHome || location == RouteNames.profile) return null;
          return RouteNames.driverHome;
        }
        return RouteNames.profile;
      }

      return null;
    },
  );
});
