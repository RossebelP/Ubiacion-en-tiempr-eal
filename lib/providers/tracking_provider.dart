import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data_structures/simple_linked_list/simple_linked_list.dart';
import '../models/gps_location.dart';
import '../services/location_service.dart';
import '../services/realtime_location_service.dart';

class TrackingProvider extends ChangeNotifier {
  TrackingProvider({
    required LocationService locationService,
    required RealtimeLocationService realtimeService,
  })  : _locationService = locationService,
        _realtimeService = realtimeService;

  final LocationService _locationService;
  final RealtimeLocationService _realtimeService;
  final history = SimpleLinkedList<GpsLocation>();
  final _random = Random();

  Timer? _timer;
  bool tracking = false;
  String? activeRouteId;
  String? errorMessage;

  List<GpsLocation> get historyItems => history.mostrar().reversed.toList();

  Future<void> startTrip({
    required String routeId,
    required String userId,
  }) async {
    activeRouteId = routeId;
    tracking = true;
    errorMessage = null;
    notifyListeners();

    await _sendLocation(routeId: routeId, userId: userId);
    _timer?.cancel();
    _timer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _sendLocation(routeId: routeId, userId: userId),
    );
  }

  Future<void> stopTrip() async {
    _timer?.cancel();
    _timer = null;
    final routeId = activeRouteId;
    tracking = false;
    activeRouteId = null;
    notifyListeners();

    if (routeId != null) {
      await _realtimeService.clearRoute(routeId);
    }
  }

  Stream<GpsLocation?> watchRoute(String routeId) {
    return _realtimeService.watchRouteLocation(routeId);
  }

  void clearHistory() {
    history.limpiar();
    notifyListeners();
  }

  Future<void> _sendLocation({
    required String routeId,
    required String userId,
  }) async {
    try {
      final position = await _locationService.getCurrentPosition();
      final location = GpsLocation(
        routeId: routeId,
        userId: userId,
        latitude: position.latitude,
        longitude: position.longitude,
        speed: position.speed.isFinite ? position.speed : 0,
        timestamp: DateTime.now(),
      );
      await _save(location);
    } catch (error) {
      errorMessage = error.toString();
      final location = _fallbackLocation(routeId: routeId, userId: userId);
      await _save(location);
    }
  }

  Future<void> _save(GpsLocation location) async {
    history.insertar(location);
    await _realtimeService.updateRouteLocation(location);
    notifyListeners();
  }

  GpsLocation _fallbackLocation({
    required String routeId,
    required String userId,
  }) {
    final offset = (_random.nextDouble() - 0.5) / 700;
    return GpsLocation(
      routeId: routeId,
      userId: userId,
      latitude: -8.1116 + offset,
      longitude: -79.0288 + offset,
      speed: 8 + _random.nextDouble() * 6,
      timestamp: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
