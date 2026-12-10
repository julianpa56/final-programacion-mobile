import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/ajustes_notifier.dart';
import '../../application/auth_notifier.dart';
import '../consentimiento/consentimiento_screen.dart';
import 'login_screen.dart';

class AuthGuard extends ConsumerStatefulWidget {
  final Widget child;

  const AuthGuard({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<AuthGuard> createState() => _AuthGuardState();
}

class _AuthGuardState extends ConsumerState<AuthGuard> {
  bool _consentimientoCompletado = false;

  @override
  Widget build(BuildContext context) {
    final ajustesAsync = ref.watch(ajustesNotifierProvider);
    final sesionAsync = ref.watch(sesionNotifierProvider);

    return ajustesAsync.when(
      data: (ajustes) {
        // Si nunca eligió consentimiento en este dispositivo, mostramos la pantalla inicial
        if (ajustes.consentimientoInternet == null && !_consentimientoCompletado) {
          return ConsentimientoScreen(
            onContinuar: () {
              setState(() {
                _consentimientoCompletado = true;
              });
            },
          );
        }

        return sesionAsync.when(
          data: (sesion) {
            if (sesion == null) {
              return const LoginScreen();
            }
            return widget.child;
          },
          loading: () => const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          ),
          error: (error, stack) => const LoginScreen(),
        );
      },
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => const LoginScreen(),
    );
  }
}
