import '../models/bus_route.dart'; // Importa el modelo que define la estructura de una ruta (nombre, id, lista de paraderos).
import '../models/bus_stop.dart'; // Importa el modelo que define un paradero individual (nombre, coordenadas, id).

/// Clase de utilidad para proveer datos falsos/iniciales (mock data).
/// Contiene una ruta por defecto y todas las coordenadas geográficas de sus paraderos.
class SampleData {
  // Define un ID estático y único para la ruta principal "Padre Eterno - Familia Guti".
  static const mainRouteId = 'ruta-padre-eterno-familia-guti';

  // Lista constante de cadenas (Strings) con los nombres de todos los paraderos de la ruta, en orden de recorrido.
  static const stopNames = [
    'Padre Eterno',
    'Arco Lomas de Bethel',
    'Prolongación Avenida A',
    'Avenida D',
    'Las Lomas',
    'Cruce',
    'Las Torres',
    'Mercado Ecoplaza',
    'Los Félix',
    'Pasaje 1',
    'Cerro Bolongo',
    'Colegio Magíster Class',
    'Calle 50',
    'Sinchi Roca',
    'Calle 5',
    'Primax Barrio 3',
    'Quebrada de León',
    'Virgen del Carmen',
    'Las Magnolias',
    'Plazuela La Curva',
    'Luis Felipe de Las Casas',
    'Yahuar Huaca',
    'Wiracocha',
    'Policlínico El Porvenir',
    'Inca Roca',
    'San Valentín',
    'Calle 1',
    'Sinchi Roca',
    'San Valentín',
    'Chacón Becerra',
    'El Gran Chaparral',
    'Club del Pueblo',
    'José Faustino Sánchez Carrión',
    'Los Héroes',
    'Comisaría Sánchez Carrión',
    'Gabriel Aguilar',
    'Hermanos Angulo',
    'Pumacahua',
    'César Vallejo',
    'Óvalo Sánchez Carrión',
    'Los Zafiros',
    'Los Diamantes',
    'Federico Villareal',
    'Salazar Bondy',
    'América Sur',
    'Madre de Dios',
    'Guzmán Barrón',
    'Mariano Melgar',
    'Ricardo Palma',
    'José María Eguren',
    'Santa Cruz',
    'Gonzáles Prada',
    'Calcuchímac',
    'Plaza Miguel Grau',
    'Tumán',
    'Costa Rica',
    'Húsares de Junín',
    'Óvalo Larco',
    'Las Gaviotas',
    'Óvalo Papal',
    'Antenor Orrego',
    'Calle 8',
    'Calle 21',
    'Jesús de Nazareth',
    'Mall Plaza Trujillo',
    'Paisajista',
    'Mansiche',
    'Mall Plaza Trujillo',
    'América Oeste',
    'Palmas de Mallorca',
    'Jesús de Nazareth',
    'Calle 21',
    'Calle 8',
    'Jesús de Nazareth',
    'Theran',
    'Antenor Orrego',
    'Alejandría',
    'América Oeste',
    'Óvalo Papal',
    'Las Gaviotas',
    'Óvalo Larco',
    'Húsares de Junín',
    'Costa Rica',
    'Tumán',
    'Plaza Miguel Grau',
    'Calcuchímac',
    'Gonzáles Prada',
    'Santa Cruz',
    'José María Eguren',
    'Ricardo Palma',
    'Mariano Melgar',
    'Guzmán Barrón',
    'Aristóteles',
    'César Vallejo',
    'Salazar Bondy',
    'Federico Villareal',
    'Los Diamantes',
    'Los Zafiros',
    'Pesqueda',
    'Pumacahua',
    'Francisco de Zela',
    'Comisaría Sánchez Carrión',
    'Ramírez de Arellano',
    'Los Ángeles',
    'Hipólito Unanue',
    'Huáscar',
    'Mayta Cápac',
    'Prolongación Avenida Uno',
    'Señor de la Misericordia',
    'Avenida Dos',
    'Calle 27',
    'Avenida C',
    'Calle 19',
    'Las Torres',
    'Acceso a Barrio 5C',
    'Calle 10',
    'Alto Trujillo Barrio 5D',
    'Familia Guti',
  ];

  // Coordenadas aproximadas para dibujar el recorrido en OpenStreetMap.
  // Los nombres y el orden son los paraderos oficiales indicados por el usuario.
  // Se crea una lista inmodificable ('unmodifiable') para proteger los datos iniciales contra alteraciones.
  static final allStops = List<BusStop>.unmodifiable(
    // List.generate itera tantas veces como la cantidad de nombres en la lista 'stopNames' (aprox 126 veces).
    List.generate(stopNames.length, (index) {
      // Por cada nombre, calcula la posición GPS utilizando la interpolación lineal entre "anclas".
      final position = _positionFor(index);
      // Calcula un número de secuencia en formato texto, por ejemplo: "001", "002"... "126".
      final sequence = (index + 1).toString().padLeft(3, '0');
      // Obtiene el nombre real en esta posición de iteración.
      final name = stopNames[index];
      // Construye y retorna el objeto Paradero (BusStop) completo.
      return BusStop(
        id: '$sequence-${_slug(name)}', // Crea un ID único concatenando el número de secuencia y un slug (texto limpio sin espacios).
        name: name, // Asigna el nombre visual.
        latitude: position.latitude, // Asigna la latitud calculada.
        longitude: position.longitude, // Asigna la longitud calculada.
      );
    }),
  );

