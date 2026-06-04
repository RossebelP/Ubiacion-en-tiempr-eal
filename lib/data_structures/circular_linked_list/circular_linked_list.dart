class CircularLinkedList<T> {
  _CircularNode<T>? _head;
  _CircularNode<T>? _tail;
  int _length = 0;

  int get length => _length;
  bool get isEmpty => _length == 0;

  void insertar(T value) {
    final node = _CircularNode(value);
    if (_head == null) {
      _head = node;
      _tail = node;
      node.next = node;
    } else {
      node.next = _head;
      _tail!.next = node;
      _tail = node;
    }
    _length++;
  }

  T? buscar(bool Function(T value) matcher) {
    if (_head == null) {
      return null;
    }

    var current = _head;
    for (var index = 0; index < _length; index++) {
      if (matcher(current!.value)) {
        return current.value;
      }
      current = current.next;
    }

    return null;
  }

  List<T> recorrer({int vueltas = 1}) {
    final values = <T>[];
    if (_head == null || vueltas <= 0) {
      return values;
    }

    var current = _head;
    for (var index = 0; index < _length * vueltas; index++) {
      values.add(current!.value);
      current = current.next;
    }
    return values;
  }

  T? siguienteDe(T value) {
    if (_head == null) {
      return null;
    }

    var current = _head;
    for (var index = 0; index < _length; index++) {
      if (current!.value == value) {
        return current.next?.value;
      }
      current = current.next;
    }

    return null;
  }

  void limpiar() {
    _head = null;
    _tail = null;
    _length = 0;
  }
}

class _CircularNode<T> {
  _CircularNode(this.value);

  final T value;
  _CircularNode<T>? next;
}
