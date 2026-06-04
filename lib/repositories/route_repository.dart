import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/sample_data.dart';
import '../models/bus_route.dart';
import '../models/bus_stop.dart';

class RouteRepository {
  RouteRepository({required this.firebaseReady});

  final bool firebaseReady;

  CollectionReference<Map<String, dynamic>> get _routes =>
      FirebaseFirestore.instance.collection('rutas');

  CollectionReference<Map<String, dynamic>> get _stops =>
      FirebaseFirestore.instance.collection('paraderos');

  Future<List<BusRoute>> loadRoutes() async {
    if (!firebaseReady) {
      return SampleData.routes;
    }

    final stopSnapshots = await _stops.get();
    final stopsById = {
      for (final doc in stopSnapshots.docs) doc.id: BusStop.fromMap(doc.id, doc.data()),
    };

    final routeSnapshots = await _routes.get();
    if (routeSnapshots.docs.isEmpty || stopsById.isEmpty) {
      return SampleData.routes;
    }

    return routeSnapshots.docs.map((doc) {
      final data = doc.data();
      final stopIds = (data['paraderos'] as List<dynamic>? ?? []).cast<String>();
      final routeStops = stopIds.map((id) => stopsById[id]).whereType<BusStop>().toList();
      return BusRoute.fromMap(doc.id, data, routeStops);
    }).where((route) => route.stops.isNotEmpty).toList();
  }

  Future<void> seedSampleData() async {
    if (!firebaseReady) {
      return;
    }

    final batch = FirebaseFirestore.instance.batch();
    for (final stop in SampleData.allStops) {
      batch.set(_stops.doc(stop.id), stop.toMap(), SetOptions(merge: true));
    }

    for (final route in SampleData.routes) {
      batch.set(_routes.doc(route.id), route.toMap(), SetOptions(merge: true));
    }

    await batch.commit();
  }
}
