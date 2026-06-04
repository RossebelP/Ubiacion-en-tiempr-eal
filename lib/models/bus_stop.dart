import 'package:latlong2/latlong.dart';

class BusStop implements Comparable<BusStop> {
  const BusStop({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;

  LatLng get position => LatLng(latitude, longitude);

  factory BusStop.search(String name) {
    return BusStop(id: 'search-${name.toLowerCase()}', name: name, latitude: 0, longitude: 0);
  }

  factory BusStop.fromMap(String id, Map<String, dynamic> map) {
    return BusStop(
      id: id,
      name: map['nombre'] as String? ?? 'Paradero',
      latitude: (map['latitud'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitud'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': name,
      'latitud': latitude,
      'longitud': longitude,
    };
  }

  @override
  int compareTo(BusStop other) {
    return _normalize(name).compareTo(_normalize(other.name));
  }

  static String _normalize(String value) {
    return value.trim().toLowerCase();
  }

  @override
  bool operator ==(Object other) {
    return other is BusStop && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
