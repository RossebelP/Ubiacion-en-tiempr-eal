/// Clase modelo que representa una ubicación GPS capturada en un instante de tiempo.
/// Se utiliza para enviar, recibir y dibujar las posiciones de los usuarios en el mapa en tiempo real.
class GpsLocation {
  // Constructor principal del modelo GpsLocation.
  // Utiliza parámetros nombrados obligatorios (required) para asegurar que todos los datos
  // esenciales de la ubicación siempre estén presentes al crear una instancia.
  GpsLocation({
    required this.routeId,   // ID de la ruta en la que está viajando el usuario.
    required this.userId,    // ID único del usuario (proveniente de Firebase Auth).
    required this.userName,  // Nombre público del usuario para mostrarlo en los pines del mapa.
    required this.latitude,  // Coordenada Y (latitud) geográfica de la ubicación actual.
    required this.longitude, // Coordenada X (longitud) geográfica de la ubicación actual.
    required this.speed,     // Velocidad de movimiento del dispositivo (en metros por segundo).
    required this.timestamp, // Marca de tiempo (fecha y hora exacta) de esta lectura de GPS.
    String? id,              // Parámetro opcional para proveer un ID explícito a esta coordenada.
  }) // 'Initializer list': Si no se provee un 'id' explícito, se autogenera uno concatenando el ID 
     // de la ruta con los microsegundos actuales, garantizando un identificador único por cada punto.
     : id = id ?? '${routeId}_${timestamp.microsecondsSinceEpoch}';

  // Variables finales (inmutables). Una vez asignadas en el constructor, no se pueden modificar.
  final String id;          // El identificador único de este registro específico.
  final String routeId;     // La ruta a la cual este punto GPS pertenece (e.g. 'ruta_a', 'ruta_b').
  final String userId;      // Identificador del usuario que emitió esta ubicación.
  final String userName;    // Nombre visual del usuario para inyectarlo en el mapa.
  final double latitude;    // Latitud en la Tierra.
  final double longitude;   // Longitud en la Tierra.
  final double speed;       // Velocidad del vehículo registrada.
  final DateTime timestamp; // Objeto de fecha y hora representando el momento exacto del registro.

  // Constructor de fábrica ('factory constructor') que sirve para convertir
  // un mapa (un JSON o un documento de Firebase) en un objeto nativo de Dart (GpsLocation).
  factory GpsLocation.fromRealtimeMap(String routeId, Map<String, dynamic> map) {
    // Primero, intenta leer el valor 'timestamp' del diccionario entrante.
    final rawTimestamp = map['timestamp'];
    
    // Si 'rawTimestamp' ya es un entero, lo guarda en 'milliseconds'.
    // Si no lo es, intenta convertirlo a String y luego hacerle un parse a Entero.
    // Si ambas cosas fallan, toma el tiempo actual de la app como respaldo (fallback) de seguridad.
    final milliseconds = rawTimestamp is int
        ? rawTimestamp
        : int.tryParse(rawTimestamp?.toString() ?? '') ?? DateTime.now().millisecondsSinceEpoch;

    // Retorna una nueva instancia de 'GpsLocation' poblada con los datos transformados.
    return GpsLocation(
      routeId: routeId, // Se asigna la ruta que vino por parámetro.
      // Se castea cada campo al tipo esperado; si es nulo, se le da un valor por defecto (ej. string vacío o 0).
      userId: map['usuarioId'] as String? ?? '',
      userName: map['userName'] as String? ?? 'Pasajero', // Fallback si el usuario no tiene nombre en la base de datos.
      latitude: (map['latitud'] as num?)?.toDouble() ?? 0, 
      longitude: (map['longitud'] as num?)?.toDouble() ?? 0,
      speed: (map['velocidad'] as num?)?.toDouble() ?? 0,
      // Se reconstruye el DateTime original en Dart a partir de los milisegundos desde epoch (1970).
      timestamp: DateTime.fromMillisecondsSinceEpoch(milliseconds),
    );
  }

  // Método que convierte este objeto de Dart de nuevo a un mapa (JSON).
  // Se usa antes de enviar la información a Firebase Realtime Database.
  Map<String, dynamic> toRealtimeMap() {
    return {
      'latitud': latitude,  // Guarda la latitud
      'longitud': longitude, // Guarda la longitud
      'velocidad': speed,   // Guarda la velocidad
      'timestamp': timestamp.millisecondsSinceEpoch, // Convierte la fecha en un formato universal numérico.
      'usuarioId': userId,  // Guarda el ID del dueño de este punto.
      'userName': userName, // Guarda el nombre explícito para que otros usuarios no deban buscarlo en otra tabla.
    };
  }

  // Sobrescribe el operador de igualdad (==) para que Dart pueda comparar dos GpsLocation.
  // En lugar de comparar si son la misma instancia en memoria, los considera iguales si sus 'id' coinciden.
  @override
  bool operator ==(Object other) {
    return other is GpsLocation && other.id == id;
  }

  // Sobrescribe el código hash de la clase para mantener coherencia con el operador ==.
  // Es requerido sobrescribirlo siempre que se sobrescriba (==) para que funcione bien en Colecciones como 'Set'.
  @override
  int get hashCode => id.hashCode;
}
