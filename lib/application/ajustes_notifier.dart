import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers.dart';

class EstadoAjustes {
  final bool? consentimientoInternet;
  final int intervaloHistoricoMinutos;
  final bool cargando;

  const EstadoAjustes({
    required this.consentimientoInternet,
    required this.intervaloHistoricoMinutos,
    this.cargando = false,
  });

  EstadoAjustes copyWith({
    bool? Function()? consentimientoInternet,
    int? intervaloHistoricoMinutos,
    bool? cargando,
  }) {
    return EstadoAjustes(
      consentimientoInternet: consentimientoInternet != null
          ? consentimientoInternet()
          : this.consentimientoInternet,
      intervaloHistoricoMinutos:
          intervaloHistoricoMinutos ?? this.intervaloHistoricoMinutos,
      cargando: cargando ?? this.cargando,
    );
  }
}

class AjustesNotifier extends AsyncNotifier<EstadoAjustes> {
  @override
  Future<EstadoAjustes> build() async {
    final repo = ref.watch(ajustesRepositoryProvider);
    final consentimiento = await repo.obtenerConsentimientoInternet();
    final intervalo = await repo.obtenerIntervaloHistoricoMinutos();

    return EstadoAjustes(
      consentimientoInternet: consentimiento,
      intervaloHistoricoMinutos: intervalo,
    );
  }

  Future<void> setConsentimiento(bool consentido) async {
    final repo = ref.read(ajustesRepositoryProvider);
    await repo.guardarConsentimientoInternet(consentido);
    state = AsyncData(state.requireValue.copyWith(
      consentimientoInternet: () => consentido,
    ));
  }

  Future<void> setIntervaloHistorico(int minutos) async {
    final repo = ref.read(ajustesRepositoryProvider);
    await repo.guardarIntervaloHistoricoMinutos(minutos);
    state = AsyncData(state.requireValue.copyWith(
      intervaloHistoricoMinutos: minutos,
    ));
  }

  Future<void> cargarDatosDemo() async {
    final repo = ref.read(ajustesRepositoryProvider);
    await repo.cargarDatosEjemplo();
  }

  Future<void> eliminarDatosDemo() async {
    final repo = ref.read(ajustesRepositoryProvider);
    await repo.eliminarDatosEjemplo();
  }
}

final ajustesNotifierProvider =
    AsyncNotifierProvider<AjustesNotifier, EstadoAjustes>(
  AjustesNotifier.new,
);

