import 'package:flutter/foundation.dart';

import '../data_structures/binary_search_tree/binary_search_tree.dart';
import '../data_structures/circular_linked_list/circular_linked_list.dart';
import '../data_structures/doubly_circular_linked_list/doubly_circular_linked_list.dart';
import '../data_structures/doubly_linked_list/doubly_linked_list.dart';
import '../data_structures/graph/graph.dart';
import '../models/bus_route.dart';
import '../models/bus_stop.dart';
import '../repositories/route_repository.dart';

class RouteProvider extends ChangeNotifier {
  RouteProvider(this._repository);

  final RouteRepository _repository;

  final routeNavigator = DoublyCircularLinkedList<BusRoute>();
  final routeStops = DoublyLinkedList<BusStop>();
  final circularRoute = CircularLinkedList<BusStop>();
  final stopTree = BinarySearchTree<BusStop>((first, second) => first.compareTo(second));
  final stopGraph = Graph<BusStop>();

  List<BusRoute> routes = [];
  BusRoute? selectedRoute;
  BusStop? selectedStop;
  bool loading = false;
  String? errorMessage;

  List<BusStop> get allStops {
    final stops = <String, BusStop>{};
    for (final route in routes) {
      for (final stop in route.stops) {
        stops[stop.id] = stop;
      }
    }
    return stops.values.toList()..sort((a, b) => a.compareTo(b));
  }

  Future<void> loadRoutes() async {
    loading = true;
    errorMessage = null;
    notifyListeners();

    try {
      routes = await _repository.loadRoutes();
      _rebuildGlobalStructures();
      if (routes.isNotEmpty) {
        selectRoute(routes.first, notify: false);
      }
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> seedFirebaseData() async {
    loading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _repository.seedSampleData();
      routes = await _repository.loadRoutes();
      _rebuildGlobalStructures();
      if (routes.isNotEmpty) {
        selectRoute(routes.first, notify: false);
      }
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void selectRoute(BusRoute route, {bool notify = true}) {
    selectedRoute = route;
    selectedStop = route.stops.isEmpty ? null : route.stops.first;
    _rebuildRouteStructures(route);
    if (notify) {
      notifyListeners();
    }
  }

  void selectNextRoute() {
    final current = selectedRoute;
    if (current == null) {
      return;
    }

    final next = routeNavigator.rutaSiguiente(current);
    if (next != null) {
      selectRoute(next);
    }
  }

  void selectPreviousRoute() {
    final current = selectedRoute;
    if (current == null) {
      return;
    }

    final previous = routeNavigator.rutaAnterior(current);
    if (previous != null) {
      selectRoute(previous);
    }
  }

  void selectNextStop() {
    final current = selectedStop;
    if (current == null) {
      return;
    }

    selectedStop = routeStops.obtenerSiguiente(current) ?? circularRoute.siguienteDe(current);
    notifyListeners();
  }

  void selectPreviousStop() {
    final current = selectedStop;
    if (current == null) {
      return;
    }

    selectedStop = routeStops.obtenerAnterior(current) ?? selectedRoute?.stops.last;
    notifyListeners();
  }

  BusStop? searchStop(String query) {
    if (query.trim().isEmpty) {
      return null;
    }

    return stopTree.buscar(BusStop.search(query));
  }

  List<BusStop> routeCircuit({int loops = 2}) {
    return circularRoute.recorrer(vueltas: loops);
  }

  List<BusStop> shortestPath(BusStop start, BusStop end) {
    return stopGraph.caminoMasCorto(start, end);
  }

  void _rebuildGlobalStructures() {
    routeNavigator.limpiar();
    stopTree.limpiar();
    stopGraph.limpiar();

    for (final route in routes) {
      routeNavigator.insertar(route);
      for (final stop in route.stops) {
        stopTree.insertar(stop);
        stopGraph.agregarNodo(stop);
      }

      for (var index = 0; index < route.stops.length - 1; index++) {
        final from = route.stops[index];
        final to = route.stops[index + 1];
        stopGraph.agregarArista(from, to, weight: _roughDistance(from, to));
      }
    }
  }

  void _rebuildRouteStructures(BusRoute route) {
    routeStops.limpiar();
    circularRoute.limpiar();

    for (final stop in route.stops) {
      routeStops.insertar(stop);
      circularRoute.insertar(stop);
    }
  }

  double _roughDistance(BusStop from, BusStop to) {
    final lat = from.latitude - to.latitude;
    final lon = from.longitude - to.longitude;
    return (lat * lat + lon * lon).abs();
  }
}
