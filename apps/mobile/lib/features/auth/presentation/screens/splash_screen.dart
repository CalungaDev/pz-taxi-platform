import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../design_system/tokens/pz_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) context.go('/login');
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: PzColors.brandContrast,
      body: Center(child: Text('PZ Táxi', style: TextStyle(color: PzColors.brandPrimary, fontSize: 42, fontWeight: FontWeight.w900))),
    );
  }
}
