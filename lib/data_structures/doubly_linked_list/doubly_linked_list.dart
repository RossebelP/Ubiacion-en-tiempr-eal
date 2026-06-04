class DoublyLinkedList<T> {
  _DoublyNode<T>? _head;
  _DoublyNode<T>? _tail;
  int _length = 0;

  int get length => _length;
  bool get isEmpty => _length == 0;

  void insertar(T value) {
    final node = _DoublyNode(value);
    if (_head == null) {
      _head = node;
      _tail = node;
    } else {
      node.previous = _tail;
      _tail!.next = node;
      _tail = node;
    }
    _length++;
  }

  T? buscar(bool Function(T value) matcher) {
    return _findNode(matcher)?.value;
  }

  bool eliminar(bool Function(T value) matcher) {
    final node = _findNode(matcher);
    if (node == null) {
      return false;
    }

    if (node.previous == null) {
      _head = node.next;
    } else {
      node.previous!.next = node.next;
    }

    if (node.next == null) {
      _tail = node.previous;
    } else {
      node.next!.previous = node.previous;
    }

    _length--;
    return true;
  }

  T? obtenerAnterior(T value) {
    return _findNode((candidate) => candidate == value)?.previous?.value;
  }

  T? obtenerSiguiente(T value) {
    return _findNode((candidate) => candidate == value)?.next?.value;
  }

  List<T> mostrar() {
    final values = <T>[];
    var current = _head;
    while (current != null) {
      values.add(current.value);
      current = current.next;
    }
    return values;
  }

  void limpiar() {
    _head = null;
    _tail = null;
    _length = 0;
  }

  _DoublyNode<T>? _findNode(bool Function(T value) matcher) {
    var current = _head;
    while (current != null) {
      if (matcher(current.value)) {
        return current;
      }
      current = current.next;
    }
    return null;
  }
}

class _DoublyNode<T> {
  _DoublyNode(this.value);

  final T value;
  _DoublyNode<T>? previous;
  _DoublyNode<T>? next;
}
