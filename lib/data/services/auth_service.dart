import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Servicio de autenticacion simulada (no es seguridad de produccion).
/// Usuario: personero | Clave: 1234 (ya viene hasheada con SHA-256).
class AuthService {
  static const String _usuarioValido = 'personero';
  static const String _claveHashValida =
      '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4';

  String _hashClave(String clave) => sha256.convert(utf8.encode(clave)).toString();

  String _generarToken(String usuario) {
    final raw = '$usuario-${DateTime.now().millisecondsSinceEpoch}';
    return sha256.convert(utf8.encode(raw)).toString();
  }

  Future<bool> login(String nombrePersonero, String usuario, String clave) async {
    final usuarioLimpio = usuario.trim();
    final claveHash = _hashClave(clave.trim());
    final valido = usuarioLimpio == _usuarioValido && claveHash == _claveHashValida;
    if (valido) {
      final token = _generarToken(usuarioLimpio);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      await prefs.setString('nombrePersonero', nombrePersonero.trim());
      await prefs.setString('usuario', usuarioLimpio);
    }
    return valido;
  }

  Future<String?> obtenerNombrePersonero() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('nombrePersonero');
  }

  Future<bool> sesionActiva() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') != null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
