import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/gps_location.dart';

class RealtimeLocationService {
  RealtimeLocationService({required this.firebaseReady});

  final bool firebaseReady;
  final Map<String, Map<String, GpsLocation>> _demoLocationsByRoute = {};
  final Map<String, StreamController<List<GpsLocation>>> _demoControllers = {};
  final Map<String, Map<String, List<GpsLocation>>> _demoHistoryByRoute = {};
  final Map<String, StreamController<Map<String, List<GpsLocation>>>> _demoHistoryControllers = {};

  DatabaseReference? get _locationsRef {
    if (!firebaseReady) {
      return null;
    }

    final app = Firebase.app();
    final databaseUrl = app.options.databaseURL ??
        'https://${app.options.projectId}-default-rtdb.firebaseio.com';
    return FirebaseDatabase.instanceFor(app: app, databaseURL: databaseUrl).ref('ubicaciones');
  }

  DatabaseReference _db() {
    final app = Firebase.app();
    final databaseUrl = app.options.databaseURL ??
        'https://${app.options.projectId}-default-rtdb.firebaseio.com';
    return FirebaseDatabase.instanceFor(app: app, databaseURL: databaseUrl).ref();
  }

  Future<void> updateRouteLocation(GpsLocation location) async {
    if (!firebaseReady) {
      _demoLocationsByRoute.putIfAbsent(location.routeId, () => {});
      _demoLocationsByRoute[location.routeId]![location.userId] = location;
      _emitDemoRoute(location.routeId);
      return;
    }

    await _locationsRef!
        .child(location.routeId)
        .child(location.userId)
        .set(location.toRealtimeMap());
  }

  Stream<List<GpsLocation>> watchRouteLocations(String routeId) {
    if (!firebaseReady) {
      return _controllerFor(routeId).stream;
    }

    return _locationsRef!.child(routeId).onValue.map((event) {
      final value = event.snapshot.value;
      if (value is! Map) {
        return <GpsLocation>[];
      }

      final now = DateTime.now();
      return value.values
          .whereType<Map>()
          .map((item) => GpsLocation.fromRealtimeMap(routeId, Map<String, dynamic>.from(item)))
          .where((location) => now.difference(location.timestamp).inMinutes < 2)
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    });
  }

  Future<void> clearUserLocation({
    required String routeId,
    required String userId,
  }) async {
    if (!firebaseReady) {
      _demoLocationsByRoute[routeId]?.remove(userId);
      _emitDemoRoute(routeId);
      return;
    }

    await _locationsRef!.child(routeId).child(userId).remove();
  }

  Future<void> appendRouteHistory(GpsLocation location) async {
    if (!firebaseReady) {
      _demoHistoryByRoute.putIfAbsent(location.routeId, () => {});
      _demoHistoryByRoute[location.routeId]!.putIfAbsent(location.userId, () => []);
      _demoHistoryByRoute[location.routeId]![location.userId]!.add(location);
      if (_demoHistoryByRoute[location.routeId]![location.userId]!.length > 200) {
        _demoHistoryByRoute[location.routeId]![location.userId]!.removeAt(0);
      }
      _emitDemoRouteHistory(location.routeId);
      return;
    }

    await _db().child('trayectorias').child(location.routeId).child(location.userId).push().set(location.toRealtimeMap());
  }

  Stream<Map<String, List<GpsLocation>>> watchRouteHistory(String routeId) {
    if (!firebaseReady) {
      return _demoHistoryControllers.putIfAbsent(
        routeId,
        () => StreamController<Map<String, List<GpsLocation>>>.broadcast(),
      ).stream;
    }

    return _db().child('trayectorias').child(routeId).onValue.map((event) {
      final value = event.snapshot.value;
      if (value is! Map) return <String, List<GpsLocation>>{};

      final result = <String, List<GpsLocation>>{};
      final now = DateTime.now();

      for (final entry in value.entries) {
        final userId = entry.key.toString();
        final userData = entry.value;
        if (userData is! Map) continue;

        final points = userData.values
            .whereType<Map>()
            .map((item) => GpsLocation.fromRealtimeMap(routeId, Map<String, dynamic>.from(item)))
            .where((loc) => now.difference(loc.timestamp).inMinutes < 30)
            .toList()
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

        if (points.isNotEmpty) {
          result[userId] = points;
        }
      }

      return result;
    });
  }

  Future<void> clearUserHistory({required String routeId, required String userId}) async {
    if (!firebaseReady) {
      _demoHistoryByRoute[routeId]?.remove(userId);
      _emitDemoRouteHistory(routeId);
      return;
    }

    await _db().child('trayectorias').child(routeId).child(userId).remove();
  }

  StreamController<List<GpsLocation>> _controllerFor(String routeId) {
    return _demoControllers.putIfAbsent(
      routeId,
      () => StreamController<List<GpsLocation>>.broadcast(),
    );
  }

  void _emitDemoRoute(String routeId) {
    final now = DateTime.now();
    final locations = (_demoLocationsByRoute[routeId]?.values ?? const <GpsLocation>[])
        .where((location) => now.difference(location.timestamp).inMinutes < 2)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    _controllerFor(routeId).add(locations);
  }

  void _emitDemoRouteHistory(String routeId) {
    final now = DateTime.now();
    final historyData = <String, List<GpsLocation>>{};
    final users = _demoHistoryByRoute[routeId];
    if (users == null) {
      _demoHistoryControllers[routeId]?.add(historyData);
      return;
    }

    for (final entry in users.entries) {
      final points = entry.value
          .where((loc) => now.difference(loc.timestamp).inMinutes < 30)
          .toList()
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
      if (points.isNotEmpty) {
        historyData[entry.key] = points;
      }
    }

    _demoHistoryControllers[routeId]?.add(historyData);
  }

  void dispose() {
    for (final controller in _demoControllers.values) {
      controller.close();
    }
    for (final controller in _demoHistoryControllers.values) {
      controller.close();
    }
  }
}
