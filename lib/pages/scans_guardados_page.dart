import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_reader/models/scan_model.dart';
import 'package:qr_reader/providers/auth_provider.dart';
import 'package:qr_reader/services/api_service.dart';
import 'package:qr_reader/utils/utils.dart';

class ScansGuardadosPage extends StatefulWidget {
  const ScansGuardadosPage({super.key});

  @override
  State<ScansGuardadosPage> createState() => _ScansGuardadosPageState();
}

class _ScansGuardadosPageState extends State<ScansGuardadosPage> {
  List<ScanModel> _scans = [];
  bool _isLoading = true;
  String _error = '';
  Map<String, int> _estadisticas = {};

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final username = authProvider.currentUser?.username ?? '';

      // Cargar scans y estadísticas en paralelo
      final resultados = await Future.wait([
        ApiService.obtenerScansGuardados(username),
        ApiService.obtenerEstadisticasUsuario(username),
      ]);

      setState(() {
        _scans = resultados[0] as List<ScanModel>;
        _estadisticas = resultados[1] as Map<String, int>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error al cargar datos: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final username = authProvider.currentUser?.username ?? 'Usuario';

    return Scaffold(
      appBar: AppBar(
        title: Text('Scans en la Nube'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _cargarDatos,
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.deepPurple),
                  SizedBox(height: 16),
                  Text('Cargando desde Supabase...'),
                ],
              ),
            )
          : _error.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red),
                      SizedBox(height: 16),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          _error,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _cargarDatos,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                        ),
                        child: Text('Reintentar', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Card de estadísticas
                    _buildEstadisticasCard(username),
                    
                    // Lista de scans
                    Expanded(
                      child: _scans.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.cloud_off,
                                    size: 64,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'No hay scans guardados',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Los scans eliminados aparecerán aquí',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[400],
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              itemCount: _scans.length,
                              itemBuilder: (context, i) => Card(
                                margin: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: _getColorForTipo(_scans[i].tipo),
                                    child: Icon(
                                      _getIconForTipo(_scans[i].tipo),
                                      color: Colors.white,
                                    ),
                                  ),
                                  title: Text(
                                    _scans[i].valor,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    _scans[i].tipo.toUpperCase(),
                                    style: TextStyle(
                                      color: _getColorForTipo(_scans[i].tipo),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: Icon(
                                    Icons.chevron_right,
                                    color: Colors.grey,
                                  ),
                                  onTap: () {
                                    launchURL(context, _scans[i]);
                                  },
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildEstadisticasCard(String username) {
    return Card(
      margin: EdgeInsets.all(12),
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, color: Colors.deepPurple),
                SizedBox(width: 8),
                Text(
                  username,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  'Total',
                  _estadisticas['total'] ?? 0,
                  Icons.qr_code,
                  Colors.deepPurple,
                ),
                _buildStatItem(
                  'URLs',
                  _estadisticas['http'] ?? 0,
                  Icons.link,
                  Colors.blue,
                ),
                _buildStatItem(
                  'Mapas',
                  _estadisticas['geo'] ?? 0,
                  Icons.map,
                  Colors.green,
                ),
                _buildStatItem(
                  'Otros',
                  _estadisticas['otro'] ?? 0,
                  Icons.more_horiz,
                  Colors.orange,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, int value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        SizedBox(height: 4),
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  IconData _getIconForTipo(String tipo) {
    switch (tipo) {
      case 'http':
        return Icons.link;
      case 'geo':
        return Icons.map;
      default:
        return Icons.more_horiz;
    }
  }

  Color _getColorForTipo(String tipo) {
    switch (tipo) {
      case 'http':
        return Colors.blue;
      case 'geo':
        return Colors.green;
      default:
        return Colors.orange;
    }
  }
}