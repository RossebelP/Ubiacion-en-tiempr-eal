/// Una Lista Doblemente Enlazada (Doubly Linked List).
/// Es una evolución de la lista simple, donde cada nodo conoce no solo quién está adelante (next),
/// sino también quién está atrás (previous). Esto permite recorrer la lista en ambas direcciones.
class DoublyLinkedList<T> {
  // Puntero o referencia al primer nodo de la lista.
  _DoublyNode<T>? _head;
  // Puntero o referencia al último nodo de la lista.
  _DoublyNode<T>? _tail;
  // Lleva la cuenta exacta de la cantidad de elementos.
  int _length = 0;

  // Un 'getter' público para que otros puedan leer la longitud sin modificarla.
  int get length => _length;
  // Retorna verdadero si no hay nodos almacenados.
  bool get isEmpty => _length == 0;

  /// Método para insertar un nuevo valor al final de la lista.
  void insertar(T value) {
    // Empaqueta el valor genérico en el nuevo nodo doble.
    final node = _DoublyNode(value);
    
    // Si la lista está vacía (cabeza nula)...
    if (_head == null) {
      // El nuevo nodo es el alfa y el omega; es la cabeza y la cola a la vez.
      _head = node;
      _tail = node;
    } else {
      // Si ya hay elementos, le decimos al nodo nuevo que su "anterior" es la cola actual.
      node.previous = _tail;
      // Le decimos a la cola actual que su "siguiente" ahora es el nodo nuevo.
      _tail!.next = node;
      // Finalmente, actualizamos la referencia de la cola de la lista para que sea el nuevo nodo.
      _tail = node;
    }
    // Aumentamos el contador de tamaño.
    _length++;
  }

  /// Busca un elemento usando una condición (matcher).
  /// Retorna el valor en sí, o null si no se encuentra.
  T? buscar(bool Function(T value) matcher) {
    // Utiliza el método privado de búsqueda de nodos y extrae el valor si el nodo existe.
    return _findNode(matcher)?.value;
  }

  /// Elimina el primer elemento que cumpla con la condición 'matcher'.
  /// Retorna true si encontró y borró un elemento, o false si la lista quedó intacta.
  bool eliminar(bool Function(T value) matcher) {
    // Localiza el nodo completo a borrar usando la función auxiliar interna.
    final node = _findNode(matcher);
    // Si no lo encontró, no hay nada que borrar.
    if (node == null) {
      return false;
    }

    // --- Reconexión hacia atrás ---
    // Si el nodo a borrar no tiene anterior, significa que era la cabeza (head).
    if (node.previous == null) {
      // La nueva cabeza será el segundo nodo.
      _head = node.next;
    } else {
      // Si sí tiene anterior, le decimos a ese nodo anterior que se salte al actual
      // y apunte directamente al siguiente.
      node.previous!.next = node.next;
    }

    // --- Reconexión hacia adelante ---
    // Si el nodo a borrar no tiene siguiente, significa que era la cola (tail).
    if (node.next == null) {
      // La nueva cola será el nodo penúltimo.
      _tail = node.previous;
    } else {
      // Si sí tiene siguiente, le decimos a ese nodo siguiente que su "anterior"
      // ya no será el actual, sino el que venía antes del actual.
      node.next!.previous = node.previous;
    }

    // Una vez desconectado completamente de la cadena, restamos 1 a la longitud.
    _length--;
    return true; // Éxito al eliminar.
  }

  /// Devuelve el valor inmediatamente anterior a un valor dado.
  T? obtenerAnterior(T value) {
    // Busca el nodo que contenga exactamente ese valor, y si lo encuentra, 
    // pide mirar a su puntero "previous" y extrae su valor.
    return _findNode((candidate) => candidate == value)?.previous?.value;
  }

  /// Devuelve el valor inmediatamente posterior a un valor dado.
  T? obtenerSiguiente(T value) {
    // Busca el nodo, mira hacia su puntero "next" y extrae su valor.
    return _findNode((candidate) => candidate == value)?.next?.value;
  }

  /// Convierte la lista enlazada a un Array (List) normal de Dart de principio a fin.
  List<T> mostrar() {
    final values = <T>[];
    var current = _head;
    
    while (current != null) {
      values.add(current.value);
      current = current.next;
    }
    
    return values;
  }

  /// Destruye la lista limpiando los punteros principales.
  void limpiar() {
    _head = null;
    _tail = null;
    _length = 0;
  }

  /// Función interna de utilidad (privada). 
  /// Hace el trabajo sucio de iterar por la lista buscando el objeto _DoublyNode concreto que coincide con el matcher.
  _DoublyNode<T>? _findNode(bool Function(T value) matcher) {
    var current = _head;
    while (current != null) {
      if (matcher(current.value)) {
        return current; // Retorna el nodo físico de la memoria.
      }
      current = current.next; // Avanza.
    }
    return null; // No lo halló.
  }
}

/// Una clase privada que modela un nodo de la Lista Doblemente Enlazada.
class _DoublyNode<T> {
  // Constructor del nodo.
  _DoublyNode(this.value);

  // La carga útil.
  final T value;
  // Puntero hacia el nodo que está físicamente detrás de él. (O(1) hacia atrás).
  _DoublyNode<T>? previous;
  // Puntero hacia el nodo que está físicamente delante de él. (O(1) hacia adelante).
  _DoublyNode<T>? next;
}
