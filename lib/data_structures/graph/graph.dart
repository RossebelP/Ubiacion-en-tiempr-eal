import 'dart:collection';

class Graph<T> {
  final Map<T, Map<T, double>> _adjacency = {};

  void agregarNodo(T node) {
    _adjacency.putIfAbsent(node, () => {});
  }

  void agregarArista(T from, T to, {double weight = 1, bool bidirectional = true}) {
    agregarNodo(from);
    agregarNodo(to);
    _adjacency[from]![to] = weight;
    if (bidirectional) {
      _adjacency[to]![from] = weight;
    }
  }

  bool buscarNodo(T node) {
    return _adjacency.containsKey(node);
  }

  List<T> bfs(T start) {
    if (!buscarNodo(start)) {
      return [];
    }

    final visited = <T>{};
    final order = <T>[];
    final queue = Queue<T>()..add(start);

    while (queue.isNotEmpty) {
      final node = queue.removeFirst();
      if (!visited.add(node)) {
        continue;
      }

      order.add(node);
      for (final neighbor in _adjacency[node]!.keys) {
        if (!visited.contains(neighbor)) {
          queue.add(neighbor);
        }
      }
    }

    return order;
  }

  List<T> dfs(T start) {
    final visited = <T>{};
    final order = <T>[];

    void visit(T node) {
      if (!buscarNodo(node) || !visited.add(node)) {
        return;
      }

      order.add(node);
      for (final neighbor in _adjacency[node]!.keys) {
        visit(neighbor);
      }
    }

    visit(start);
    return order;
  }

  List<T> caminoMasCorto(T start, T end) {
    if (!buscarNodo(start) || !buscarNodo(end)) {
      return [];
    }

    final distances = <T, double>{};
    final previous = <T, T?>{};
    final pending = <T>{..._adjacency.keys};

    for (final node in pending) {
      distances[node] = double.infinity;
      previous[node] = null;
    }
    distances[start] = 0;

    while (pending.isNotEmpty) {
      final current = pending.reduce(
        (a, b) => distances[a]! <= distances[b]! ? a : b,
      );
      pending.remove(current);

      if (current == end) {
        break;
      }

      for (final entry in _adjacency[current]!.entries) {
        if (!pending.contains(entry.key)) {
          continue;
        }

        final alternative = distances[current]! + entry.value;
        if (alternative < distances[entry.key]!) {
          distances[entry.key] = alternative;
          previous[entry.key] = current;
        }
      }
    }

    final path = <T>[];
    T? current = end;
    while (current != null) {
      path.insert(0, current);
      current = previous[current];
    }

    return path.first == start ? path : [];
  }

  Map<T, List<T>> conexiones() {
    return _adjacency.map((node, neighbors) => MapEntry(node, neighbors.keys.toList()));
  }

  List<GraphEdge<T>> aristas() {
    final edges = <GraphEdge<T>>[];
    final seen = <String>{};
    for (final entry in _adjacency.entries) {
      for (final neighbor in entry.value.entries) {
        final keyA = entry.key.hashCode.toString();
        final keyB = neighbor.key.hashCode.toString();
        final sortedKey = keyA.compareTo(keyB) <= 0 ? '$keyA-$keyB' : '$keyB-$keyA';
        if (seen.add(sortedKey)) {
          edges.add(GraphEdge(entry.key, neighbor.key, neighbor.value));
        }
      }
    }
    return edges;
  }

  void limpiar() {
    _adjacency.clear();
  }
}

class GraphEdge<T> {
  const GraphEdge(this.from, this.to, this.weight);

  final T from;
  final T to;
  final double weight;
}
