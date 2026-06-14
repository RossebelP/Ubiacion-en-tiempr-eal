/// Una Lista Enlazada Simple (Simple Linked List).
/// Es una colección lineal de elementos (nodos) donde cada nodo apunta de manera unidireccional
/// al siguiente nodo en la secuencia, hasta llegar al último nodo que apunta a 'null'.
class SimpleLinkedList<T> {
  // Puntero o referencia al primer nodo de la lista (cabeza).
  _SimpleNode<T>? _head;
  // Puntero al último nodo de la lista (cola), permite agregar elementos al final muy rápido (O(1)).
  _SimpleNode<T>? _tail;
  // Lleva la cuenta exacta de cuántos nodos existen, para evitar tener que recorrerla para saber su tamaño.
  int _length = 0;

  // Un 'getter' público para que otros puedan leer la longitud sin modificarla.
  int get length => _length;
  // Retorna verdadero (true) si la longitud de la lista es 0.
  bool get isEmpty => _length == 0;

  /// Método para insertar un nuevo valor al final de la lista.
  void insertar(T value) {
    // Empaqueta el valor a insertar dentro de un nuevo nodo.
    final node = _SimpleNode(value);
    
    // Si la cabeza (head) es nula, la lista estaba completamente vacía.
    if (_head == null) {
      // Como es el primer y único elemento, pasa a ser al mismo tiempo la cabeza (head) y la cola (tail).
      _head = node;
      _tail = node;
    } else {
      // Si la lista ya tenía elementos, usamos el puntero de la cola (_tail)
      // para decirle al último nodo actual que apunte al nuevo nodo recién creado.
      _tail!.next = node;
      // Actualizamos la cola general de la lista para que ahora apunte oficialmente a este nuevo nodo.
      _tail = node;
    }
    // Incrementa la longitud interna de la lista.
    _length++;
  }

  /// Busca un elemento usando una función de condición (matcher).
  /// Retorna el primer valor que cumple la condición, o null si ninguno encaja.
  T? buscar(bool Function(T value) matcher) {
    // Comienza el recorrido en la cabeza (primer nodo).
    var current = _head;
    
    // Mientras no hayamos llegado al final (nulo)...
    while (current != null) {
      // Llama a la función matcher, entregándole el valor actual para ver si es el que buscamos.
      if (matcher(current.value)) {
        // Si el matcher devuelve verdadero, encontramos el dato y lo retornamos cortando el ciclo.
        return current.value;
      }
      // Si no fue el que buscábamos, avanza desplazándose al nodo que sigue ('next').
      current = current.next;
    }
    
    // Si exploramos todos los nodos y llegamos a null, no se halló el elemento.
    return null;
  }

  /// Elimina el primer elemento de la lista que cumple la condición 'matcher'.
  /// Retorna true si encontró y borró un elemento, o false si la lista se quedó intacta.
  bool eliminar(bool Function(T value) matcher) {
    // Como las listas simples apuntan solo hacia adelante, necesitamos guardar
    // la referencia del nodo 'anterior' (previous) al actual, para poder reconectar los punteros si borramos el de en medio.
    _SimpleNode<T>? previous;
    var current = _head;

    // Recorre todos los nodos uno por uno.
    while (current != null) {
      // Pregunta si este es el nodo que deseamos borrar.
      if (matcher(current.value)) {
        
        // Si el nodo a borrar resulta ser el primero de toda la lista (cabeza)...
        if (previous == null) {
          // Movemos la cabeza de la lista hacia el segundo nodo (omitiendo el primero para siempre).
          _head = current.next;
        } else {
          // Si estaba en el medio, le decimos al nodo anterior que se "salte" el nodo actual 
          // y que ahora apunte directamente al nodo siguiente del actual. 
          // Esto desconecta al actual de la cadena, eliminándolo.
          previous.next = current.next;
        }

        // Si dio la casualidad que eliminamos el último elemento de la cola...
        if (current == _tail) {
          // Actualizamos el puntero general '_tail' retrocediéndolo al anterior.
          _tail = previous;
        }

        // Reducimos el conteo de elementos en la estructura.
        _length--;
        return true; // Éxito en la eliminación.
      }

      // Si no era el nodo a borrar, empujamos 'previous' y 'current' un lugar hacia adelante.
      previous = current;
      current = current.next;
    }

    return false; // El bucle terminó sin encontrar a nadie a quien borrar.
  }

  /// Convierte la lista enlazada a un Array (List) normal de Dart y lo devuelve.
  List<T> mostrar() {
    final values = <T>[]; // Se crea la lista de salida en blanco.
    var current = _head;  // Nos situamos en el primer nodo.
    
    // Mientras existan nodos...
    while (current != null) {
      // Se extrae el valor y se agrega al final del Array regular.
      values.add(current.value);
      // Avanzamos por el cable hacia el siguiente eslabón de la lista.
      current = current.next;
    }
    // Devuelve el Array construido para fácil consumo de las Interfaces visuales.
    return values;
  }

  /// Vacía por completo la estructura, dejándola como nueva.
  void limpiar() {
    // Romper las anclas de inicio y fin deja todos los nodos a la deriva,
    // donde el 'Garbage Collector' de Dart recuperará esa memoria.
    _head = null;
    _tail = null;
    _length = 0; // Se resetea el contador.
  }
}

/// Una clase privada que modela y resguarda un dato individual dentro de la lista simple.
class _SimpleNode<T> {
  // Inicializa el nodo introduciéndole su valor de carga útil.
  _SimpleNode(this.value);

  // La carga útil (dato genérico).
  final T value;
  // El único cable/puntero direccional que conecta y señala cuál es el siguiente eslabón (nodo).
  _SimpleNode<T>? next;
}
