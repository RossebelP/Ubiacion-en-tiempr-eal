import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/tracking_provider.dart';
import '../utils/formatters.dart';
import '../widgets/app_scaffold.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static const routeName = '/historial';

  @override
  Widget build(BuildContext context) {
    final tracking = context.watch<TrackingProvider>();
    final items = tracking.historyItems;
    return AppScaffold(
      title: 'Historial de Viajes',
      actions: [
        IconButton(
          tooltip: 'Limpiar',
          onPressed: items.isEmpty ? null : context.read<TrackingProvider>().clearHistory,
          icon: const Icon(Icons.delete_outline),
        ),
      ],
      body: items.isEmpty
          ? const Center(child: Text('Todavia no hay ubicaciones enviadas'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final location = items[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.gps_fixed),
                    title: Text('${Formatters.coordinate(location.latitude)}, ${Formatters.coordinate(location.longitude)}'),
                    subtitle: Text('${Formatters.speed(location.speed)} - ${Formatters.time(location.timestamp)}'),
                    trailing: Text(location.routeId),
                  ),
                );
              },
            ),
    );
  }
}
