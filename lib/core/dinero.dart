import 'package:meta/meta.dart';

/// Value object que representa un importe monetario expresado en centavos enteros.
///
/// Cantidad en centavos de USD; precio y costo en centavos de ARS.
@immutable
class Dinero implements Comparable<Dinero> {
  final int centavos;

  const Dinero(this.centavos);

  const Dinero.cero() : centavos = 0;

  factory Dinero.desdeMonto(double monto) {
    return Dinero((monto * 100).round());
  }

  double get aMonto => centavos / 100.0;

  bool get esCero => centavos == 0;
  bool get esPositivo => centavos > 0;
  bool get esNegativo => centavos < 0;

  Dinero operator +(Dinero otro) => Dinero(centavos + otro.centavos);
  Dinero operator -(Dinero otro) => Dinero(centavos - otro.centavos);
  Dinero operator -() => Dinero(-centavos);

  bool operator <(Dinero otro) => centavos < otro.centavos;
  bool operator <=(Dinero otro) => centavos <= otro.centavos;
  bool operator >(Dinero otro) => centavos > otro.centavos;
  bool operator >=(Dinero otro) => centavos >= otro.centavos;

  @override
  int compareTo(Dinero otro) => centavos.compareTo(otro.centavos);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Dinero && other.centavos == centavos);

  @override
  int get hashCode => centavos.hashCode;

  @override
  String toString() => centavos.toString();
}

/// Función de redondeo half-up para calcular el costo o resultado en centavos de ARS.
///
/// `c` es cantidad en centavos de USD, `p` es precio en centavos de ARS.
/// Fórmula oficial de la cátedra: `(c * p + 50) ~/ 100`.
int costoEnCentavos(int cantidadCentavos, int precioCentavos) {
  return (cantidadCentavos * precioCentavos + 50) ~/ 100;
}
