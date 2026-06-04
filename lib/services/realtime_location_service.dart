import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/gps_location.dart';

class RealtimeLocationService {
  RealtimeLocationService({required this.firebaseReady});

  final bool firebaseReady;
  final Map<String, StreamController<GpsLocation?>> _demoControllers = {};

  DatabaseReference? get _locationsRef {
    if (!firebaseReady) {
      return null;
    }

    final app = Firebase.app();
    final databaseUrl = app.options.databaseURL ??
        'https://${app.options.projectId}-default-rtdb.firebaseio.com';
    return FirebaseDatabase.instanceFor(app: app, databaseURL: databaseUrl).ref('ubicaciones');
  }

  Future<void> updateRouteLocation(GpsLocation location) async {
    if (!firebaseReady) {
      _controllerFor(location.routeId).add(location);
      return;
    }

    await _locationsRef!.child(location.routeId).set(location.toRealtimeMap());
  }

  Stream<GpsLocation?> watchRouteLocation(String routeId) {
    if (!firebaseReady) {
      return _controllerFor(routeId).stream;
    }

    return _locationsRef!.child(routeId).onValue.map((event) {
      final value = event.snapshot.value;
      if (value is! Map) {
        return null;
      }

      return GpsLocation.fromRealtimeMap(
        routeId,
        Map<String, dynamic>.from(value),
      );
    });
  }

  Future<void> clearRoute(String routeId) async {
    if (!firebaseReady) {
      _controllerFor(routeId).add(null);
      return;
    }

    await _locationsRef!.child(routeId).remove();
  }

  StreamController<GpsLocation?> _controllerFor(String routeId) {
    return _demoControllers.putIfAbsent(
      routeId,
      () => StreamController<GpsLocation?>.broadcast(),
    );
  }

  void dispose() {
    for (final controller in _demoControllers.values) {
      controller.close();
    }
  }
}
