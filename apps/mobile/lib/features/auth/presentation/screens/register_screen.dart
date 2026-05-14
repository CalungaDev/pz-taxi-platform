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

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key, required this.role});

  final String role;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String? _formError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _validate() {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (name.isEmpty || phone.isEmpty || password.isEmpty) {
      _formError = 'Preenche os campos obrigatorios.';
      return false;
    }
    if (password.length < 8) {
      _formError = 'A password deve ter no minimo 8 caracteres.';
      return false;
    }
    if (password != confirmPassword) {
      _formError = 'A confirmacao de password nao coincide.';
      return false;
    }
    if (email.isNotEmpty && !email.contains('@')) {
      _formError = 'Email invalido.';
      return false;
    }
    _formError = null;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.status == AuthStatus.loading;

    return Scaffold(
      appBar: AppBar(title: const Text('Criar conta')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(PzSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.role == 'DRIVER' ? 'Conta de motorista' : 'Conta de passageiro', style: PzTypography.title),
            const SizedBox(height: PzSpacing.md),
            PzTextInput(controller: _nameController, label: 'Nome'),
            const SizedBox(height: PzSpacing.sm),
            PzTextInput(controller: _phoneController, label: 'Telefone'),
            const SizedBox(height: PzSpacing.sm),
            PzTextInput(controller: _emailController, label: 'Email (opcional)'),
            const SizedBox(height: PzSpacing.sm),
            PzPasswordInput(controller: _passwordController, label: 'Password'),
            const SizedBox(height: PzSpacing.sm),
            PzPasswordInput(controller: _confirmPasswordController, label: 'Confirmar password'),
            const SizedBox(height: PzSpacing.xs),
            if (_formError != null) Text(_formError!, style: const TextStyle(color: Colors.red)),
            if (authState.errorMessage != null) Text(authState.errorMessage!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: PzSpacing.md),
            PzPrimaryButton(
              label: 'Criar conta',
              isLoading: isLoading,
              onPressed: isLoading
                  ? null
                  : () async {
                      final router = GoRouter.of(context);
                      setState(() {});
                      if (!_validate()) {
                        setState(() {});
                        return;
                      }
                      await ref.read(authControllerProvider.notifier).register(
                            name: _nameController.text.trim(),
                            phone: _phoneController.text.trim(),
                            email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
                            password: _passwordController.text,
                            role: widget.role,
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
            PzTextButton(label: 'Voltar ao login', onPressed: () => context.go(RouteNames.login)),
          ],
        ),
      ),
    );
  }
}
