import '../../domain/entidades.dart';
import '../datasources/clave_firma_service.dart';
import '../datasources/hash_service.dart';
import '../datasources/jwt_service.dart';
import '../datasources/sesion_storage.dart';
import '../db/daos/usuarios_dao.dart';

class AuthException implements Exception {
  final String mensaje;
  const AuthException(this.mensaje);

  @override
  String toString() => mensaje;
}

class CredencialesInvalidasException extends AuthException {
  const CredencialesInvalidasException(
      [super.mensaje = 'Email o contraseña incorrectos.']);
}

class EmailDuplicadoException extends AuthException {
  const EmailDuplicadoException(
      [super.mensaje = 'El correo electrónico ya se encuentra registrado.']);
}

class SesionExpiradaException extends AuthException {
  const SesionExpiradaException(
      [super.mensaje = 'La sesión ha expirado. Por favor, ingresá nuevamente.']);
}

abstract class AuthRepository {
  Future<Usuario> registrar({
    required String nombre,
    required String email,
    required String password,
  });

  Future<SesionUsuario> login({
    required String email,
    required String password,
  });

  Future<SesionUsuario?> obtenerSesionActual();

  Future<void> cerrarSesion();

  Future<void> validarSesionActiva();
}

class AuthRepositoryImpl implements AuthRepository {
  final UsuariosDao usuariosDao;
  final HashService hashService;
  final ClaveFirmaService claveFirmaService;
  final JwtService jwtService;
  final SesionStorage sesionStorage;

  AuthRepositoryImpl({
    required this.usuariosDao,
    required this.hashService,
    required this.claveFirmaService,
    required this.jwtService,
    required this.sesionStorage,
  });

  @override
  Future<Usuario> registrar({
    required String nombre,
    required String email,
    required String password,
  }) async {
    final emailNormalizado = email.trim().toLowerCase();
    if (emailNormalizado.isEmpty || !emailNormalizado.contains('@')) {
      throw const AuthException('El formato del correo electrónico es inválido.');
    }
    if (nombre.trim().isEmpty) {
      throw const AuthException('El nombre es obligatorio.');
    }

    hashService.validarPassword(password);

    final existente = await usuariosDao.buscarPorEmail(emailNormalizado);
    if (existente != null) {
      throw const EmailDuplicadoException();
    }

    final hash = await hashService.hashearPassword(password);
    final ahora = DateTime.now();
    final id = await usuariosDao.crearUsuario(
      nombre: nombre.trim(),
      email: emailNormalizado,
      passwordHash: hash,
      creadoEn: ahora,
    );

    return Usuario(
      id: id,
      nombre: nombre.trim(),
      email: emailNormalizado,
      creadoEn: ahora,
    );
  }

  @override
  Future<SesionUsuario> login({
    required String email,
    required String password,
  }) async {
    final emailNormalizado = email.trim().toLowerCase();
    final usuario = await usuariosDao.buscarPorEmail(emailNormalizado);
    if (usuario == null) {
      throw const CredencialesInvalidasException();
    }

    final passwordValida =
        await hashService.verificarPassword(password, usuario.passwordHash);
    if (!passwordValida) {
      throw const CredencialesInvalidasException();
    }

    final claveSecreta = await claveFirmaService.obtenerOGenerarClave();
    final token = jwtService.generarToken(
      usuarioId: usuario.id,
      email: usuario.email,
      nombre: usuario.nombre,
      claveSecreta: claveSecreta,
    );

    await sesionStorage.guardarToken(token);

    return SesionUsuario(
      usuarioId: usuario.id,
      nombre: usuario.nombre,
      email: usuario.email,
      tokenJwt: token,
    );
  }

  @override
  Future<SesionUsuario?> obtenerSesionActual() async {
    final token = await sesionStorage.obtenerToken();
    if (token == null) {
      return null;
    }

    final claveSecreta = await claveFirmaService.obtenerOGenerarClave();
    try {
      final datos = jwtService.validarToken(
        token: token,
        claveSecreta: claveSecreta,
      );

      final usuario = await usuariosDao.buscarPorId(datos.usuarioId);
      final nombre = usuario?.nombre ?? datos.nombre ?? 'Usuario';

      return SesionUsuario(
        usuarioId: datos.usuarioId,
        nombre: nombre,
        email: datos.email,
        tokenJwt: token,
      );
    } catch (_) {
      // Token vencido o firma inválida: limpiamos la sesión local
      await sesionStorage.borrarToken();
      return null;
    }
  }

  @override
  Future<void> cerrarSesion() async {
    await sesionStorage.borrarToken();
  }

  @override
  Future<void> validarSesionActiva() async {
    final sesion = await obtenerSesionActual();
    if (sesion == null) {
      throw const SesionExpiradaException();
    }
  }
}
