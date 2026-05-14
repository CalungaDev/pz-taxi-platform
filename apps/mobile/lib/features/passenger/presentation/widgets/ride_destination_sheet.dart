import 'package:flutter/material.dart';
import '../../../../design_system/components/cards/pz_card.dart';
import '../../../../design_system/tokens/pz_spacing.dart';
import '../../../../design_system/tokens/pz_typography.dart';
import '../../data/models/popular_place_model.dart';

class RideDestinationSheet extends StatelessWidget {
  const RideDestinationSheet({
    super.key,
    required this.places,
    required this.onSelectPlace,
  });

  final List<PopularPlaceModel> places;
  final ValueChanged<PopularPlaceModel> onSelectPlace;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.72;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(PzSpacing.sm, PzSpacing.sm, PzSpacing.sm, PzSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Para onde vais?', style: PzTypography.title),
              const SizedBox(height: PzSpacing.xs),
              const Text('Origem: localizacao actual', style: PzTypography.bodySmall),
              const SizedBox(height: PzSpacing.sm),
              Expanded(
                child: ListView.builder(
                  itemCount: places.length,
                  itemBuilder: (_, index) {
                    final place = places[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: PzSpacing.xs),
                      child: GestureDetector(
                        onTap: () => onSelectPlace(place),
                        child: PzCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(place.name, style: PzTypography.bodyBold),
                              const SizedBox(height: 4),
                              Text(place.area, style: PzTypography.bodySmall),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
