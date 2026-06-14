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
import 'package:flutter_map_animations/flutter_map_animations.dart';

class RealtimeMapScreen extends StatefulWidget {
  const RealtimeMapScreen({super.key, this.routeId});

  static const routeName = '/mapa-tiempo-real';

  final String? routeId;

  static Widget fromSettings(RouteSettings settings) {
    return RealtimeMapScreen(routeId: settings.arguments as String?);
  }

  @override
  State<RealtimeMapScreen> createState() => _RealtimeMapScreenState();
}

class _RealtimeMapScreenState extends State<RealtimeMapScreen> with WidgetsBindingObserver, TickerProviderStateMixin {
  late final _animatedMapController = AnimatedMapController(vsync: this);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _animatedMapController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      if (mounted) {
        context.read<TrackingProvider>().stopTrip();
      }
    }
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
                Expanded(child: _RouteMap(route: route, animatedMapController: _animatedMapController)),
                _TrackingPanel(route: route, tracking: tracking),
              ],
            ),
    );
  }

  BusRoute? _resolveRoute(RouteProvider provider) {
    if (widget.routeId == null) {
      return provider.selectedRoute;
    }

    return provider.routes.where((route) => route.id == widget.routeId).firstOrNull;
  }
}

class _RouteMap extends StatelessWidget {
  const _RouteMap({required this.route, required this.animatedMapController});

  final BusRoute route;
  final AnimatedMapController animatedMapController;

  @override
  Widget build(BuildContext context) {
    final center = route.stops.isNotEmpty ? route.stops.first.position : const LatLng(-8.1116, -79.0288);
    final currentUserId = context.watch<AuthProvider>().currentUser?.id;
    final tracking = context.read<TrackingProvider>();
    return StreamBuilder<List<GpsLocation>>(
      stream: tracking.watchRoute(route.id),
      builder: (context, snapshot) {
        final liveLocations = snapshot.data ?? const <GpsLocation>[];
        final ownLocation = liveLocations.where((location) => location.userId == currentUserId).firstOrNull;
        final focus = ownLocation ?? liveLocations.firstOrNull;
        final points = route.stops.map((stop) => stop.position).toList();
        return FlutterMap(
          mapController: animatedMapController.mapController,
          options: MapOptions(
            initialCenter: focus == null ? center : LatLng(focus.latitude, focus.longitude),
            initialZoom: 13,
          ),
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
            StreamBuilder<Map<String, List<GpsLocation>>>(
              stream: tracking.watchRouteHistory(route.id),
              builder: (context, historySnapshot) {
                final historyData = historySnapshot.data ?? <String, List<GpsLocation>>{};
                final historyPolylines = <Polyline>[];
                for (final entry in historyData.entries) {
                  final pathPoints = entry.value.map((loc) => LatLng(loc.latitude, loc.longitude)).toList();
                  if (pathPoints.length >= 2) {
                    historyPolylines.add(
                      Polyline(
                        points: pathPoints,
                        color: Colors.blue,
                        strokeWidth: 4,
                      ),
                    );
                  }
                }
                return PolylineLayer(polylines: historyPolylines);
              },
            ),
            AnimatedMarkerLayer(
              markers: [
                ...route.stops.map(
                  (stop) => AnimatedMarker(
                    point: stop.position,
                    width: 96,
                    height: 48,
                    builder: (context, animation) => Column(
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
                ...liveLocations.map(
                  (live) {
                    final isMe = live.userId == currentUserId;
                    final isDisconnected = DateTime.now().difference(live.timestamp).inSeconds > 15;
                    
                    return AnimatedMarker(
                      point: LatLng(live.latitude, live.longitude),
                      width: 120,
                      height: 80,
                      builder: (context, animation) => Opacity(
                        opacity: isDisconnected ? 0.6 : 1.0,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: isDisconnected 
                                    ? Colors.grey 
                                    : (isMe ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.secondary),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Icon(
                                  isDisconnected ? Icons.wifi_off : Icons.directions_bus_filled, 
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: isDisconnected ? Colors.grey : const Color(0xFFE2E8F0)),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                child: Column(
                                  children: [
                                    Text(
                                      isMe ? 'Tu viaje' : live.userName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      Formatters.time(live.timestamp),
                                      style: TextStyle(fontSize: 9, color: Colors.grey[700]),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            if (liveLocations.isEmpty)
              MarkerLayer(
                markers: [
                  Marker(
                    point: center,
                    width: 180,
                    height: 42,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          'Sin pasajeros activos',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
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
                                  userName: user.name,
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
            StreamBuilder<List<GpsLocation>>(
              stream: context.read<TrackingProvider>().watchRoute(route.id),
              builder: (context, snapshot) {
                final activeCount = snapshot.data?.length ?? 0;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Chip(
                    avatar: const Icon(Icons.people_alt_outlined, size: 18),
                    label: Text('$activeCount pasajeros activos en esta ruta'),
                  ),
                );
              },
            ),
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
