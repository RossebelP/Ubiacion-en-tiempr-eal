import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/route_provider.dart';
import '../providers/settings_provider.dart';
import '../services/firebase_bootstrap.dart';
import '../widgets/app_scaffold.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const routeName = '/configuracion';

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final firebase = context.watch<FirebaseBootstrapResult>();
    final routes = context.watch<RouteProvider>();

    return AppScaffold(
      title: 'Configuracion',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: settings.shareOnlyWhenTraveling,
                  onChanged: context.read<SettingsProvider>().setShareOnlyWhenTraveling,
                  secondary: const Icon(Icons.trip_origin),
                  title: const Text('Compartir solo durante viaje'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: settings.showAlternativePaths,
                  onChanged: context.read<SettingsProvider>().setShowAlternativePaths,
                  secondary: const Icon(Icons.alt_route),
                  title: const Text('Mostrar caminos alternativos'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: settings.darkMap,
                  onChanged: context.read<SettingsProvider>().setDarkMap,
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Mapa oscuro'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Datos Firebase', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(firebase.message),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: firebase.initialized && !routes.loading
                        ? () async {
                            final messenger = ScaffoldMessenger.of(context);
                            await context.read<RouteProvider>().seedFirebaseData();
                            messenger.showSnackBar(
                              const SnackBar(content: Text('Rutas y paraderos guardados')),
                            );
                          }
                        : null,
                    icon: routes.loading
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.cloud_upload),
                    label: const Text('Crear colecciones base'),
                  ),
                ],
              ),
            ),
          ),
          if (routes.errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(routes.errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ],
      ),
    );
  }
}
