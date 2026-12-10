/// Tipo de función para abstraer e inyectar el reloj del sistema en pruebas unitarias.
typedef Reloj = DateTime Function();

/// Implementación estándar que devuelve la fecha y hora actual del sistema.
DateTime relojSistema() => DateTime.now();
