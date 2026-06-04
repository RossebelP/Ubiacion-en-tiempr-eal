import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bus_stop.dart';
import '../providers/route_provider.dart';
import '../widgets/app_scaffold.dart';

class StopSearchScreen extends StatefulWidget {
  const StopSearchScreen({super.key});

  static const routeName = '/buscador-paraderos';

  @override
  State<StopSearchScreen> createState() => _StopSearchScreenState();
}

class _StopSearchScreenState extends State<StopSearchScreen> {
  final _controller = TextEditingController();
  BusStop? _result;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    setState(() {
      _result = context.read<RouteProvider>().searchStop(_controller.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RouteProvider>();
    final inOrder = provider.stopTree.recorridoInOrden();
    final preOrder = provider.stopTree.recorridoPreOrden();
    final postOrder = provider.stopTree.recorridoPostOrden();

    return AppScaffold(
      title: 'Buscador de Paraderos',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              labelText: 'Paradero',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'Buscar',
                onPressed: _search,
                icon: const Icon(Icons.arrow_forward),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_result != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.check_circle, color: Color(0xFF0F766E)),
                title: Text(_result!.name),
                subtitle: Text('${_result!.latitude}, ${_result!.longitude}'),
              ),
            )
          else if (_controller.text.isNotEmpty)
            const Card(
              child: ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Sin resultados'),
              ),
            ),
          const SizedBox(height: 18),
          _Traversal(title: 'InOrden', stops: inOrder),
          const SizedBox(height: 10),
          _Traversal(title: 'PreOrden', stops: preOrder),
          const SizedBox(height: 10),
          _Traversal(title: 'PostOrden', stops: postOrder),
        ],
      ),
    );
  }
}

class _Traversal extends StatelessWidget {
  const _Traversal({required this.title, required this.stops});

  final String title;
  final List<BusStop> stops;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: stops.map((stop) => Chip(label: Text(stop.name))).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
