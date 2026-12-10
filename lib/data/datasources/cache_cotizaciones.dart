import '../../core/reloj.dart';
import '../../domain/entidades.dart';
import '../../domain/enums.dart';

class CacheCotizaciones {
  static const Duration ttl = Duration(seconds: 60);

  final Reloj reloj;
  List<Cotizacion>? _datos;
  DateTime? _guardadoEn;

  CacheCotizaciones({this.reloj = relojSistema});

  /// Indica si la caché tiene datos vigentes (menos de 60 segundos).
  bool get esValida {
    if (_datos == null || _guardadoEn == null) return false;
    final ahora = reloj();
    return ahora.difference(_guardadoEn!) < ttl;
  }

  /// Guarda una nueva lista en memoria.
  void guardar(List<Cotizacion> cotizaciones) {
    _datos = cotizaciones;
    _guardadoEn = reloj();
  }

  /// Devuelve los datos en caché marcados con [OrigenDato.cache].
  List<Cotizacion>? obtener() {
    if (!esValida) return null;

    return _datos!.map((c) {
      return Cotizacion(
        casa: c.casa,
        nombre: c.nombre,
        compra: c.compra,
        venta: c.venta,
        fechaActualizacion: c.fechaActualizacion,
        origen: OrigenDato.cache,
        desactualizada: false,
        capturadoEn: c.capturadoEn,
      );
    }).toList();
  }

  /// Invalida la caché forzando una nueva consulta.
  void limpiar() {
    _datos = null;
    _guardadoEn = null;
  }
}

