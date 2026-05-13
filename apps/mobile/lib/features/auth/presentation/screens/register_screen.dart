import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../design_system/components/buttons/pz_primary_button.dart';
import '../../../../design_system/tokens/pz_spacing.dart';
import '../../../../design_system/tokens/pz_typography.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Criar conta')),
      body: Padding(
        padding: const EdgeInsets.all(PzSpacing.md),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Dados principais', style: PzTypography.title),
          const SizedBox(height: PzSpacing.md),
          const TextField(decoration: InputDecoration(labelText: 'Nome')),
          const TextField(decoration: InputDecoration(labelText: 'Telefone')),
          const TextField(decoration: InputDecoration(labelText: 'Palavra-passe'), obscureText: true),
          const Spacer(),
          PzPrimaryButton(label: 'Criar conta', onPressed: () => context.go('/passenger')),
        ]),
      ),
    );
  }
}
