import 'dart:async'; // Necesario para usar temporizadores (Timer) y flujos de datos asíncronos (Stream).
import 'dart:math';  // Provee la clase Random para generar coordenadas aleatorias en el método de fallback.

import 'package:flutter/foundation.dart'; // Contiene clases base de Flutter como ChangeNotifier para el manejo de estado.

import '../data_structures/simple_linked_list/simple_linked_list.dart'; // Importa una estructura de datos local para guardar historial en memoria.
import '../models/gps_location.dart'; // El modelo de datos que representa una ubicación con sus coordenadas.
import '../services/location_service.dart'; // Servicio nativo para acceder al hardware GPS del dispositivo.
import '../services/realtime_location_service.dart'; // Servicio para sincronizar datos con Firebase en tiempo real.

/// Proveedor de estado (Provider) que gestiona el seguimiento activo del usuario.
/// Hereda de ChangeNotifier para poder notificar a la interfaz gráfica cada vez que haya cambios en el estado.
class TrackingProvider extends ChangeNotifier {
  // Constructor que recibe las dependencias requeridas (inyección de dependencias).
  TrackingProvider({
    required LocationService locationService,
    required RealtimeLocationService realtimeService,
  })  : _locationService = locationService, // Asigna el servicio de ubicación al campo privado.
        _realtimeService = realtimeService; // Asigna el servicio en tiempo real al campo privado.

  // Dependencias para acceder al GPS y Firebase.
  final LocationService _locationService;
  final RealtimeLocationService _realtimeService;
  
  // Lista enlazada simple para guardar el historial local de puntos recorridos durante la sesión.
  final history = SimpleLinkedList<GpsLocation>();
  
  // Generador de números aleatorios usado si el GPS falla y se requiere crear datos de prueba.
  final _random = Random();

  // Temporizador ('Timer') que ejecutará el envío de ubicación periódicamente (cada 5 segundos).
  Timer? _timer;
  
  // Bandera que indica si el usuario está actualmente en un viaje (transmitiendo ubicación).
  bool tracking = false;
  
  // Identificador de la ruta en la que está asignado actualmente el usuario. Nulo si no está en viaje.
  String? activeRouteId;
  
  // Identificador del usuario que está transmitiendo. Nulo si no está en viaje.
  String? activeUserId;
  
  // Mensaje de error, por ejemplo, si el permiso de GPS fue denegado o se perdió la señal.
  String? errorMessage;

  // Propiedad 'getter' que devuelve los elementos de la lista enlazada, invertidos para mostrar los más recientes primero.
  List<GpsLocation> get historyItems => history.mostrar().reversed.toList();

  /// Inicia la transmisión continua de ubicación GPS.
  Future<void> startTrip({
    required String routeId, // La ruta que el usuario va a seguir.
    required String userId,  // El ID del usuario.
    required String userName, // El nombre del usuario para identificarlo.
  }) async {
    // Guarda los datos del viaje activo en las variables de estado.
    activeRouteId = routeId;
    activeUserId = userId;
    tracking = true; // Activa el estado de seguimiento.
    errorMessage = null; // Limpia errores previos si los hubiera.
    notifyListeners(); // Notifica a la UI (por ejemplo, el botón cambia de "Iniciar" a "Detener").

    // Llama inmediatamente a la función de envío de ubicación para no tener que esperar los primeros 5 segundos.
    await _sendLocation(routeId: routeId, userId: userId, userName: userName);
    
    // Cancela cualquier temporizador que haya podido quedar ejecutándose accidentalmente.
    _timer?.cancel();
    
    // Inicia un nuevo temporizador que se repite automáticamente.
    _timer = Timer.periodic(
      const Duration(seconds: 5), // El intervalo entre repeticiones es de 5 segundos.
      (_) => _sendLocation(routeId: routeId, userId: userId, userName: userName), // Ejecuta esta función en cada ciclo.
    );
  }

