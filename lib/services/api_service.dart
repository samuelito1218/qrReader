import 'package:qr_reader/models/scan_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ApiService {
  static final SupabaseClient _supabase = Supabase.instance.client;
  
  // Guardar scans eliminados en Supabase
  static Future<bool> guardarScansEliminados(
    List<ScanModel> scans,
    String username,
  ) async {
    try {
      // Preparar los datos para insertar
      final List<Map<String, dynamic>> scansData = scans.map((scan) {
        return {
          'username': username,
          'tipo': scan.tipo,
          'valor': scan.valor,
        };
      }).toList();

      // Insertar en Supabase
      await _supabase.from('scans_eliminados').insert(scansData);

      print('✅ ${scans.length} scans guardados exitosamente en Supabase');
      return true;
    } catch (e) {
      print('❌ Error al guardar scans en Supabase: $e');
      return false;
    }
  }

  // Obtener scans guardados desde Supabase
  static Future<List<ScanModel>> obtenerScansGuardados(String username) async {
    try {
      final response = await _supabase
          .from('scans_eliminados')
          .select()
          .eq('username', username)
          .order('fecha_eliminacion', ascending: false);

      print('✅ ${response.length} scans recuperados de Supabase');

      // Convertir los datos a ScanModel
      List<ScanModel> scans = [];
      for (var item in response) {
        scans.add(ScanModel(
          tipo: item['tipo'] as String,
          valor: item['valor'] as String,
        ));
      }

      return scans;
    } catch (e) {
      print('❌ Error al obtener scans de Supabase: $e');
      return [];
    }
  }

  // Método adicional: Eliminar un scan específico de Supabase
  static Future<bool> eliminarScanGuardado(int id) async {
    try {
      await _supabase
          .from('scans_eliminados')
          .delete()
          .eq('id', id);

      print('✅ Scan eliminado de Supabase');
      return true;
    } catch (e) {
      print('❌ Error al eliminar scan de Supabase: $e');
      return false;
    }
  }

  // Método adicional: Obtener estadísticas del usuario
  static Future<Map<String, int>> obtenerEstadisticasUsuario(String username) async {
    try {
      final response = await _supabase
          .from('scans_eliminados')
          .select()
          .eq('username', username);

      int totalScans = response.length;
      int scansHttp = response.where((s) => s['tipo'] == 'http').length;
      int scansGeo = response.where((s) => s['tipo'] == 'geo').length;
      int scansOtro = response.where((s) => s['tipo'] == 'otro').length;

      return {
        'total': totalScans,
        'http': scansHttp,
        'geo': scansGeo,
        'otro': scansOtro,
      };
    } catch (e) {
      print('❌ Error al obtener estadísticas: $e');
      return {
        'total': 0,
        'http': 0,
        'geo': 0,
        'otro': 0,
      };
    }
  }
}