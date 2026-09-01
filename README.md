# FoodPlease

FoodPlease es un MVP móvil de delivery desarrollado con Flutter. La aplicación consume una API REST Flask para autenticar clientes y repartidores, consultar restaurantes y productos, crear pedidos, mostrar su seguimiento y actualizar estados de entrega.

## Arquitectura

```text
Flutter
   ↓ HTTP/JSON + JWT
Flask REST API
   ↓
SQLite
```

Backend: [foodplease-backend](https://github.com/dianaquinterosg/foodplease-backend)

## Funcionalidades implementadas

- Inicio de sesión con roles de cliente y repartidor.
- Sesión JWT mantenida en memoria y cierre de sesión.
- Consulta de restaurantes y productos desde Flask.
- Carrito local y creación de pedidos en la API.
- Historial real de pedidos del cliente.
- Seguimiento visual según el estado retornado por el backend.
- Consulta de pedidos asignados o disponibles para el repartidor.
- Actualización persistente de estados de entrega mediante la API.
- Estados de carga, error, reintento y listas vacías.

## Ejecución

1. Inicia el backend Flask siguiendo las instrucciones de su repositorio y comprueba que `http://127.0.0.1:5000/api/health` responda correctamente.
2. Desde este proyecto Flutter, instala las dependencias:

```bash
flutter pub get
```

3. Ejecuta la aplicación web indicando la URL del backend:

```bash
flutter run -d chrome \
  --dart-define=API_BASE_URL=http://127.0.0.1:5000
```

Para Android Emulator se puede utilizar la misma variable con una URL accesible desde el emulador, por ejemplo `http://10.0.2.2:5000`.

## Credenciales de demostración

Cliente:

```text
cliente@foodplease.cl
Cliente123!
```

Repartidor:

```text
repartidor@foodplease.cl
Repartidor123!
```

## Tecnología

- Flutter y Dart.
- Material 3.
- Paquete `http`.
- API REST Flask con JWT.
- SQLite en el backend.

## Limitaciones del MVP

- El mapa de seguimiento es una simulación visual.
- No procesa pagos reales.
- No implementa notificaciones push.
- No utiliza GPS ni geolocalización real.
- La sesión no persiste después de cerrar la aplicación.
- No utiliza servicios productivos externos.
