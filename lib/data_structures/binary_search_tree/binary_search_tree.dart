/// Una implementación genérica de un Árbol Binario de Búsqueda (Binary Search Tree - BST).
/// Un BST es una estructura de datos donde cada nodo tiene a lo sumo dos hijos (izquierdo y derecho).
/// Para cualquier nodo dado, los valores en su subárbol izquierdo son menores,
/// y los valores en su subárbol derecho son mayores (según la función comparadora).
class BinarySearchTree<T> {
  // Constructor de la clase que recibe una función comparadora para ordenar los elementos.
  // La función comparadora es obligatoria porque el árbol debe saber cómo comparar dos elementos de tipo genérico <T>.
  BinarySearchTree(this.comparator);

  // Función que compara dos valores genéricos de tipo T. 
  // Devuelve un número menor a 0 si 'first' es menor que 'second', 0 si son iguales, y mayor a 0 si 'first' es mayor.
  final int Function(T first, T second) comparator;
  
  // Referencia al nodo raíz (el nodo superior) del árbol. 
  // Empieza siendo nulo (null) porque el árbol inicialmente está vacío.
  _TreeNode<T>? _root;

  // Un getter ('get') que devuelve un valor booleano indicando si el árbol está vacío.
  // Será verdadero (true) si la raíz es null, falso (false) en caso contrario.
  bool get isEmpty => _root == null;

  // Método público para insertar un nuevo valor en el árbol.
  void insertar(T value) {
    // Llama al método privado _insert comenzando desde la raíz. 
    // Actualiza la raíz con el nuevo subárbol resultante que incluye el nodo insertado.
    _root = _insert(_root, value);
  }

  // Método público para buscar un valor dentro del árbol. Retorna el valor si existe, o null si no lo encuentra.
  T? buscar(T value) {
    // Inicia la búsqueda desde la raíz del árbol.
    var current = _root;
    
    // Mientras el nodo actual no sea nulo, continúa buscando.
    while (current != null) {
      // Compara el valor que estamos buscando con el valor del nodo actual.
      final comparison = comparator(value, current.value);
      
      // Si la comparación es 0, significa que los valores son idénticos; hemos encontrado el nodo.
      if (comparison == 0) {
        return current.value; // Retorna el valor encontrado.
      }
      
      // Si 'comparison' es menor a 0, el valor buscado es menor, por lo que nos movemos al hijo izquierdo.
      // Si es mayor a 0, nos movemos al hijo derecho. Esto asegura que la búsqueda sea rápida (O(log n)).
      current = comparison < 0 ? current.left : current.right;
    }
    
    // Si el bucle termina y 'current' llega a ser nulo, significa que el valor no está en el árbol.
    return null;
  }

  // Realiza un recorrido In-Orden (InOrder): Visita primero el subárbol izquierdo, luego la raíz, luego el derecho.
  // Este tipo de recorrido extrae los elementos de forma ordenada y ascendente.
  List<T> recorridoInOrden() {
    // Crea una lista vacía donde almacenaremos los elementos en orden.
    final values = <T>[];
    // Llama al método recursivo privado iniciando desde la raíz.
    _inOrder(_root, values);
    // Retorna la lista resultante.
    return values;
  }

  // Realiza un recorrido Pre-Orden (PreOrder): Visita primero la raíz, luego el subárbol izquierdo, luego el derecho.
  // Útil para hacer una copia exacta de la estructura del árbol.
  List<T> recorridoPreOrden() {
    // Crea una lista vacía para almacenar los resultados.
    final values = <T>[];
    // Ejecuta el recorrido recursivo privado de Pre-Orden.
    _preOrder(_root, values);
    // Retorna la lista con los valores en Pre-Orden.
    return values;
  }

  // Realiza un recorrido Post-Orden (PostOrder): Visita el subárbol izquierdo, luego el derecho, y finalmente la raíz.
  // Es útil, por ejemplo, cuando necesitas borrar un árbol completo de abajo hacia arriba (hojas primero).
  List<T> recorridoPostOrden() {
    // Crea una lista vacía para almacenar los valores extraídos.
    final values = <T>[];
    // Ejecuta el recorrido recursivo privado de Post-Orden.
    _postOrder(_root, values);
    // Retorna la lista resultante.
    return values;
  }

