import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/bus_route.dart';
import '../models/gps_location.dart';
import '../providers/auth_provider.dart';
import '../providers/route_provider.dart';
import '../providers/tracking_provider.dart';
import '../utils/formatters.dart';
import '../widgets/app_scaffold.dart';

class RealtimeMapScreen extends StatelessWidget {
  const RealtimeMapScreen({super.key, this.routeId});

  static const routeName = '/mapa-tiempo-real';

  final String? routeId;

  static Widget fromSettings(RouteSettings settings) {
    return RealtimeMapScreen(routeId: settings.arguments as String?);
  }

  @override
  Widget build(BuildContext context) {
    final routeProvider = context.watch<RouteProvider>();
    final route = _resolveRoute(routeProvider);
    final tracking = context.watch<TrackingProvider>();

    return AppScaffold(
      title: 'Mapa en Tiempo Real',
      body: route == null
          ? const Center(child: Text('Selecciona una ruta'))
          : Column(
              children: [
                Expanded(child: _RouteMap(route: route)),
                _TrackingPanel(route: route, tracking: tracking),
              ],
            ),
    );
  }

  BusRoute? _resolveRoute(RouteProvider provider) {
    if (routeId == null) {
      return provider.selectedRoute;
    }

    return provider.routes.where((route) => route.id == routeId).firstOrNull;
  }
}

class _RouteMap extends StatelessWidget {
  const _RouteMap({required this.route});

  final BusRoute route;

  @override
  Widget build(BuildContext context) {
    final center = route.stops.isNotEmpty ? route.stops.first.position : const LatLng(-8.1116, -79.0288);
    return StreamBuilder<GpsLocation?>(
      stream: context.read<TrackingProvider>().watchRoute(route.id),
      builder: (context, snapshot) {
        final live = snapshot.data;
        final points = route.stops.map((stop) => stop.position).toList();
        return FlutterMap(
          options: MapOptions(initialCenter: live == null ? center : LatLng(live.latitude, live.longitude), initialZoom: 13),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.ubacion_en_tiempo_real',
            ),
            PolylineLayer(
              polylines: [
                Polyline(points: points, color: Theme.of(context).colorScheme.secondary, strokeWidth: 4),
              ],
            ),
            MarkerLayer(
              markers: [
                ...route.stops.map(
                  (stop) => Marker(
                    point: stop.position,
                    width: 96,
                    height: 48,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on, color: Color(0xFFDC2626), size: 28),
                        Flexible(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                              child: Text(
                                stop.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (live != null)
                  Marker(
                    point: LatLng(live.latitude, live.longitude),
                    width: 58,
                    height: 58,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: const Icon(Icons.directions_bus_filled, color: Colors.white),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _TrackingPanel extends StatelessWidget {
  const _TrackingPanel({required this.route, required this.tracking});

  final BusRoute route;
  final TrackingProvider tracking;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final active = tracking.tracking && tracking.activeRouteId == route.id;
    final latest = tracking.historyItems.where((item) => item.routeId == route.id).firstOrNull;

    return Material(
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(route.name, style: Theme.of(context).textTheme.titleMedium),
                ),
                FilledButton.icon(
                  onPressed: user == null
                      ? null
                      : () {
                          if (active) {
                            context.read<TrackingProvider>().stopTrip();
                          } else {
                            context.read<TrackingProvider>().startTrip(
                                  routeId: route.id,
                                  userId: user.id,
                                );
                          }
                        },
                  icon: Icon(active ? Icons.stop : Icons.play_arrow),
                  label: Text(active ? 'Detener Viaje' : 'Iniciar Viaje'),
                ),
              ],
            ),
            if (latest != null) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  Chip(label: Text('Lat ${Formatters.coordinate(latest.latitude)}')),
                  Chip(label: Text('Lon ${Formatters.coordinate(latest.longitude)}')),
                  Chip(label: Text(Formatters.speed(latest.speed))),
                  Chip(label: Text(Formatters.time(latest.timestamp))),
                ],
              ),
            ],
            if (tracking.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                tracking.errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
