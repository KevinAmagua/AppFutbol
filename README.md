# partidos_futbol

A new Flutter project.

## Configurar la API de fútbol

Pega tu clave de football-data.org en el archivo local `.env`:

```env
FOOTBALL_API_KEY=tu_api_key
```

Luego ejecuta `flutter pub get` y `flutter run`. El archivo `.env` está excluido
de Git; no compartas ni subas ese archivo. Flutter lo incluye como asset de la
app, por lo que su contenido puede extraerse del binario instalado. Para
producción, restringe la clave en el proveedor y evita reutilizarla en otros
servicios.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
