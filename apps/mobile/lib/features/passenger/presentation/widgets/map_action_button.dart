import 'package:flutter/material.dart';
import '../../../../design_system/components/map/pz_map_action_button.dart';

class MapActionButton extends StatelessWidget {
  const MapActionButton({
    super.key,
    required this.icon,
    this.onPressed,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return PzMapActionButton(icon: icon, onPressed: onPressed);
  }
}