  // Instancia de la ruta completa consolidando su ID, descripción y la lista inmodificable de paraderos (allStops).
  static final mainRoute = BusRoute(
    id: mainRouteId,
    name: 'Ruta Padre Eterno - Familia Guti',
    description:
        'Recorrido unico desde Padre Eterno hasta Familia Guti con ${stopNames.length} nodos/paraderos.',
    stops: allStops,
  );

  // Lista de todas las rutas de muestra disponibles (actualmente solo una).
  static final routes = [mainRoute];

  /// Interpola y devuelve una coordenada GPS artificial dada la posición de la parada (índice 0 a 125).
  static _GeoPoint _positionFor(int index) {
    // Itera por los puntos "ancla" que definen la forma general de la ruta en el mapa.
    for (
      var anchorIndex = 0;
      anchorIndex < _anchors.length - 1;
      anchorIndex++
    ) {
      final start = _anchors[anchorIndex]; // El ancla de inicio del segmento.
      final end = _anchors[anchorIndex + 1]; // El ancla de fin del segmento.
      
      // Si el índice actual (paradero) cae entre el ancla de inicio y la de fin...
      if (index >= start.index && index <= end.index) {
        // Cuántos paraderos de distancia hay entre estas dos anclas.
        final span = end.index - start.index;
        // Calcula un porcentaje (0.0 a 1.0) indicando en qué parte del segmento recae este paradero.
        final progress = span == 0 ? 0.0 : (index - start.index) / span;
        
        // Retorna un nuevo punto mezclando (interpolando linealmente) la lat y long basada en ese progreso matemático.
        return _GeoPoint(
          start.latitude + ((end.latitude - start.latitude) * progress),
          start.longitude + ((end.longitude - start.longitude) * progress),
        );
      }
    }

    // Si el índice supera todas las anclas por alguna razón, devuelve directamente las coordenadas de la última ancla conocida.
    final last = _anchors.last;
    return _GeoPoint(last.latitude, last.longitude);
  }

  /// Convierte una cadena de texto a formato slug (minúsculas, sin caracteres especiales, espacios cambiados por guiones).
  static String _slug(String value) {
    // Quita espacios de los bordes, pasa todo a minúsculas y sustituye las vocales con tilde por simples vocales.
    final ascii = value
        .trim()
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ñ', 'n');

    // Usa Expresiones Regulares para borrar símbolos no-alfanuméricos cambiándolos por '-' (guion).
    return ascii
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        // Quita los guiones al inicio y al final en caso hayan quedado.
        .replaceAll(RegExp(r'^-|-$'), '');
  }

  // Las Anclas ('Anchors'): Son puntos geográficos duros y reales establecidos manualmente a lo largo del camino.
  // Permiten que '_positionFor()' cree la línea de paraderos siguiendo el trazo de la calle y doblando en las esquinas.
  static const _anchors = [
    _RouteAnchor(0, -8.05944, -79.01556),     // El primer paradero está anclado aquí.
    _RouteAnchor(10, -8.06450, -79.00700),    // En el paradero 10, la calle dobla hacia este punto.
    _RouteAnchor(23, -8.07480, -79.00350),    // En el paradero 23, la calle dobla a esta lat/long.
    _RouteAnchor(39, -8.08880, -79.01080),    // ...
    _RouteAnchor(53, -8.10480, -79.02310),
    _RouteAnchor(64, -8.10250, -79.04806),
    _RouteAnchor(67, -8.10250, -79.04806),
    _RouteAnchor(80, -8.12016, -79.03506),
    _RouteAnchor(92, -8.09150, -79.01600),
    _RouteAnchor(101, -8.08200, -79.00900),
    _RouteAnchor(117, -8.06650, -79.00650),   // El paradero 117 cierra en este último punto ancla.
  ];
}

/// Clase de datos privada que asocia un índice (número de paradero) con una coordenada precisa para funcionar de pivote.
class _RouteAnchor {
  const _RouteAnchor(this.index, this.latitude, this.longitude);

  final int index; // Número en el orden secuencial de paradas (0 al 125).
  final double latitude; // Latitud GPS del quiebre.
  final double longitude; // Longitud GPS del quiebre.
}

/// Una pequeña clase privada muy similar a 'LatLng' o Point para llevar 2 valores simplemente.
class _GeoPoint {
  const _GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}
