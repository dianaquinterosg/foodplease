# FoodPlease

FoodPlease es un MVP móvil de una plataforma de delivery de alimentos. La aplicación demuestra, mediante mockups de alta fidelidad e interacciones locales, los recorridos principales de un cliente y un repartidor.

### Funcionalidades implementadas

- Selección de flujo cliente o repartidor.
- Exploración de restaurantes y menú de Urban Burger.
- Creación y resumen de un pedido simulado.
- Historial de pedidos activos y anteriores.
- Seguimiento visual del pedido con mapa conceptual y timeline.
- Consulta de pedidos disponibles para el repartidor.
- Actualización simulada del estado de una entrega.

### Alcance del MVP

- Utiliza exclusivamente datos mock almacenados en memoria.
- No posee backend ni realiza llamadas HTTP.
- No procesa pagos reales.
- No utiliza geolocalización ni mapas reales.
- El mapa de seguimiento es una simulación visual construida con widgets Flutter.
- La integración entre la aplicación móvil y una plataforma web corresponde a una evolución futura del sistema.

### Ejecución

```bash
flutter pub get
flutter run -d chrome
```

### Tecnología

- Flutter
- Dart
- Material 3
