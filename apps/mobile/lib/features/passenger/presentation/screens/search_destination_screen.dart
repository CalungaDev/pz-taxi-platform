import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../design_system/tokens/pz_spacing.dart';
import '../../../../design_system/tokens/pz_typography.dart';

class SearchDestinationScreen extends StatelessWidget {
  const SearchDestinationScreen({super.key});

  static const places = ['Kikuxi', 'Camama', 'Kilamba', 'Viana', 'Aeroporto', 'Mutamba', 'Talatona', 'Benfica', 'Cidade da China'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Destino')),
      body: Padding(
        padding: const EdgeInsets.all(PzSpacing.md),
        child: Column(children: [
          const TextField(autofocus: true, decoration: InputDecoration(hintText: 'Para onde vais?')),
          const SizedBox(height: PzSpacing.md),
          Expanded(
            child: ListView.separated(
              itemCount: places.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (_, index) => ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: Text(places[index], style: PzTypography.bodyBold),
                subtitle: const Text('Luanda, Angola'),
                onTap: () => context.go('/ride/confirm'),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
