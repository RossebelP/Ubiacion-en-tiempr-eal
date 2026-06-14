import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/route_provider.dart';
import '../providers/tracking_provider.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/firebase_status_banner.dart';
import '../widgets/info_tile.dart';
import 'graph_screen.dart';
import 'history_screen.dart';
import 'realtime_map_screen.dart';
import 'stop_search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const routeName = '/inicio';

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final routes = context.watch<RouteProvider>();
    final tracking = context.watch<TrackingProvider>();

    return AppScaffold(
      title: 'Inicio',
      body: RefreshIndicator(
        onRefresh: () => context.read<RouteProvider>().loadRoutes(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const FirebaseStatusBanner(),
            const SizedBox(height: 16),
            Text(
              'Hola, ${auth.currentUser?.name ?? 'pasajero'}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            InfoTile(
              icon: Icons.route,
              title: 'Mi Ruta',
              value: '1',
              onTap: () {
                if (routes.routes.isNotEmpty) {
                  Navigator.pushNamed(
                    context,
                    RealtimeMapScreen.routeName,
                    arguments: routes.routes.first.id,
                  );
                }
              },
            ),
            const SizedBox(height: 10),
            InfoTile(
              icon: Icons.pin_drop,
              title: 'Paraderos',
              value: '${routes.allStops.length}',
              color: Theme.of(context).colorScheme.secondary,
              onTap: () => Navigator.pushNamed(context, StopSearchScreen.routeName),
            ),
            const SizedBox(height: 10),
            InfoTile(
              icon: Icons.history,
              title: 'Ubicaciones enviadas',
              value: '${tracking.history.length}',
              color: Theme.of(context).colorScheme.tertiary,
              onTap: () => Navigator.pushNamed(context, HistoryScreen.routeName),
            ),
            const SizedBox(height: 10),
            InfoTile(
              icon: Icons.hub,
              title: 'Grafo de conexiones',
              value: '${routes.stopGraph.aristas().length} aristas',
              color: const Color(0xFF7C3AED),
              onTap: () => Navigator.pushNamed(context, GraphScreen.routeName),
            ),
          ],
        ),
      ),
    );
  }
}
