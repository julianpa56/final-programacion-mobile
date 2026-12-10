import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entidades.dart';
import 'providers.dart';

/// Notifier de estado para la sesión activa del usuario.
///
/// Riverpod 3.x moderno sin generador de código (AsyncNotifier).
class SesionNotifier extends AsyncNotifier<SesionUsuario?> {
  @override
  Future<SesionUsuario?> build() async {
    final authRepo = ref.watch(authRepositoryProvider);
    return authRepo.obtenerSesionActual();
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final authRepo = ref.read(authRepositoryProvider);
      return authRepo.login(email: email, password: password);
    });
  }

  Future<void> registrar({
    required String nombre,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final authRepo = ref.read(authRepositoryProvider);
      await authRepo.registrar(
        nombre: nombre,
        email: email,
        password: password,
      );
      // Inicia sesión automáticamente tras el registro
      return authRepo.login(email: email, password: password);
    });
  }

  Future<void> cerrarSesion() async {
    final authRepo = ref.read(authRepositoryProvider);
    await authRepo.cerrarSesion();
    state = const AsyncData(null);
  }
}

final sesionNotifierProvider =
    AsyncNotifierProvider<SesionNotifier, SesionUsuario?>(SesionNotifier.new);