  /// Detiene el viaje actual y borra al usuario del mapa en tiempo real.
  Future<void> stopTrip() async {
    // Detiene el bucle periódico de 5 segundos.
    _timer?.cancel();
    _timer = null;
    
    // Guarda temporalmente el ID de ruta y de usuario antes de anularlos.
    final routeId = activeRouteId;
    final userId = activeUserId;
    
    // Restaura las variables al estado de inactividad.
    tracking = false;
    activeRouteId = null;
    activeUserId = null;
    notifyListeners(); // Actualiza la UI de inmediato.

    // Si había una sesión de ruta activa, manda un comando a Firebase para borrar el ícono del pasajero del mapa de los demás.
    if (routeId != null && userId != null) {
      await _realtimeService.clearUserLocation(routeId: routeId, userId: userId);
      await _realtimeService.clearUserHistory(routeId: routeId, userId: userId);
    }
  }

  // Permite suscribirse a los cambios en tiempo real de una ruta (todas las ubicaciones de los pasajeros).
  Stream<List<GpsLocation>> watchRoute(String routeId) {
    return _realtimeService.watchRouteLocations(routeId);
  }

  // Permite suscribirse al historial temporal dibujado como una línea en el mapa.
  Stream<Map<String, List<GpsLocation>>> watchRouteHistory(String routeId) {
    return _realtimeService.watchRouteHistory(routeId);
  }

  // Limpia el rastro guardado en la memoria RAM local.
  void clearHistory() {
    history.limpiar(); // Llama al método de limpieza de la lista enlazada.
    notifyListeners(); // Obliga a la interfaz a redibujarse sin el historial viejo.
  }

  // --- MÉTODOS PRIVADOS DE FUNCIONAMIENTO INTERNO ---

  /// Lee el sensor GPS y manda los resultados.
  Future<void> _sendLocation({
    required String routeId,
    required String userId,
    required String userName,
  }) async {
    try {
      // Intenta leer la latitud y longitud actuales del sensor físico del teléfono.
      final position = await _locationService.getCurrentPosition();
      
      // Instancia el modelo con los datos recolectados.
      final location = GpsLocation(
        routeId: routeId,
        userId: userId,
        userName: userName,
        latitude: position.latitude,
        longitude: position.longitude,
        speed: position.speed.isFinite ? position.speed : 0, // Verifica que la velocidad sea un número válido.
        timestamp: DateTime.now(), // Añade la marca de tiempo precisa del envío.
      );
      
      // Si tuvo éxito, llama a _save para almacenar y emitir el paquete.
      await _save(location);
      
    } catch (error) {
      // Si el GPS está apagado o falla (por ejemplo, al ejecutarlo en un emulador sin simulación),
      // registraremos el error y generaremos una coordenada falsa para que la app no colapse en modo demo.
      errorMessage = error.toString();
      final location = _fallbackLocation(routeId: routeId, userId: userId, userName: userName);
      await _save(location);
    }
  }

  /// Envía la ubicación a Firebase y a la lista local.
  Future<void> _save(GpsLocation location) async {
    // La inserta en la cola local de puntos para historial.
    history.insertar(location);
    
    // Espera concurrentemente (al mismo tiempo) a que se completen dos tareas en la red:
    // 1. Actualizar el pin en vivo en la BD.
    // 2. Agregar este punto al rastro (history) en la BD.
    await Future.wait([
      _realtimeService.updateRouteLocation(location),
      _realtimeService.appendRouteHistory(location),
    ]);
    
    // Le avisa a los Widgets que dependen de 'historyItems' o del Provider que hay nueva información disponible.
    notifyListeners();
  }

  /// Crea una coordenada "falsa" pero aproximada alrededor del punto -8.1116, -79.0288 para entornos de prueba.
  GpsLocation _fallbackLocation({
    required String routeId,
    required String userId,
    required String userName,
  }) {
    // Genera un ligero salto aleatorio de distancia para simular un vehículo moviéndose.
    final offset = (_random.nextDouble() - 0.5) / 700;
    
    return GpsLocation(
      routeId: routeId,
      userId: userId,
      userName: userName,
      latitude: -8.1116 + offset, // Coordenada base Y + un ruido aleatorio.
      longitude: -79.0288 + offset, // Coordenada base X + un ruido aleatorio.
      speed: 8 + _random.nextDouble() * 6, // Velocidad aleatoria entre 8 y 14 m/s.
      timestamp: DateTime.now(),
    );
  }

  // Método especial de Flutter que se llama justo antes de que este Provider sea destruido.
  @override
  void dispose() {
    // Limpieza de memoria: Siempre se debe cancelar un timer activo para prevenir memory leaks (fugas de memoria).
    _timer?.cancel();
    super.dispose();
  }
}
