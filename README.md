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
- Catálogo y teoría conectados a Learning API; la ruta inscribe al usuario y muestra lecciones disponibles, completadas y bloqueadas.
- `true_false` conserva el tipo booleano definido en el contrato de la API.

Los permisos de administrador se verifican en Auth y Learning API; ocultar o mostrar acciones en la app no reemplaza esos controles del servidor.

## Configuración local

Usa `--dart-define=AUTH_BASE_URL=...` y `--dart-define=LEARNING_BASE_URL=...` al compilar. Deben ser las URLs base HTTPS de cada API, sin `/v1`; los clientes agregan el prefijo. Los valores por defecto apuntan al emulador Android (`10.0.2.2:3001` y `10.0.2.2:3002`). Nunca pongas `DATABASE_URL` ni secretos de servicio en Flutter.

## Comandos de mantenimiento

- `flutter analyze`
- `flutter test`
- `flutter build apk --dart-define=AUTH_BASE_URL=... --dart-define=LEARNING_BASE_URL=...`

La plataforma Android está incluida. Para preparar una APK de demostración contra servicios locales, inicia PostgreSQL, aplica migraciones y semillas, levanta Auth en el puerto 3001 y Learning en el 3002; luego compila con `flutter build apk --debug`. Para una APK que use Railway, entrega las dos URLs HTTPS con `--dart-define`.

La prueba de widget de `true_false` comprueba que la respuesta se emite como booleano. En el entorno de desarrollo actual, Flutter no puede abrir el socket local requerido por `flutter test`, Gradle no puede determinar una IP disponible para compilar y aún no se han configurado URLs públicas de Railway. La verificación de integración contra servicios desplegados queda pendiente.
