import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bus_route.dart';
import '../models/bus_stop.dart';
import '../providers/route_provider.dart';
import '../widgets/app_scaffold.dart';
import 'realtime_map_screen.dart';

class RouteDetailScreen extends StatefulWidget {
  const RouteDetailScreen({super.key, this.routeId});

  static const routeName = '/detalle-ruta';

  final String? routeId;

  static Widget fromSettings(RouteSettings settings) {
    return RouteDetailScreen(routeId: settings.arguments as String?);
  }

  @override
  State<RouteDetailScreen> createState() => _RouteDetailScreenState();
}

class _RouteDetailScreenState extends State<RouteDetailScreen> {
  bool _synced = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RouteProvider>();
    final route = _resolveRoute(provider);

    if (!_synced && route != null && provider.selectedRoute?.id != route.id) {
      _synced = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<RouteProvider>().selectRoute(route);
        }
      });
    }

    return AppScaffold(
      title: 'Detalle de Ruta',
      actions: [
        IconButton(
          tooltip: 'Anterior',
          onPressed: route == null ? null : provider.selectPreviousStop,
          icon: const Icon(Icons.arrow_back),
        ),
        IconButton(
          tooltip: 'Siguiente',
          onPressed: route == null ? null : provider.selectNextStop,
          icon: const Icon(Icons.arrow_forward),
        ),
      ],
      body: route == null
          ? const Center(child: Text('No hay ruta seleccionada'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(route.name, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(route.description),
                const SizedBox(height: 16),
                _StopNavigator(selectedStop: provider.selectedStop),
                const SizedBox(height: 16),
                Text('Paraderos', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ...route.stops.map((stop) => _StopTile(stop: stop, selected: stop == provider.selectedStop)),
                const SizedBox(height: 16),
                Text('Recorrido circular', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: provider
                      .routeCircuit()
                      .map((stop) => Chip(label: Text(stop.name), avatar: const Icon(Icons.sync, size: 16)))
                      .toList(),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    RealtimeMapScreen.routeName,
                    arguments: route.id,
                  ),
                  icon: const Icon(Icons.map),
                  label: const Text('Abrir mapa en tiempo real'),
                ),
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

class _StopNavigator extends StatelessWidget {
  const _StopNavigator({required this.selectedStop});

  final BusStop? selectedStop;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.transfer_within_a_station, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Paradero actual', style: Theme.of(context).textTheme.labelLarge),
                  Text(selectedStop?.name ?? 'Sin seleccion'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StopTile extends StatelessWidget {
  const _StopTile({required this.stop, required this.selected});

  final BusStop stop;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: selected ? Theme.of(context).colorScheme.primary.withAlpha(16) : null,
      child: ListTile(
        leading: Icon(selected ? Icons.radio_button_checked : Icons.circle_outlined),
        title: Text(stop.name),
        subtitle: Text('${stop.latitude.toStringAsFixed(5)}, ${stop.longitude.toStringAsFixed(5)}'),
      ),
    );
  }
}
