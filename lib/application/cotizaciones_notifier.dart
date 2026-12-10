import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entidades.dart';
import 'providers.dart';

class CotizacionesNotifier extends AsyncNotifier<List<Cotizacion>> {
  @override
  Future<List<Cotizacion>> build() async {
    final repo = ref.watch(cotizacionesRepositoryProvider);
    return repo.obtenerCotizaciones();
  }

  /// Actualiza las cotizaciones (forzando o no el refresco de caché).
  Future<void> refrescar({bool forzar = false}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(cotizacionesRepositoryProvider);
      return repo.obtenerCotizaciones(forzarRefresco: forzar);
    });
  }
}

final cotizacionesNotifierProvider =
    AsyncNotifierProvider<CotizacionesNotifier, List<Cotizacion>>(
  CotizacionesNotifier.new,
);

