import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart' show LatLng;

ScanModel scanModelFromJson(String str) => ScanModel.fromJson(json.decode(str));
String scanModelToJson(ScanModel data) => json.encode(data.toJson());

class ScanModel {

  int? id;
  String tipo;     // <<-- YA NO ES NULLABLE
  String valor;

  ScanModel({
    this.id,
    required this.tipo,
    required this.valor,
  });

  LatLng getLatLng() {
    final latLng = valor.substring(4).split(',');
    final lat = double.parse(latLng[0]);
    final lng = double.parse(latLng[1]);
    return LatLng(lat, lng);
  }

  factory ScanModel.fromJson(Map<String, dynamic> json) {
    final valor = json["valor"] ?? '';

    final tipo = json["tipo"] ??
        (valor.startsWith('http')
            ? 'http'
            : valor.startsWith('geo')
                ? 'geo'
                : 'otro');

    return ScanModel(
      id: json["id"],
      tipo: tipo,
      valor: valor,
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "tipo": tipo,
    "valor": valor,
  };
}
