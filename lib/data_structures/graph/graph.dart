import 'dart:collection';

/// Implementación genérica de un Grafo ponderado y dirigido (o bidireccional).
/// Se utiliza para modelar nodos (ej. Paraderos de bus) y las conexiones entre ellos (ej. Rutas con sus distancias).
class Graph<T> {
  // Un mapa anidado que representa la lista de adyacencia del grafo.
  // La llave principal es el nodo de origen.
  // El valor es otro mapa donde la llave es el nodo destino y el valor (double) es el peso (distancia o costo) de la arista.
  final Map<T, Map<T, double>> _adjacency = {};

  /// Agrega un nuevo nodo al grafo sin conexiones iniciales.
  void agregarNodo(T node) {
    // putIfAbsent inserta el nodo solo si no existe previamente en el mapa.
    // Lo inicializa con un mapa vacío de vecinos.
    _adjacency.putIfAbsent(node, () => {});
  }

  /// Agrega una arista (conexión) entre dos nodos con un peso especificado.
  void agregarArista(T from, T to, {double weight = 1, bool bidirectional = true}) {
    // Aseguramos que el nodo de origen exista en el grafo.
    agregarNodo(from);
    // Aseguramos que el nodo de destino exista en el grafo.
    agregarNodo(to);
    
    // Registra la conexión desde 'from' hacia 'to' asignándole el peso.
    _adjacency[from]![to] = weight;
    
    // Si la conexión es bidireccional (calle de doble vía, por ejemplo), 
    // también agregamos la conexión de vuelta de 'to' hacia 'from'.
    if (bidirectional) {
      _adjacency[to]![from] = weight;
    }
  }

  /// Verifica si un nodo específico ya existe en el grafo.
  bool buscarNodo(T node) {
    // Devuelve true si el mapa principal contiene la llave del nodo buscado.
    return _adjacency.containsKey(node);
  }

  /// Recorrido en Anchura (Breadth-First Search - BFS).
  /// Explora el grafo nivel por nivel, útil para encontrar el camino con menos "saltos" (aristas) sin importar el peso.
  List<T> bfs(T start) {
    // Si el nodo de inicio no existe, devolvemos una lista vacía.
    if (!buscarNodo(start)) {
      return [];
    }

    // Conjunto ('Set') para llevar registro de los nodos que ya hemos visitado y evitar bucles infinitos.
    final visited = <T>{};
    // Lista que almacenará el orden en el que fuimos visitando los nodos.
    final order = <T>[];
    // Cola ('Queue') FIFO (Primero en Entrar, Primero en Salir) que dictará qué nodo explorar a continuación.
    final queue = Queue<T>()..add(start);

    // Mientras haya nodos pendientes en la cola por explorar...
    while (queue.isNotEmpty) {
      // Saca el primer nodo de la cola.
      final node = queue.removeFirst();
      
      // Intenta agregarlo al Set de visitados. Si 'add' devuelve false, significa que ya estaba visitado.
      if (!visited.add(node)) {
        continue; // Si ya se visitó, salta al siguiente ciclo.
      }

      // Si es la primera vez que lo visitamos, lo añadimos a nuestra lista de resultados 'order'.
      order.add(node);
      
      // Iteramos sobre todos los vecinos conectados a este nodo.
      for (final neighbor in _adjacency[node]!.keys) {
        // Si el vecino aún no ha sido visitado...
        if (!visited.contains(neighbor)) {
          // Lo agregamos al final de la cola para explorarlo más adelante.
          queue.add(neighbor);
        }
      }
    }

    // Retornamos la lista con el orden de visita.
    return order;
  }

  /// Recorrido en Profundidad (Depth-First Search - DFS).
  /// Explora el grafo yendo tan profundo como sea posible por una rama antes de retroceder.
  List<T> dfs(T start) {
    // Conjunto para llevar el rastreo de nodos visitados y evitar caer en ciclos.
    final visited = <T>{};
    // Lista para guardar el orden en el que visitamos cada nodo.
    final order = <T>[];

    // Función recursiva local para visitar un nodo y a sus sucesores.
    void visit(T node) {
      // Si el nodo no está en el grafo, o si al intentar agregarlo a 'visited' nos damos cuenta
      // de que ya había sido visitado, abortamos la recursión.
      if (!buscarNodo(node) || !visited.add(node)) {
        return;
      }

      // Registramos el nodo en el orden del recorrido.
      order.add(node);
      
      // Para cada uno de los vecinos del nodo actual...
      for (final neighbor in _adjacency[node]!.keys) {
        // Llamamos a la recursión para que explore ese vecino en profundidad inmediatamente.
        visit(neighbor);
      }
    }

    // Iniciamos la recursión llamando a 'visit' con el nodo de partida.
    visit(start);
    // Retornamos la lista resultante con el recorrido DFS.
    return order;
  }

