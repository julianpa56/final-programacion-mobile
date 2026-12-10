import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import '../../core/reloj.dart';

class TokenInvalidoException implements Exception {
  final String mensaje;
  const TokenInvalidoException(this.mensaje);

  @override
  String toString() => mensaje;
}

class DatosTokenJwt {
  final int usuarioId;
  final String email;
  final String? nombre;
  final DateTime expiraEn;

  const DatosTokenJwt({
    required this.usuarioId,
    required this.email,
    this.nombre,
    required this.expiraEn,
  });
}

class JwtService {
  final Reloj reloj;
  static const String emisor = 'dolar_app';
  static const String audiencia = 'dolar_app';
  static const Duration vigencia = Duration(hours: 2);

  const JwtService({this.reloj = relojSistema});

  /// Genera un token JWT firmado con HS256 con claims sub, email, iss, aud, iat y exp (2 horas).
  String generarToken({
    required int usuarioId,
    required String email,
    String? nombre,
    required String claveSecreta,
  }) {
    final ahoraUtc = reloj().toUtc();
    final expiraEnUtc = ahoraUtc.add(vigencia);

    final payload = <String, dynamic>{
      'sub': usuarioId.toString(),
      'email': email,
      'iat': ahoraUtc.millisecondsSinceEpoch ~/ 1000,
      'exp': expiraEnUtc.millisecondsSinceEpoch ~/ 1000,
    };
    if (nombre != null) {
      payload['nombre'] = nombre;
    }

    final jwt = JWT(
      payload,
      issuer: emisor,
      audience: Audience.one(audiencia),
    );

    return jwt.sign(
      SecretKey(claveSecreta),
      algorithm: JWTAlgorithm.HS256,
    );
  }

  /// Valida la firma HS256 y la vigencia temporal del token contra el [reloj] inyectable.
  DatosTokenJwt validarToken({
    required String token,
    required String claveSecreta,
  }) {
    try {
      final ahoraUtc = reloj().toUtc();

      // Desactivamos checkExpiresIn interno de la librería para usar nuestro Reloj inyectable
      final jwt = JWT.verify(
        token,
        SecretKey(claveSecreta),
        checkExpiresIn: false,
        issuer: emisor,
        audience: Audience.one(audiencia),
      );

      final payload = jwt.payload;
      if (payload is! Map<String, dynamic>) {
        throw const TokenInvalidoException('Payload JWT con formato inválido.');
      }

      final subStr = payload['sub'] as String?;
      final email = payload['email'] as String?;
      final nombre = payload['nombre'] as String?;
      final expNum = payload['exp'] as int?;

      if (subStr == null || email == null) {
        throw const TokenInvalidoException('Faltan claims obligatorios (sub, email).');
      }

      final usuarioId = int.tryParse(subStr);
      if (usuarioId == null) {
        throw const TokenInvalidoException('El claim sub no es un ID entero válido.');
      }

      final expiraEnUtc = expNum != null
          ? DateTime.fromMillisecondsSinceEpoch(expNum * 1000, isUtc: true)
          : ahoraUtc.add(vigencia);

      if (ahoraUtc.isAfter(expiraEnUtc)) {
        throw const TokenInvalidoException('El token ha expirado.');
      }

      return DatosTokenJwt(
        usuarioId: usuarioId,
        email: email,
        nombre: nombre,
        expiraEn: expiraEnUtc,
      );
    } on TokenInvalidoException {
      rethrow;
    } on JWTException catch (e) {
      throw TokenInvalidoException('Firma o token JWT inválido: ${e.message}');
    }
  }
}
