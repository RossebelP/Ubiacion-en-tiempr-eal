/// Una Lista Enlazada Circular (Circular Linked List).
/// Similar a una lista simple unidireccional, pero con una gran diferencia: 
/// El último nodo (cola) NO apunta a null, sino que apunta de regreso a la cabeza (head),
/// formando un ciclo cerrado (anillo).
class CircularLinkedList<T> {
  // Puntero o referencia al primer nodo de la lista.
  _CircularNode<T>? _head;
  // Puntero o referencia al último nodo. Su puntero 'next' siempre apuntará a '_head'.
  _CircularNode<T>? _tail;
  // Contador interno de elementos, clave para evitar bucles infinitos en este tipo de listas.
  int _length = 0;

  // Un 'getter' público de solo lectura para la longitud.
  int get length => _length;
  // Retorna verdadero si no hay elementos.
  bool get isEmpty => _length == 0;

  /// Inserta un nuevo valor al final de la lista circular.
  void insertar(T value) {
    // Creamos el nuevo nodo envolviendo el valor.
    final node = _CircularNode(value);
    
    // Si el anillo está vacío (no hay cabeza)...
    if (_head == null) {
      // El nodo es cabeza y cola simultáneamente.
      _head = node;
      _tail = node;
      // Lo más importante de un anillo de 1 elemento: el nodo se apunta a SÍ MISMO.
      node.next = node;
    } else {
      // Si ya hay un anillo, el nuevo nodo se coloca al final y su 'next' debe apuntar al inicio (cabeza) para cerrar el ciclo.
      node.next = _head;
      // Rompemos la conexión vieja de la cola y le decimos que apunte al nodo nuevo que acabamos de poner atrás de ella.
      _tail!.next = node;
      // Convertimos el nodo nuevo en la cola oficial.
      _tail = node;
    }
    // Aumentamos el registro de tamaño.
    _length++;
  }

  /// Busca el primer elemento que cumpla la condición.
  T? buscar(bool Function(T value) matcher) {
    // Si está vacío, aborta la misión de inmediato.
    if (_head == null) {
      return null;
    }

    var current = _head;
    // Utilizamos un bucle FOR basado estrictamente en '_length' en vez de un WHILE(current != null)
    // porque en una lista circular NUNCA llegaremos a null. Sin el '_length', buscar un valor 
    // inexistente causaría que la app se quede congelada en un bucle infinito dando vueltas al anillo.
    for (var index = 0; index < _length; index++) {
      if (matcher(current!.value)) {
        return current.value; // ¡Encontrado!
      }
      current = current.next; // Avanza al siguiente (eventualmente dando la vuelta al inicio).
    }

    // Dió una vuelta entera al anillo y no encontró nada. Retorna null.
    return null;
  }

  /// Método especial de las listas circulares. 
  /// Permite generar una lista emitiendo todos los valores dando X 'vueltas' enteras.
  /// Ej: Si la ruta es [A, B, C] y damos 2 vueltas, retornará [A, B, C, A, B, C].
  List<T> recorrer({int vueltas = 1}) {
    final values = <T>[];
    // Evita errores matemáticos si el usuario pide 0 o menos vueltas, o si no hay nodos.
    if (_head == null || vueltas <= 0) {
      return values;
    }

    var current = _head;
    // El límite matemático es simplemente (tamaño de la lista) * (cantidad de vueltas).
    for (var index = 0; index < _length * vueltas; index++) {
      values.add(current!.value);
      current = current.next;
    }
    return values;
  }

  /// Encuentra quién está justo después del nodo que contiene el 'value'.
  /// Si le pasamos el último valor de la ruta, retornará el primer valor de forma automática gracias al anillo.
  T? siguienteDe(T value) {
    if (_head == null) {
      return null;
    }

    var current = _head;
    // Damos una vuelta completa.
    for (var index = 0; index < _length; index++) {
      // Si el nodo en el que estamos tiene el valor buscado...
      if (current!.value == value) {
        // Miramos al nodo que sigue de forma transparente (sea el siguiente o la cabeza si estábamos al final) y lo devolvemos.
        return current.next?.value;
      }
      current = current.next;
    }

    return null; // El valor base nunca estuvo en la lista.
  }

  /// Elimina los enlaces y vacía la lista.
  void limpiar() {
    _head = null;
    _tail = null;
    _length = 0;
  }
}

/// Nodo privado utilizado en listas circulares, idéntico al simple pero con diferencias semánticas en el código principal.
class _CircularNode<T> {
  _CircularNode(this.value);

  final T value;
  // Solo se avanza hacia adelante en el anillo.
  _CircularNode<T>? next;
}
