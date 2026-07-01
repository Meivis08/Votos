import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/conteo.dart';

/// Clase de servicio REST (RNF07). CRUD completo sobre Firebase Realtime Database.
/// Reemplazar _baseUrl con tu URL real antes de compilar.
class FirebaseService {
  static const String _baseUrl = 'https://votos-mvp-ucv-default-rtdb.firebaseio.com';

  // CREATE - POST
  Future<bool> crearConteo(Conteo conteo) async {
    try {
      final url = Uri.parse('$_baseUrl/conteos.json');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(conteo.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // READ (lista) - GET
  Future<List<Conteo>> listarConteos() async {
    final url = Uri.parse('$_baseUrl/conteos.json');
    final response = await http.get(url);
    if (response.statusCode != 200 || response.body == 'null') return [];
    final Map<String, dynamic> data = json.decode(response.body);
    return data.entries
        .map((e) => Conteo.fromJson(e.key, e.value as Map<String, dynamic>))
        .toList();
  }

  // READ (uno) - GET por id
  Future<Conteo?> obtenerConteo(String id) async {
    final url = Uri.parse('$_baseUrl/conteos/$id.json');
    final response = await http.get(url);
    if (response.statusCode != 200 || response.body == 'null') return null;
    return Conteo.fromJson(id, json.decode(response.body));
  }

  // UPDATE completo - PUT
  Future<bool> actualizarConteo(String id, Conteo conteo) async {
    try {
      final url = Uri.parse('$_baseUrl/conteos/$id.json');
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(conteo.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // UPDATE parcial - PATCH
  Future<bool> actualizarParcial(String id, Map<String, dynamic> campos) async {
    try {
      final url = Uri.parse('$_baseUrl/conteos/$id.json');
      final response = await http.patch(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(campos),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // DELETE
  Future<bool> eliminarConteo(String id) async {
    try {
      final url = Uri.parse('$_baseUrl/conteos/$id.json');
      final response = await http.delete(url);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
