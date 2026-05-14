import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../design_system/components/buttons/pz_primary_button.dart';
import '../../../../design_system/components/buttons/pz_text_button.dart';
import '../../../../design_system/components/inputs/pz_password_input.dart';
import '../../../../design_system/components/inputs/pz_text_input.dart';
import '../../../../design_system/tokens/pz_spacing.dart';
import '../../../../design_system/tokens/pz_typography.dart';
import '../controllers/auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.status == AuthStatus.loading;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(PzSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const Text('Bem-vindo ao PZ Taxi', style: PzTypography.titleLarge),
              const SizedBox(height: PzSpacing.xs),
              const Text('Entra para continuar.', style: PzTypography.bodySmall),
              const SizedBox(height: PzSpacing.md),
              PzTextInput(
                controller: _identifierController,
                label: 'Telefone ou email',
                hint: '+244923000001',
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: PzSpacing.sm),
              PzPasswordInput(
                controller: _passwordController,
                label: 'Password',
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: PzSpacing.xs),
              if (authState.errorMessage != null)
                Text(authState.errorMessage!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: PzSpacing.md),
              PzPrimaryButton(
                label: 'Entrar',
                isLoading: isLoading,
                onPressed: isLoading
                    ? null
                    : () async {
                        final router = GoRouter.of(context);
                        await ref.read(authControllerProvider.notifier).login(
                              _identifierController.text.trim(),
                              _passwordController.text.trim(),
                            );
                        final next = ref.read(authControllerProvider);
                        if (next.status == AuthStatus.authenticated && mounted) {
                          if (next.user?.role == 'PASSENGER') {
                            router.go(RouteNames.passengerHome);
                          } else if (next.user?.role == 'DRIVER') {
                            router.go(RouteNames.driverHome);
                          } else {
                            router.go(RouteNames.profile);
                          }
                        }
                      },
              ),
              const SizedBox(height: PzSpacing.sm),
              PzTextButton(label: 'Criar conta', onPressed: () => context.go(RouteNames.chooseRole)),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
