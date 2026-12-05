# Agente de quackcode-mobile
Trabajar solo en este repositorio. Leer README y contratos globales. Implementar clientes Dio separados, refresh coordinado, navegación protegida y widgets de los ocho tipos. No calcular recompensas definitivas localmente.
Estructura objetivo: lib/{core,features}; features/{auth,courses,lessons,practice,notes,library,profile,admin}; cada feature con presentation, application, domain, data; test/; integration_test/; assets/
Verificar: flutter analyze; flutter test; flutter build apk. No declarar pruebas ejecutadas si no existen. Crear lockfile y configuración propios. No compartir imports con otros repositorios. Registrar cambios de contrato y probar integración por HTTP o SQL según corresponda.
