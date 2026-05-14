import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../design_system/components/feedback/pz_loading_view.dart';
import '../../../../design_system/tokens/pz_colors.dart';
import '../controllers/auth_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final authState = ref.read(authControllerProvider);
      if (authState.status == AuthStatus.initial) {
        ref.read(authControllerProvider.notifier).restoreSession();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: PzColors.brandContrast,
      body: Stack(
        children: [
          Center(
            child: Text(
              'PZ Taxi',
              style: TextStyle(color: PzColors.brandPrimary, fontSize: 42, fontWeight: FontWeight.w900),
            ),
          ),
          Positioned(bottom: 40, left: 0, right: 0, child: PzLoadingView(message: 'A restaurar sessao...')),
        ],
      ),
    );
  }
}
