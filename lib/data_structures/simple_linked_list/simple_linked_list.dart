class SimpleLinkedList<T> {
  _SimpleNode<T>? _head;
  _SimpleNode<T>? _tail;
  int _length = 0;

  int get length => _length;
  bool get isEmpty => _length == 0;

  void insertar(T value) {
    final node = _SimpleNode(value);
    if (_head == null) {
      _head = node;
      _tail = node;
    } else {
      _tail!.next = node;
      _tail = node;
    }
    _length++;
  }

  T? buscar(bool Function(T value) matcher) {
    var current = _head;
    while (current != null) {
      if (matcher(current.value)) {
        return current.value;
      }
      current = current.next;
    }
    return null;
  }

  bool eliminar(bool Function(T value) matcher) {
    _SimpleNode<T>? previous;
    var current = _head;

    while (current != null) {
      if (matcher(current.value)) {
        if (previous == null) {
          _head = current.next;
        } else {
          previous.next = current.next;
        }

        if (current == _tail) {
          _tail = previous;
        }

        _length--;
        return true;
      }

      previous = current;
      current = current.next;
    }

    return false;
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
}

class _SimpleNode<T> {
  _SimpleNode(this.value);

  final T value;
  _SimpleNode<T>? next;
}
