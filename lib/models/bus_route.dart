import 'bus_stop.dart';

class BusRoute {
  const BusRoute({
    required this.id,
    required this.name,
    required this.description,
    required this.stops,
  });

  final String id;
  final String name;
  final String description;
  final List<BusStop> stops;

  factory BusRoute.fromMap(String id, Map<String, dynamic> map, List<BusStop> stops) {
    return BusRoute(
      id: id,
      name: map['nombre'] as String? ?? 'Ruta',
      description: map['descripcion'] as String? ?? '',
      stops: stops,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': name,
      'descripcion': description,
      'paraderos': stops.map((stop) => stop.id).toList(),
    };
  }

  @override
  bool operator ==(Object other) {
    return other is BusRoute && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
