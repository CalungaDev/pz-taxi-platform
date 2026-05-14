import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router/app_router.dart';
import '../design_system/theme/pz_theme.dart';

class PzTaxiApp extends ConsumerWidget {
  const PzTaxiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'PZ Taxi',
      debugShowCheckedModeBanner: false,
      theme: buildPzTheme(),
      routerConfig: router,
    );
  }
}
