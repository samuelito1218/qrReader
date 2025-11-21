import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:qr_reader/models/scan_model.dart';

class MapaPage extends StatefulWidget {
  const MapaPage({super.key});

  @override
  State<MapaPage> createState() => _MapaPageState();
}

class _MapaPageState extends State<MapaPage> {
  GoogleMapController? _mapController;
  Position? _currentPosition;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  bool _isLoading = true;

  // REEMPLAZA CON TU API KEY DE GOOGLE MAPS
  final String _googleMapsApiKey = "AIzaSyCZAukzNN53-0RsVNlTNNDdcBowwRjIdCI";

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    await _getCurrentLocation();
    setState(() => _isLoading = false);
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Verificar si el servicio está habilitado
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor activa la ubicación')),
      );
      return;
    }

    // Verificar permisos
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Permisos de ubicación denegados')),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Permisos de ubicación permanentemente denegados'),
        ),
      );
      return;
    }

    // Obtener posición actual
    _currentPosition = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {});
  }

  Future<void> _drawRoute(LatLng origin, LatLng destination) async {
    // Limpiar marcadores y polylines anteriores
    _markers.clear();
    _polylines.clear();

    // Agregar marcadores
    _markers.add(Marker(
      markerId: MarkerId('origin'),
      position: origin,
      infoWindow: InfoWindow(title: 'Mi ubicación'),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
    ));

    _markers.add(Marker(
      markerId: MarkerId('destination'),
      position: destination,
      infoWindow: InfoWindow(title: 'Destino'),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
    ));

    // Obtener puntos de la ruta
    PolylinePoints polylinePoints = PolylinePoints();
    
    try {
      PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
        googleApiKey: _googleMapsApiKey,
        request: PolylineRequest(
          origin: PointLatLng(origin.latitude, origin.longitude),
          destination: PointLatLng(destination.latitude, destination.longitude),
          mode: TravelMode.driving,
        ),
      );

      if (result.points.isNotEmpty) {
        List<LatLng> polylineCoordinates = [];
        
        result.points.forEach((PointLatLng point) {
          polylineCoordinates.add(LatLng(point.latitude, point.longitude));
        });

        // Crear polyline
        _polylines.add(Polyline(
          polylineId: PolylineId('route'),
          color: Colors.blue,
          width: 5,
          points: polylineCoordinates,
        ));

        // Ajustar cámara para mostrar toda la ruta
        LatLngBounds bounds = LatLngBounds(
          southwest: LatLng(
            origin.latitude < destination.latitude
                ? origin.latitude
                : destination.latitude,
            origin.longitude < destination.longitude
                ? origin.longitude
                : destination.longitude,
          ),
          northeast: LatLng(
            origin.latitude > destination.latitude
                ? origin.latitude
                : destination.latitude,
            origin.longitude > destination.longitude
                ? origin.longitude
                : destination.longitude,
          ),
        );

        _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se pudo calcular la ruta: ${result.errorMessage}'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al calcular ruta: $e')),
      );
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Obtener el scan si viene como argumento
    final ScanModel? scan = ModalRoute.of(context)?.settings.arguments as ScanModel?;

    if (scan != null && scan.tipo == 'geo' && _currentPosition != null) {
      // Extraer coordenadas del QR (formato: geo:lat,lon)
      final coords = scan.valor.replaceAll('geo:', '').split(',');
      if (coords.length >= 2) {
        final destLat = double.tryParse(coords[0].trim());
        final destLng = double.tryParse(coords[1].trim());

        if (destLat != null && destLng != null) {
          final origin = LatLng(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
          );
          final destination = LatLng(destLat, destLng);

          // Dibujar ruta solo una vez
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_polylines.isEmpty) {
              _drawRoute(origin, destination);
            }
          });
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Mapa'),
        backgroundColor: Colors.deepPurple,
        actions: [
          if (scan != null && _currentPosition != null)
            IconButton(
              icon: Icon(Icons.my_location),
              onPressed: () {
                if (_currentPosition != null) {
                  _mapController?.animateCamera(
                    CameraUpdate.newLatLng(
                      LatLng(
                        _currentPosition!.latitude,
                        _currentPosition!.longitude,
                      ),
                    ),
                  );
                }
              },
            ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _currentPosition == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.location_off, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No se pudo obtener la ubicación'),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () async {
                          setState(() => _isLoading = true);
                          await _getCurrentLocation();
                          setState(() => _isLoading = false);
                        },
                        child: Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: LatLng(
                      _currentPosition!.latitude,
                      _currentPosition!.longitude,
                    ),
                    zoom: 14,
                  ),
                  markers: _markers,
                  polylines: _polylines,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  onMapCreated: (controller) {
                    _mapController = controller;
                  },
                ),
    );
  }
}