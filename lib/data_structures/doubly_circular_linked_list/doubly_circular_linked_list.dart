class DoublyCircularLinkedList<T> {
  _DoublyCircularNode<T>? _head;
  int _length = 0;

  int get length => _length;
  bool get isEmpty => _length == 0;

  void insertar(T value) {
    final node = _DoublyCircularNode(value);
    if (_head == null) {
      _head = node;
      node.next = node;
      node.previous = node;
    } else {
      final tail = _head!.previous!;
      node.previous = tail;
      node.next = _head;
      tail.next = node;
      _head!.previous = node;
    }
    _length++;
  }

  T? buscar(bool Function(T value) matcher) {
    return _findNode(matcher)?.value;
  }

  T? rutaSiguiente(T value) {
    return _findNode((candidate) => candidate == value)?.next?.value ?? _head?.value;
  }

  T? rutaAnterior(T value) {
    return _findNode((candidate) => candidate == value)?.previous?.value ?? _head?.value;
  }

  List<T> mostrar({int vueltas = 1}) {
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

  void limpiar() {
    _head = null;
    _length = 0;
  }

  _DoublyCircularNode<T>? _findNode(bool Function(T value) matcher) {
    if (_head == null) {
      return null;
    }

    var current = _head;
    for (var index = 0; index < _length; index++) {
      if (matcher(current!.value)) {
        return current;
      }
      current = current.next;
    }
    return null;
  }
}

class _DoublyCircularNode<T> {
  _DoublyCircularNode(this.value);

  final T value;
  _DoublyCircularNode<T>? previous;
  _DoublyCircularNode<T>? next;
}
