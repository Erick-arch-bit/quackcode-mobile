# quackcode-mobile

Aplicación Flutter en español para aprender programación. Este repositorio es independiente y consume Auth API y Learning API por HTTP; no se conecta directamente a PostgreSQL.

## Stack

- Flutter / Dart
- Dio para los clientes HTTP
- GoRouter para navegación
- `flutter_secure_storage` para tokens
- `shared_preferences` para la preferencia de tema

## Funciones presentes

- Registro y login contra Auth API.
- Estructura de catálogo y práctica en las fases anteriores; el flujo móvil completo de lecciones aún requiere integración de extremo a extremo.
- CRUD de apuntes propios, con validación de título y contenido.
- Biblioteca de conceptos con búsqueda y filtro por curso.
- Perfil editable con estadísticas y logros del servidor.
- Administración de cursos, unidades, lecciones, preguntas y conceptos para usuarios con rol admin; incluye vista previa y publicación/archivo de cursos.
- Tema claro, oscuro o del dispositivo, guardado localmente.
- Navegación con etiquetas, tamaños táctiles Material y estados de carga, error y vacío en las pantallas nuevas.

Los permisos de administrador se verifican en Auth y Learning API; ocultar o mostrar acciones en la app no reemplaza esos controles del servidor.

## Configuración local

Usa `--dart-define=AUTH_BASE_URL=...` y `--dart-define=LEARNING_BASE_URL=...` al compilar. Los valores por defecto apuntan al emulador Android (`10.0.2.2:3001` y `10.0.2.2:3002`). Nunca pongas `DATABASE_URL` ni secretos de servicio en Flutter.

## Comandos de mantenimiento

- `flutter analyze`
- `flutter test`
- `flutter build apk --dart-define=AUTH_BASE_URL=... --dart-define=LEARNING_BASE_URL=...`

El análisis estático se ejecutó durante el avance de la fase 8. Las pruebas y la compilación de APK no se ejecutaron en esta fase. La navegación de catálogo/lecciones y la integración completa de extremo a extremo aún requieren verificación contra ambos servicios.
