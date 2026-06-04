import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:provider/provider.dart';

import '../data_structures/graph/graph.dart';
import '../models/bus_stop.dart';
import '../providers/route_provider.dart';
import '../widgets/app_scaffold.dart';

class GraphScreen extends StatefulWidget {
  const GraphScreen({super.key});

  static const routeName = '/grafo-conexiones';

  @override
  State<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends State<GraphScreen> {
  BusStop? _start;
  BusStop? _end;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RouteProvider>();
    final stops = provider.allStops;
    if (stops.isNotEmpty) {
      _start ??= stops.first;
      _end ??= stops.length > 1 ? stops.last : stops.first;
    }

    final shortestPath = _start != null && _end != null ? provider.shortestPath(_start!, _end!) : <BusStop>[];
    final bfs = _start != null ? provider.stopGraph.bfs(_start!) : <BusStop>[];
    final dfs = _start != null ? provider.stopGraph.dfs(_start!) : <BusStop>[];

    return AppScaffold(
      title: 'Grafo de Conexiones',
      body: stops.isEmpty
          ? const Center(child: Text('No hay paraderos cargados'))
          : Column(
              children: [
                Expanded(
                  child: _GraphMap(
                    stops: stops,
                    edges: provider.stopGraph.aristas(),
                    shortestPath: shortestPath,
                  ),
                ),
                Material(
                  elevation: 8,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _StopDropdown(
                                label: 'Origen',
                                value: _start,
                                stops: stops,
                                onChanged: (value) => setState(() => _start = value),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StopDropdown(
                                label: 'Destino',
                                value: _end,
                                stops: stops,
                                onChanged: (value) => setState(() => _end = value),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _PathChips(title: 'Camino corto', stops: shortestPath),
                        _PathChips(title: 'BFS', stops: bfs),
                        _PathChips(title: 'DFS', stops: dfs),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _GraphMap extends StatelessWidget {
  const _GraphMap({
    required this.stops,
    required this.edges,
    required this.shortestPath,
  });

  final List<BusStop> stops;
  final List<GraphEdge<BusStop>> edges;
  final List<BusStop> shortestPath;

  @override
  Widget build(BuildContext context) {
    final center = stops.first.position;
    final highlightedEdges = <String>{};
    for (var index = 0; index < shortestPath.length - 1; index++) {
      highlightedEdges.add(_edgeKey(shortestPath[index], shortestPath[index + 1]));
    }

    return FlutterMap(
      options: MapOptions(initialCenter: center, initialZoom: 13),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.ubacion_en_tiempo_real',
        ),
        PolylineLayer(
          polylines: [
            for (final edge in edges)
              Polyline(
                points: [edge.from.position, edge.to.position],
                color: highlightedEdges.contains(_edgeKey(edge.from, edge.to))
                    ? Theme.of(context).colorScheme.tertiary
                    : Theme.of(context).colorScheme.secondary,
                strokeWidth: highlightedEdges.contains(_edgeKey(edge.from, edge.to)) ? 6 : 3,
              ),
          ],
        ),
        MarkerLayer(
          markers: [
            for (final stop in stops)
              Marker(
                point: stop.position,
                width: 108,
                height: 52,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, color: Theme.of(context).colorScheme.primary, size: 18),
                    Flexible(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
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
          ],
        ),
      ],
    );
  }

  String _edgeKey(BusStop a, BusStop b) {
    final ids = [a.id, b.id]..sort();
    return ids.join('-');
  }
}

class _StopDropdown extends StatelessWidget {
  const _StopDropdown({
    required this.label,
    required this.value,
    required this.stops,
    required this.onChanged,
  });

  final String label;
  final BusStop? value;
  final List<BusStop> stops;
  final ValueChanged<BusStop?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<BusStop>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: stops
          .map(
            (stop) => DropdownMenuItem(
              value: stop,
              child: Text(stop.name, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }
}

class _PathChips extends StatelessWidget {
  const _PathChips({required this.title, required this.stops});

  final String title;
  final List<BusStop> stops;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            Text(title, style: Theme.of(context).textTheme.labelLarge),
            ...stops.map((stop) => Chip(label: Text(stop.name))),
          ],
        ),
      ),
    );
  }
}