  // Elimina todos los elementos del árbol.
  void limpiar() {
    // Al asignar null a la raíz, se pierde la referencia de todos los nodos descendientes,
    // permitiendo que el recolector de basura (Garbage Collector) libere la memoria.
    _root = null;
  }

  // --- MÉTODOS RECURSIVOS PRIVADOS ---

  // Método interno y recursivo para insertar un valor. Recibe el nodo actual a evaluar y el valor a insertar.
  _TreeNode<T> _insert(_TreeNode<T>? node, T value) {
    // Caso base de la recursión: si encontramos un lugar vacío (nodo nulo), creamos y retornamos un nuevo nodo allí.
    if (node == null) {
      return _TreeNode(value);
    }

    // Comparamos el valor a insertar con el valor del nodo en el que estamos parados.
    final comparison = comparator(value, node.value);
    
    // Si el nuevo valor es menor, debemos insertarlo en el subárbol izquierdo.
    if (comparison < 0) {
      // Llamada recursiva hacia el lado izquierdo.
      node.left = _insert(node.left, value);
    } 
    // Si el nuevo valor es mayor, debemos insertarlo en el subárbol derecho.
    else if (comparison > 0) {
      // Llamada recursiva hacia el lado derecho.
      node.right = _insert(node.right, value);
    } 
    // Si el valor ya existe en el árbol (comparison == 0), actualizamos el valor en ese mismo nodo
    // (en vez de crear nodos duplicados, este árbol reemplaza el existente).
    else {
      node.value = value;
    }

    // Finalmente, retornamos el nodo actual, reconstruyendo la jerarquía en el proceso de retorno recursivo.
    return node;
  }

  // Recorrido In-Orden recursivo (Izquierda -> Raíz -> Derecha).
  void _inOrder(_TreeNode<T>? node, List<T> values) {
    // Caso base: si el nodo es nulo, terminamos la recursión de esta rama y retrocedemos.
    if (node == null) {
      return;
    }
    // Paso 1: Explorar exhaustivamente el lado izquierdo.
    _inOrder(node.left, values);
    // Paso 2: Procesar el nodo actual (agregarlo a la lista).
    values.add(node.value);
    // Paso 3: Explorar exhaustivamente el lado derecho.
    _inOrder(node.right, values);
  }

  // Recorrido Pre-Orden recursivo (Raíz -> Izquierda -> Derecha).
  void _preOrder(_TreeNode<T>? node, List<T> values) {
    // Caso base: retroceder si encontramos un extremo nulo.
    if (node == null) {
      return;
    }
    // Paso 1: Procesar primero el nodo actual (antes que a sus hijos).
    values.add(node.value);
    // Paso 2: Ir por todo el subárbol izquierdo.
    _preOrder(node.left, values);
    // Paso 3: Ir por todo el subárbol derecho.
    _preOrder(node.right, values);
  }

  // Recorrido Post-Orden recursivo (Izquierda -> Derecha -> Raíz).
  void _postOrder(_TreeNode<T>? node, List<T> values) {
    // Caso base: abortar si llegamos a un nodo sin hojas subyacentes en esta trayectoria.
    if (node == null) {
      return;
    }
    // Paso 1: Ir hasta el final del subárbol izquierdo.
    _postOrder(node.left, values);
    // Paso 2: Ir hasta el final del subárbol derecho.
    _postOrder(node.right, values);
    // Paso 3: Finalmente agregar el nodo padre o raíz actual.
    values.add(node.value);
  }
}

/// Clase privada que representa una unidad individual de almacenamiento (un "Nodo") dentro del árbol.
/// Es privada (guion bajo inicial) porque no debe ser usada directamente fuera de este archivo.
class _TreeNode<T> {
  // Inicializa el nodo almacenando el dato y dejando a sus hijos temporalmente nulos.
  _TreeNode(this.value);

  // El valor principal genérico que almacena este nodo en específico.
  T value;
  // Puntero o referencia hacia el hijo de la izquierda (valores menores).
  _TreeNode<T>? left;
  // Puntero o referencia hacia el hijo de la derecha (valores mayores).
  _TreeNode<T>? right;
}
