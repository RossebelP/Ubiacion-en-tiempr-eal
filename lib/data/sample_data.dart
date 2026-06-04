import '../models/bus_route.dart';
import '../models/bus_stop.dart';

class SampleData {
  static const altoTrujillo = BusStop(
    id: 'alto-trujillo',
    name: 'Alto Trujillo',
    latitude: -8.0734,
    longitude: -79.0052,
  );

  static const losAlamos = BusStop(
    id: 'los-alamos',
    name: 'Los Alamos',
    latitude: -8.0945,
    longitude: -79.0168,
  );

  static const jardinBotanico = BusStop(
    id: 'jardin-botanico',
    name: 'Jardin Botanico',
    latitude: -8.1149,
    longitude: -79.0317,
  );

  static const centro = BusStop(
    id: 'centro-trujillo',
    name: 'Centro de Trujillo',
    latitude: -8.1116,
    longitude: -79.0288,
  );

  static const ovaloGrau = BusStop(
    id: 'ovalo-grau',
    name: 'Ovalo Grau',
    latitude: -8.1245,
    longitude: -79.0343,
  );

  static const mallPlaza = BusStop(
    id: 'mall-plaza',
    name: 'Mall Plaza',
    latitude: -8.1286,
    longitude: -79.0425,
  );

  static const universidadNacional = BusStop(
    id: 'universidad-nacional',
    name: 'Universidad Nacional',
    latitude: -8.1142,
    longitude: -79.0384,
  );

  static const laEsperanza = BusStop(
    id: 'la-esperanza',
    name: 'La Esperanza',
    latitude: -8.0839,
    longitude: -79.0472,
  );

  static const allStops = [
    altoTrujillo,
    losAlamos,
    jardinBotanico,
    centro,
    ovaloGrau,
    mallPlaza,
    universidadNacional,
    laEsperanza,
  ];

  static const routes = [
    BusRoute(
      id: 'ruta-c2',
      name: 'Ruta C2',
      description: 'Alto Trujillo hacia el Centro por Los Alamos y Jardin Botanico.',
      stops: [altoTrujillo, losAlamos, jardinBotanico, centro],
    ),
    BusRoute(
      id: 'ruta-a',
      name: 'Ruta A',
      description: 'Conecta La Esperanza con Centro, Ovalo Grau y Mall Plaza.',
      stops: [laEsperanza, universidadNacional, centro, ovaloGrau, mallPlaza],
    ),
    BusRoute(
      id: 'ruta-b',
      name: 'Ruta B',
      description: 'Recorrido circular entre Alto Trujillo, Centro y Universidad.',
      stops: [altoTrujillo, centro, universidadNacional, laEsperanza],
    ),
  ];
}
