class BinarySearchTree<T> {
  BinarySearchTree(this.comparator);

  final int Function(T first, T second) comparator;
  _TreeNode<T>? _root;

  bool get isEmpty => _root == null;

  void insertar(T value) {
    _root = _insert(_root, value);
  }

  T? buscar(T value) {
    var current = _root;
    while (current != null) {
      final comparison = comparator(value, current.value);
      if (comparison == 0) {
        return current.value;
      }
      current = comparison < 0 ? current.left : current.right;
    }
    return null;
  }

  List<T> recorridoInOrden() {
    final values = <T>[];
    _inOrder(_root, values);
    return values;
  }

  List<T> recorridoPreOrden() {
    final values = <T>[];
    _preOrder(_root, values);
    return values;
  }

  List<T> recorridoPostOrden() {
    final values = <T>[];
    _postOrder(_root, values);
    return values;
  }

  void limpiar() {
    _root = null;
  }

  _TreeNode<T> _insert(_TreeNode<T>? node, T value) {
    if (node == null) {
      return _TreeNode(value);
    }

    final comparison = comparator(value, node.value);
    if (comparison < 0) {
      node.left = _insert(node.left, value);
    } else if (comparison > 0) {
      node.right = _insert(node.right, value);
    } else {
      node.value = value;
    }

    return node;
  }

  void _inOrder(_TreeNode<T>? node, List<T> values) {
    if (node == null) {
      return;
    }
    _inOrder(node.left, values);
    values.add(node.value);
    _inOrder(node.right, values);
  }

  void _preOrder(_TreeNode<T>? node, List<T> values) {
    if (node == null) {
      return;
    }
    values.add(node.value);
    _preOrder(node.left, values);
    _preOrder(node.right, values);
  }

  void _postOrder(_TreeNode<T>? node, List<T> values) {
    if (node == null) {
      return;
    }
    _postOrder(node.left, values);
    _postOrder(node.right, values);
    values.add(node.value);
  }
}

class _TreeNode<T> {
  _TreeNode(this.value);

  T value;
  _TreeNode<T>? left;
  _TreeNode<T>? right;
}
