import 'package:flutter/material.dart';
import 'router.dart';
import '../design_system/theme/pz_theme.dart';

class PzApp extends StatelessWidget {
  const PzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PZ Táxi',
      debugShowCheckedModeBanner: false,
      theme: buildPzTheme(),
      routerConfig: pzRouter,
    );
  }
}
