import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/sample_data.dart';
import '../models/bus_route.dart';
import '../models/bus_stop.dart';

class RouteRepository {
  RouteRepository({
    required this.firebaseReady,
  });

  final bool
  firebaseReady;

  CollectionReference<
    Map<
      String,
      dynamic
    >
  >
  get _routes => FirebaseFirestore.instance.collection(
    'rutas',
  );

  CollectionReference<
    Map<
      String,
      dynamic
    >
  >
  get _stops => FirebaseFirestore.instance.collection(
    'paraderos',
  );

  Future<
    List<
      BusRoute
    >
  >
  loadRoutes() async {
    // Sin Firebase: usar datos locales
    if (!firebaseReady) {
      return SampleData.routes;
    }

    try {
      // 1. Cargar paraderos y rutas actuales de Firestore
      final stopsSnap = await _stops.get();
      final routesSnap = await _routes.get();

      // 2. Comparar IDs con los del código para detectar si está desactualizado
      final firestoreIds = routesSnap.docs
          .map(
            (
              d,
            ) => d.id,
          )
          .toSet();
      final localIds = SampleData.routes
          .map(
            (
              r,
            ) => r.id,
          )
          .toSet();
      final needsSync =
          firestoreIds !=
              localIds ||
          stopsSnap.docs.isEmpty;

      if (needsSync) {
        await seedSampleData();
        // Leer los datos recién sincronizados
        return await _readFromFirestore();
      }

      return _buildRoutes(
        routesSnap.docs,
        _stopsMap(
          stopsSnap.docs,
        ),
      );
    } catch (
      _
    ) {
      // Fallback a datos locales si algo falla
      return SampleData.routes;
    }
  }

  Future<
    List<
      BusRoute
    >
  >
  _readFromFirestore() async {
    final stopsSnap =
        await _stops.get();
    final routesSnap = await _routes
        .orderBy(
          'nombre',
        )
        .get();
    return _buildRoutes(
      routesSnap.docs,
      _stopsMap(
        stopsSnap.docs,
      ),
    );
  }

  Map<
    String,
    BusStop
  >
  _stopsMap(
    List<
      QueryDocumentSnapshot<
        Map<
          String,
          dynamic
        >
      >
    >
    docs,
  ) {
    return {
      for (final doc
          in docs)
        doc.id: BusStop.fromMap(
          doc.id,
          doc.data(),
        ),
    };
  }

  List<
    BusRoute
  >
  _buildRoutes(
    List<
      QueryDocumentSnapshot<
        Map<
          String,
          dynamic
        >
      >
    >
    docs,
    Map<
      String,
      BusStop
    >
    stopsById,
  ) {
    final result =
        <
          BusRoute
        >[];
    for (final doc
        in docs) {
      final data = doc.data();
      final stopIds =
          (data['paraderos']
                  as List<
                    dynamic
                  >?)
              ?.map(
                (
                  e,
                ) => e.toString(),
              )
              .toList() ??
          [];
      final stops = stopIds
          .map(
            (
              id,
            ) => stopsById[id],
          )
          .whereType<
            BusStop
          >()
          .toList();
      result.add(
        BusRoute.fromMap(
          doc.id,
          data,
          stops,
        ),
      );
    }
    return result;
  }

  Future<
    void
  >
  seedSampleData() async {
    if (!firebaseReady) {
      return;
    }

    final batch =
        FirebaseFirestore.instance.batch();

    // Borrar rutas y paraderos viejos
    final existingRoutes =
        await _routes.get();
    for (final doc
        in existingRoutes.docs) {
      batch.delete(
        doc.reference,
      );
    }

    final existingStops =
        await _stops.get();
    for (final doc
        in existingStops.docs) {
      batch.delete(
        doc.reference,
      );
    }

    // Subir paraderos nuevos
    for (final stop
        in SampleData.allStops) {
      batch.set(
        _stops.doc(
          stop.id,
        ),
        stop.toMap(),
      );
    }

    // Subir rutas nuevas
    for (final route
        in SampleData.routes) {
      batch.set(
        _routes.doc(
          route.id,
        ),
        route.toMap(),
      );
    }

    await batch.commit();
  }
}
