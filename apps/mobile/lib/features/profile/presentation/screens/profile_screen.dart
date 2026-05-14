import 'package:flutter/material.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: Center(
        child: Text(
          user == null
              ? 'Perfil nao suportado no mobile.'
              : 'Este perfil sera gerido no painel administrativo.',
        ),
      ),
    );
  }
}
