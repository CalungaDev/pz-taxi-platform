import 'package:flutter/material.dart';
import '../../tokens/pz_colors.dart';
import '../../tokens/pz_radius.dart';
import '../../tokens/pz_spacing.dart';

class PzCard extends StatelessWidget {
  const PzCard({super.key, required this.child, this.padding = const EdgeInsets.all(PzSpacing.sm)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: PzColors.bgMain,
        borderRadius: BorderRadius.circular(PzRadius.card),
        boxShadow: const [BoxShadow(color: Color(0x11000000), blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: child,
    );
  }
}
