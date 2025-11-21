import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:qr_reader/models/scan_model.dart';

class ApiService {
  // CAMBIA ESTA URL POR LA DE TU API
  static const String baseUrl = 'https://tu-api.com/api';
  
  // Guardar scans eliminados en la API
  static Future<bool> guardarScansEliminados(
    List<ScanModel> scans,
    String username,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/scans/guardar'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'scans': scans.map((s) => s.toJson()).toList(),
        }),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error al guardar scans en API: $e');
      return false;
    }
  }

  // Obtener scans guardados desde la API
  static Future<List<ScanModel>> obtenerScansGuardados(String username) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/scans/$username'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => ScanModel.fromJson(json)).toList();
      }
      
      return [];
    } catch (e) {
      print('Error al obtener scans de API: $e');
      return [];
    }
  }
}