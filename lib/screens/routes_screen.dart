import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bus_route.dart';
import '../providers/route_provider.dart';
import '../widgets/app_scaffold.dart';
import 'realtime_map_screen.dart';
import 'route_detail_screen.dart';

class RoutesScreen extends StatelessWidget {
  const RoutesScreen({super.key});

  static const routeName = '/rutas';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RouteProvider>();
    final selected = provider.selectedRoute;

    return AppScaffold(
      title: 'Lista de Rutas',
      actions: [
        IconButton(
          tooltip: 'Anterior',
          onPressed: provider.routes.isEmpty ? null : provider.selectPreviousRoute,
          icon: const Icon(Icons.chevron_left),
        ),
        IconButton(
          tooltip: 'Siguiente',
          onPressed: provider.routes.isEmpty ? null : provider.selectNextRoute,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => context.read<RouteProvider>().loadRoutes(),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: provider.routes.length + (selected == null ? 0 : 1),
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  if (selected != null && index == 0) {
                    return _SelectedRouteHeader(route: selected);
                  }

                  final route = provider.routes[index - (selected == null ? 0 : 1)];
                  return _RouteCard(route: route);
                },
              ),
            ),
    );
  }
}

class _SelectedRouteHeader extends StatelessWidget {
  const _SelectedRouteHeader({required this.route});

  final BusRoute route;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primary.withAlpha(18),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.sync, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ruta seleccionada', style: Theme.of(context).textTheme.labelLarge),
                  Text(route.name, style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteCard extends StatelessWidget {
  const _RouteCard({required this.route});

  final BusRoute route;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.secondary.withAlpha(28),
                  foregroundColor: Theme.of(context).colorScheme.secondary,
                  child: const Icon(Icons.route),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(route.name, style: Theme.of(context).textTheme.titleMedium),
                      Text('${route.stops.length} paraderos'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(route.description),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    context.read<RouteProvider>().selectRoute(route);
                    Navigator.pushNamed(
                      context,
                      RouteDetailScreen.routeName,
                      arguments: route.id,
                    );
                  },
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Detalle'),
                ),
                FilledButton.icon(
                  onPressed: () {
                    context.read<RouteProvider>().selectRoute(route);
                    Navigator.pushNamed(
                      context,
                      RealtimeMapScreen.routeName,
                      arguments: route.id,
                    );
                  },
                  icon: const Icon(Icons.map),
                  label: const Text('Mapa'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
