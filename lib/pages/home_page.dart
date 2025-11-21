import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_reader/pages/direcciones_page.dart';
import 'package:qr_reader/pages/mapas_page.dart';
import 'package:qr_reader/pages/otras_opciones_page.dart';
import 'package:qr_reader/pages/scans_guardados_page.dart';
import 'package:qr_reader/providers/auth_provider.dart';
import 'package:qr_reader/providers/scan_list_provider.dart';
import 'package:qr_reader/providers/ui_provider.dart';
import 'package:qr_reader/services/api_service.dart';
import 'package:qr_reader/widgets/custom_navigatorbar.dart';
import 'package:qr_reader/widgets/scan_button.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text('Historial'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        actions: [
          // Botón para ver scans guardados en API
          IconButton(
            icon: Icon(Icons.cloud_download, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ScansGuardadosPage(),
                ),
              );
            },
          ),
          // Botón para borrar todos
          IconButton(
            icon: Icon(Icons.delete_forever, color: Colors.red),
            onPressed: () async {
              final scanListProvider = Provider.of<ScanListProvider>(
                context,
                listen: false,
              );

              // Obtener todos los scans antes de borrar
              final scansABorrar = await scanListProvider.scans;

              if (scansABorrar.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('No hay scans para borrar')),
                );
                return;
              }

              // Confirmar borrado
              final confirmar = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Confirmar'),
                  content: Text(
                    '¿Deseas borrar todos los scans? Se guardarán en la nube.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text('Borrar'),
                    ),
                  ],
                ),
              );

              if (confirmar != true) return;

              // Mostrar loading
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => Center(
                  child: CircularProgressIndicator(),
                ),
              );

              // Guardar en API antes de borrar
              final username = authProvider.currentUser?.username ?? 'unknown';
              final guardado = await ApiService.guardarScansEliminados(
                scansABorrar,
                username,
              );

              // Borrar de la BD local
              await scanListProvider.borrarTodos();

              Navigator.pop(context); // Cerrar loading

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    guardado
                        ? 'Scans borrados y guardados en la nube'
                        : 'Scans borrados (error al guardar en nube)',
                  ),
                  backgroundColor: guardado ? Colors.green : Colors.orange,
                ),
              );
            },
          ),
          // Botón de logout
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Cerrar Sesión'),
                  content: Text('¿Deseas cerrar sesión?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () {
                        authProvider.logout();
                        Navigator.pushReplacementNamed(context, 'login');
                      },
                      child: Text('Salir'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: _HomePageBody(),
      bottomNavigationBar: CustomNavigatorbar(),
      floatingActionButton: ScanButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class _HomePageBody extends StatelessWidget {
  const _HomePageBody({super.key});

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final currentIndex = uiProvider.selectedMenuOpt;
    final scanListProvider = Provider.of<ScanListProvider>(context, listen: false);

    switch (currentIndex) {
      case 0:
        scanListProvider.cargarScanPorTipo('geo');
        return MapasPage();

      case 1:
        scanListProvider.cargarScanPorTipo('http');
        return DireccionesPage();

      case 2:
        scanListProvider.cargarScanPorTipo('otro');
        return OtraPage();

      default:
        return MapasPage();
    }
  }
}