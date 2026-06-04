class GpsLocation {
  GpsLocation({
    required this.routeId,
    required this.userId,
    required this.latitude,
    required this.longitude,
    required this.speed,
    required this.timestamp,
    String? id,
  }) : id = id ?? '${routeId}_${timestamp.microsecondsSinceEpoch}';

  final String id;
  final String routeId;
  final String userId;
  final double latitude;
  final double longitude;
  final double speed;
  final DateTime timestamp;

  factory GpsLocation.fromRealtimeMap(String routeId, Map<String, dynamic> map) {
    final rawTimestamp = map['timestamp'];
    final milliseconds = rawTimestamp is int
        ? rawTimestamp
        : int.tryParse(rawTimestamp?.toString() ?? '') ?? DateTime.now().millisecondsSinceEpoch;

    return GpsLocation(
      routeId: routeId,
      userId: map['usuarioId'] as String? ?? '',
      latitude: (map['latitud'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitud'] as num?)?.toDouble() ?? 0,
      speed: (map['velocidad'] as num?)?.toDouble() ?? 0,
      timestamp: DateTime.fromMillisecondsSinceEpoch(milliseconds),
    );
  }

  Map<String, dynamic> toRealtimeMap() {
    return {
      'latitud': latitude,
      'longitud': longitude,
      'velocidad': speed,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'usuarioId': userId,
    };
  }

  @override
  bool operator ==(Object other) {
    return other is GpsLocation && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
