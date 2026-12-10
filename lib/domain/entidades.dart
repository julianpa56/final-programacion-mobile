import 'package:meta/meta.dart';
import '../core/dinero.dart';
import 'enums.dart';

/// Entidad de dominio que representa a un usuario registrado localmente.
@immutable
class Usuario {
  final int id;
  final String nombre;
  final String email;
  final DateTime creadoEn;

  const Usuario({
    required this.id,
    required this.nombre,
    required this.email,
    required this.creadoEn,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Usuario && other.id == id);

  @override
  int get hashCode => id.hashCode;
}

/// Sesión activa del usuario autenticado.
@immutable
class SesionUsuario {
  final int usuarioId;
  final String nombre;
  final String email;
  final String tokenJwt;

  const SesionUsuario({
    required this.usuarioId,
    required this.nombre,
    required this.email,
    required this.tokenJwt,
  });
}

/// Entidad de dominio para una cotización de una casa de cambio.
@immutable
class Cotizacion {
  final CasaDolar casa;
  final String nombre;
  final Dinero? compra;
  final Dinero? venta;
  final DateTime? fechaActualizacion;
  final OrigenDato origen;
  final bool desactualizada;
  final DateTime capturadoEn;

  const Cotizacion({
    required this.casa,
    required this.nombre,
    required this.compra,
    required this.venta,
    required this.fechaActualizacion,
    required this.origen,
    required this.desactualizada,
    required this.capturadoEn,
  });

  /// Spread: diferencia entre precio de venta y compra.
  Dinero? get spread {
    if (compra != null && venta != null) {
      return venta! - compra!;
    }
    return null;
  }
}

/// Entidad de dominio para una operación de compra o venta realizada por el usuario.
@immutable
class Operacion {
  final int? id;
  final int usuarioId;
  final TipoOperacion tipo;
  final CasaDolar casa;
  final Dinero cantidad; // en centavos de USD
  final Dinero precio; // en centavos de ARS
  final DateTime fecha;

  const Operacion({
    this.id,
    required this.usuarioId,
    required this.tipo,
    required this.casa,
    required this.cantidad,
    required this.precio,
    required this.fecha,
  });

  /// Costo total de la operación calculado con redondeo half-up.
  Dinero get costoTotal =>
      Dinero(costoEnCentavos(cantidad.centavos, precio.centavos));
}
