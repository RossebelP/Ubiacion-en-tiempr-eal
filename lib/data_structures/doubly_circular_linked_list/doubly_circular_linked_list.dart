/// Una Lista Enlazada Doblemente Circular (Doubly Circular Linked List).
/// Es la estructura de datos más compleja de las 4 listas enlazadas.
/// Combina las ventajas de la lista doble (recorrer hacia adelante y hacia atrás en O(1)) 
/// con la de la lista circular (el último nodo se conecta con el primero, formando un anillo infinito en ambas direcciones).
class DoublyCircularLinkedList<T> {
  // A diferencia de la lista doble normal, aquí no necesitamos guardar un puntero separado a la cola (_tail),
  // porque en este anillo, la cola siempre es exactamente el nodo 'previous' de la cabeza (_head).
  _DoublyCircularNode<T>? _head;
  // Lleva la cuenta exacta de la cantidad de elementos en el anillo.
  int _length = 0;

  // Un 'getter' público para que otros puedan leer el tamaño sin poder alterarlo.
  int get length => _length;
  // Retorna verdadero si el anillo está totalmente vacío.
  bool get isEmpty => _length == 0;

  /// Método para insertar un nuevo valor al final del anillo (justo antes de la cabeza).
  void insertar(T value) {
    // Empaqueta el valor genérico en un nodo doble-circular.
    final node = _DoublyCircularNode(value);
    
    // Si la estructura está completamente vacía...
    if (_head == null) {
      // El nuevo nodo se convierte en la cabeza de todo el anillo.
      _head = node;
      // Como está solo, mira hacia adelante y se ve a sí mismo.
      node.next = node;
      // Mira hacia atrás, y también se ve a sí mismo. Un bucle perfecto.
      node.previous = node;
    } else {
      // Si ya hay nodos en el anillo...
      // Sabemos por definición geométrica del anillo que la 'cola' es el nodo que está justo detrás de la cabeza.
      final tail = _head!.previous!;
      
      // Reconectamos hacia atrás: El nodo anterior al nuevo será la antigua cola.
      node.previous = tail;
      // Reconectamos hacia adelante: El nodo siguiente al nuevo será la cabeza, cerrando el anillo por delante.
      node.next = _head;
      
      // Ahora re-enlazamos los nodos existentes con nuestro nuevo nodo insertado en medio de ellos:
      // A la antigua cola le decimos que su siguiente ya no es la cabeza, sino el nuevo nodo.
      tail.next = node;
      // A la cabeza le decimos que quien está detrás de ella ya no es la antigua cola, sino este nuevo nodo.
      _head!.previous = node;
    }
    // Incrementamos el registro del tamaño del anillo.
    _length++;
  }

  /// Busca un elemento usando una condición 'matcher'. Retorna el valor o null.
  T? buscar(bool Function(T value) matcher) {
    // Reutiliza la función interna de recorrido y extrae el valor del nodo encontrado.
    return _findNode(matcher)?.value;
  }

  /// Permite preguntar cuál es el valor que sigue después de un valor específico.
  T? rutaSiguiente(T value) {
    // 1. Busca el nodo base usando la función interna.
    // 2. Si lo encuentra, mira a su puntero 'next' y devuelve su valor.
    // 3. Si el nodo no se encontró, devuelve por defecto el valor de la cabeza (_head) del anillo.
    return _findNode((candidate) => candidate == value)?.next?.value ?? _head?.value;
  }

  /// Permite preguntar cuál es el valor que está justo antes de un valor específico.
  T? rutaAnterior(T value) {
    // 1. Busca el nodo base.
    // 2. Mira a su puntero 'previous' y devuelve su valor.
    // 3. Si no existe, devuelve por seguridad la cabeza del anillo.
    return _findNode((candidate) => candidate == value)?.previous?.value ?? _head?.value;
  }

  /// Convierte el anillo en un Array (List) regular de Dart.
  /// Como es un anillo infinito, permite pedir múltiples "vueltas" para repetir la secuencia en la misma lista de salida.
  List<T> mostrar({int vueltas = 1}) {
    final values = <T>[];
    // Evita errores matemáticos. Si el usuario pide 0 vueltas o la estructura está vacía, devuelve el array en blanco.
    if (_head == null || vueltas <= 0) {
      return values;
    }

    var current = _head;
    // Límite del ciclo for = (tamaño) * (nro. de vueltas).
    for (var index = 0; index < _length * vueltas; index++) {
      values.add(current!.value);
      current = current.next; // Avanzamos al siguiente nodo en la rueda.
    }
    return values;
  }

  /// Limpia los punteros principales, permitiendo al GC borrar el anillo de la memoria.
  void limpiar() {
    _head = null;
    _length = 0;
  }

  /// Método privado para buscar un nodo internamente.
  _DoublyCircularNode<T>? _findNode(bool Function(T value) matcher) {
    // Falla rápido si no hay cabeza.
    if (_head == null) {
      return null;
    }

    var current = _head;
    // Es CRÍTICO usar un ciclo for con la '_length' en lugar de un while (current!=null)
    // porque en una lista circular los nodos NUNCA apuntan a null. 
    for (var index = 0; index < _length; index++) {
      if (matcher(current!.value)) {
        return current; // Nodo encontrado físicamente en la memoria.
      }
      current = current.next; // Siguiente eslabón.
    }
    return null; // Dio la vuelta completa al anillo sin encontrarlo.
  }
}

/// Nodo privado que modela un eslabón del anillo.
class _DoublyCircularNode<T> {
  // Inicializa el nodo introduciéndole la carga útil genérica.
  _DoublyCircularNode(this.value);

  final T value;
  // Puntero hacia atrás. Nunca será null mientras esté en la lista.
  _DoublyCircularNode<T>? previous;
  // Puntero hacia adelante. Nunca será null mientras esté en la lista.
  _DoublyCircularNode<T>? next;
}
