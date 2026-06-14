# BusTracker Comunitario

Aplicacion movil Flutter para transporte publico colaborativo. Un pasajero inicia sesion, usa la ruta unica Padre Eterno - Familia Guti y comparte su ubicacion GPS temporalmente durante el viaje. Otros usuarios ven la posicion actualizada en tiempo real sobre OpenStreetMap.

El proyecto esta configurado en esta misma carpeta, sin crear otro proyecto Flutter:

`C:\App Ubicacion entiempo real\ubacion_en_tiempo_real`

## Estado de Firebase

Proyecto Firebase conectado: `ubicaciontienporeal`.

Apps registradas por FlutterFire:

- Android: `1:1009609566183:android:1eee3e5f06c1893ec2ff42`
- iOS: `1:1009609566183:ios:bc808606775c2c9dc2ff42`
- Web: `1:1009609566183:web:cff26f06bfaff454c2ff42`

Archivos generados:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `firebase.json`
- `.firebaserc`
- `firestore.rules`
- `database.rules.json`

Firestore ya existe y las reglas fueron desplegadas con exito. Realtime Database aun no existe en Firebase porque la CLI exige crear la primera instancia desde el asistente/consola. Activalo en Firebase Console:

1. Abre `https://console.firebase.google.com/project/ubicaciontienporeal/database`.
2. Crea Realtime Database.
3. Ubicacion sugerida: `us-central1`.
4. Luego ejecuta:

```powershell
firebase.cmd deploy --only database --project ubicaciontienporeal
```

Tambien activa Authentication con Email/Password en Firebase Console:

`Authentication > Sign-in method > Email/Password > Enable`.

## Arquitectura

```text
lib/
  data/
  models/
  data_structures/
  services/
  repositories/
  providers/
  screens/
  widgets/
  utils/
```

Flujo principal:

```mermaid
flowchart TD
  Splash --> Login
  Splash --> Home
  Login --> Register
  Login --> Home
  Register --> Home
  Home --> Routes
  Routes --> Detail
  Detail --> RealtimeMap
  Home --> History
  Home --> StopSearch
  Home --> Graph
  Home --> Profile
  Home --> Settings
```

## Modelo de Datos

Firestore:

- `usuarios/{id}`: `id`, `nombre`, `correo`
- `rutas/{id}`: `id`, `nombre`, `descripcion`, `paraderos`
- `paraderos/{id}`: `id`, `nombre`, `latitud`, `longitud`

La app maneja una sola ruta:

- `ruta-padre-eterno-familia-guti`
- Inicio: `Padre Eterno`
- Final: `Familia Guti`
- Total: 118 paraderos/nodos

Realtime Database:

```json
{
  "ubicaciones": {
    "rutaId": {
      "usuarioId": {
        "latitud": -8.1116,
        "longitud": -79.0288,
        "velocidad": 8.5,
        "timestamp": 1780000000000,
        "usuarioId": "uid"
      }
    }
  }
}
```

Cada usuario activo escribe solo su propia ubicacion dentro de la ruta. El mapa lee todos los hijos de `ubicaciones/rutaId` y muestra varios marcadores, uno por pasajero activo. Si una ubicacion no se actualiza por mas de 2 minutos, la app deja de mostrarla como activa.

## Estructuras de Datos

`SimpleLinkedList<T>` se usa para el historial de ubicaciones GPS enviadas durante el viaje.

Ejemplo:

```dart
history.insertar(location);
final enviados = history.mostrar();
history.buscar((item) => item.id == location.id);
history.eliminar((item) => item.id == location.id);
```

`DoublyLinkedList<T>` administra los paraderos de una ruta y permite avanzar o retroceder.

```dart
routeStops.insertar(stop);
routeStops.obtenerSiguiente(stop);
routeStops.obtenerAnterior(stop);
```

`CircularLinkedList<T>` representa el recorrido continuo de la ruta.

```dart
circularRoute.insertar(stop);
circularRoute.recorrer(vueltas: 2);
```

`DoublyCircularLinkedList<T>` administra todas las rutas disponibles y permite navegar hacia adelante o atras.

```dart
routeNavigator.insertar(route);
routeNavigator.rutaSiguiente(route);
routeNavigator.rutaAnterior(route);
```

`BinarySearchTree<T>` permite busqueda rapida de paraderos por nombre y recorridos academicos.

```dart
stopTree.insertar(stop);
stopTree.buscar(BusStop.search('Jardin Botanico'));
stopTree.recorridoInOrden();
stopTree.recorridoPreOrden();
stopTree.recorridoPostOrden();
```

`Graph<T>` representa conexiones entre paraderos. En esta app cada paradero de la ruta unica es un nodo y cada tramo entre dos paraderos consecutivos es una arista. Se usa para BFS, DFS y camino mas corto.

```dart
stopGraph.agregarNodo(stop);
stopGraph.agregarArista(origen, destino);
stopGraph.bfs(origen);
stopGraph.dfs(origen);
stopGraph.caminoMasCorto(origen, destino);
```

## Pantallas

- Splash Screen
- Login
- Registro
- Inicio
- Lista de Rutas
- Detalle de Ruta
- Mapa en Tiempo Real
- Historial de Viajes
- Buscador de Paraderos
- Grafo de Conexiones
- Perfil
- Configuracion

## OpenStreetMap

La app usa `flutter_map` con tiles publicos de OpenStreetMap:

```dart
TileLayer(
  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  userAgentPackageName: 'com.example.ubacion_en_tiempo_real',
)
```

Los paraderos se muestran como marcadores y los recorridos/conexiones como `Polyline`.

## Instalacion y Ejecucion

Instala dependencias:

```powershell
flutter pub get
```

Analiza el proyecto:

```powershell
flutter analyze
```

Ejecuta tests:

```powershell
flutter test
```

Compila APK debug:

```powershell
flutter build apk --debug
```

Ejecuta en Android:

```powershell
flutter run
```

## Datos Iniciales

La app incluye rutas y paraderos de ejemplo para funcionar aun antes de cargar datos remotos.

Cuando Firebase Auth y Firestore esten activos:

1. Inicia sesion.
2. Abre `Configuracion`.
3. Presiona `Crear colecciones base`.

Eso guardara en Firestore las colecciones `rutas` y `paraderos`.

## Verificacion Realizada

Comandos ejecutados correctamente:

```powershell
flutter analyze
flutter test
flutter build apk --debug
firebase.cmd deploy --only firestore:rules --project ubicaciontienporeal
```

APK generado:

`build/app/outputs/flutter-apk/app-debug.apk`