  /// Algoritmo de Dijkstra para encontrar la ruta más corta (menor peso/distancia) entre dos nodos.
  List<T> caminoMasCorto(T start, T end) {
    // Validamos que tanto el origen como el destino existan en nuestro mapa.
    if (!buscarNodo(start) || !buscarNodo(end)) {
      return []; // Si alguno falta, no hay ruta posible.
    }

    // Mapa para almacenar la distancia mínima conocida desde el nodo de inicio hacia todos los demás nodos.
    final distances = <T, double>{};
    // Mapa para recordar de qué nodo vinimos para llegar al nodo actual con la distancia mínima. 
    // Necesario para reconstruir la ruta final.
    final previous = <T, T?>{};
    // Conjunto de todos los nodos que aún faltan por evaluar definitivamente.
    final pending = <T>{..._adjacency.keys};

    // Inicializamos las distancias en Infinito para todos los nodos.
    for (final node in pending) {
      distances[node] = double.infinity;
      previous[node] = null; // Aún no sabemos el nodo anterior de ninguno.
    }
    // La distancia del nodo de inicio hacia sí mismo siempre es 0.
    distances[start] = 0;

    // Repetimos mientras queden nodos por evaluar en la lista 'pending'.
    while (pending.isNotEmpty) {
      // De todos los nodos pendientes, extraemos el que tenga la menor distancia registrada hasta ahora.
      final current = pending.reduce((a, b) => distances[a]! <= distances[b]! ? a : b);
      // Lo sacamos de la lista de pendientes porque ya será evaluado definitivamente.
      pending.remove(current);

      // Si el nodo más cercano que acabamos de sacar es nuestro destino, ya terminamos.
      // Ya encontramos la mejor ruta hacia el objetivo.
      if (current == end) {
        break;
      }

      // Recorremos todos los vecinos del nodo actual para actualizar si es posible sus distancias más cortas.
      for (final entry in _adjacency[current]!.entries) {
        // Si el vecino ya no está en pendientes (es decir, ya fue evaluado y tiene su distancia final), lo saltamos.
        if (!pending.contains(entry.key)) {
          continue;
        }

        // Calculamos qué distancia habría desde 'start' hasta este vecino pasando por el nodo 'current'.
        final alternative = distances[current]! + entry.value;
        
        // Si esta nueva distancia es menor a la que el vecino tenía previamente registrada...
        if (alternative < distances[entry.key]!) {
          // Encontramos un atajo! Actualizamos la distancia mínima a este vecino.
          distances[entry.key] = alternative;
          // Actualizamos también su procedencia, apuntando a que debemos pasar por 'current'.
          previous[entry.key] = current;
        }
      }
    }

    // A partir de aquí, reconstruimos el camino transitando hacia atrás utilizando el mapa 'previous'.
    final path = <T>[];
    T? current = end;
    
    // Mientras tengamos un nodo trazable (current)...
    while (current != null) {
      // Lo insertamos al inicio de la lista para que la lista final quede en orden: origen -> destino.
      path.insert(0, current);
      // Saltamos hacia atrás al nodo que nos trajo a este.
      current = previous[current];
    }

    // Si el primer nodo de nuestra ruta reconstruida es el inicio esperado, retornamos la ruta.
    // De lo contrario (ej. grafos divididos donde no hay manera de llegar), devolvemos lista vacía.
    return path.first == start ? path : [];
  }

  /// Retorna un mapa que por cada nodo, expone únicamente una lista simple de sus nodos vecinos directos.
  Map<T, List<T>> conexiones() {
    return _adjacency.map(
      (node, neighbors) => MapEntry(
        node,
        neighbors.keys.toList(),
      ),
    );
  }

  /// Devuelve una lista de todos los segmentos (aristas) únicas que existen en el grafo.
  List<GraphEdge<T>> aristas() {
    final edges = <GraphEdge<T>>[];
    // Un conjunto 'Set' (con hashes tipo texto) para llevar registro de conexiones ya vistas
    // y evitar devolver [A->B] y luego [B->A] como aristas separadas, ya que son la misma línea física.
    final seen = <String>{};
    
    // Para cada nodo en el grafo...
    for (final entry in _adjacency.entries) {
      // Para cada vecino de dicho nodo...
      for (final neighbor in entry.value.entries) {
        // Obtenemos un hash del nodo A y el nodo B.
        final keyA = entry.key.hashCode.toString();
        final keyB = neighbor.key.hashCode.toString();
        
        // Ordenamos alfabéticamente los Hashes para que la conexión "1-2" y "2-1" resulten en el mismo string.
        final sortedKey = keyA.compareTo(keyB) <= 0 ? '$keyA-$keyB' : '$keyB-$keyA';
        
        // Si es la primera vez que vemos este emparejamiento (la línea entre esos 2 nodos)...
        if (seen.add(sortedKey)) {
          // Agregamos la arista formalmente a la lista de salida.
          edges.add(GraphEdge(entry.key, neighbor.key, neighbor.value));
        }
      }
    }
    return edges;
  }

  /// Borra todos los datos y nodos del grafo, dejándolo completamente vacío.
  void limpiar() {
    _adjacency.clear();
  }
}

/// Una clase auxiliar pequeña para empaquetar una Arista o "línea" del grafo de manera estructurada.
class GraphEdge<T> {
  const GraphEdge(this.from, this.to, this.weight);

  final T from;     // El nodo donde nace la conexión
  final T to;       // El nodo al que llega la conexión
  final double weight; // El peso o distancia asignada a recorrer esta línea
}
