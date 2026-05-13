import 'package:flutter/material.dart';
import '../../tokens/pz_colors.dart';
import '../../tokens/pz_radius.dart';
import '../../tokens/pz_spacing.dart';
import '../../tokens/pz_typography.dart';

class PzAddressInput extends StatelessWidget {
  final String origin;
  final String destination;
  final VoidCallback? onTapDestination;

  const PzAddressInput({super.key, required this.origin, required this.destination, this.onTapDestination});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PzSpacing.sm),
      decoration: BoxDecoration(
        color: PzColors.bgMain,
        borderRadius: BorderRadius.circular(PzRadius.card),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.10), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          _AddressLine(marker: const _CircleMarker(color: PzColors.statusRoute), label: 'Origem', value: origin),
          const Divider(height: 24),
          GestureDetector(
            onTap: onTapDestination,
            child: _AddressLine(marker: const _SquareMarker(color: PzColors.brandContrast), label: 'Destino', value: destination),
          ),
        ],
      ),
    );
  }
}

class _AddressLine extends StatelessWidget {
  final Widget marker;
  final String label;
  final String value;

  const _AddressLine({required this.marker, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        marker,
        const SizedBox(width: PzSpacing.sm),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: PzTypography.caption),
            const SizedBox(height: 2),
            Text(value, style: PzTypography.bodyBold, maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
      ],
    );
  }
}

class _CircleMarker extends StatelessWidget {
  final Color color;
  const _CircleMarker({required this.color});
  @override
  Widget build(BuildContext context) => Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

class _SquareMarker extends StatelessWidget {
  final Color color;
  const _SquareMarker({required this.color});
  @override
  Widget build(BuildContext context) => Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)));
}
