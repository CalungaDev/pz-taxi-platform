import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../design_system/components/buttons/pz_primary_button.dart';
import '../../../../design_system/tokens/pz_spacing.dart';
import '../../../../design_system/tokens/pz_typography.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(PzSpacing.md),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Spacer(),
            const Text('Bem-vindo ao PZ Táxi', style: PzTypography.titleLarge),
            const SizedBox(height: PzSpacing.xs),
            const Text('Entra para pedir corrida ou conduzir.', style: PzTypography.bodySmall),
            const SizedBox(height: PzSpacing.md),
            const TextField(decoration: InputDecoration(labelText: 'Telefone')),
            const SizedBox(height: PzSpacing.sm),
            const TextField(decoration: InputDecoration(labelText: 'Palavra-passe'), obscureText: true),
            const SizedBox(height: PzSpacing.md),
            PzPrimaryButton(label: 'Entrar como passageiro', onPressed: () => context.go('/passenger')),
            const SizedBox(height: PzSpacing.sm),
            PzPrimaryButton(label: 'Entrar como motorista', onPressed: () => context.go('/driver')),
            TextButton(onPressed: () => context.go('/register'), child: const Text('Criar conta')),
            const Spacer(),
          ]),
        ),
      ),
    );
  }
}
