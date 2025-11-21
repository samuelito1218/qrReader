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

  @override
  void initState() {
    super.initState();
    _cargarScans();
  }

  Future<void> _cargarScans() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final username = authProvider.currentUser?.username ?? '';

      final scans = await ApiService.obtenerScansGuardados(username);

      setState(() {
        _scans = scans;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error al cargar scans: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Scans Guardados en la Nube'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _cargarScans,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red),
                      SizedBox(height: 16),
                      Text(_error),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _cargarScans,
                        child: Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : _scans.isEmpty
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
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _scans.length,
                      itemBuilder: (context, i) => Dismissible(
                        key: UniqueKey(),
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerLeft,
                          padding: EdgeInsets.only(left: 20),
                          child: Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (direction) {
                          // Aquí podrías implementar eliminación de la API
                          setState(() {
                            _scans.removeAt(i);
                          });
                        },
                        child: ListTile(
                          leading: Icon(
                            _scans[i].tipo == 'http'
                                ? Icons.home
                                : Icons.map,
                            color: Colors.deepPurple,
                          ),
                          title: Text(_scans[i].valor),
                          subtitle: Text(_scans[i].tipo.toUpperCase()),
                          trailing: Icon(Icons.keyboard_arrow_right),
                          onTap: () {
                            launchURL(context, _scans[i]);
                          },
                        ),
                      ),
                    ),
    );
  }
}