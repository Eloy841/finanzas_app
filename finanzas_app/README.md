# Mis finanzas (Flutter + Hive)

**Autor:** Eloy M. Toledo De Jesus
**Curso:** COMP2850 Mobile Computing · Sección: 67609
**Propósito:** aplicación educativa para registrar ingresos y gastos, consultar movimientos, definir un presupuesto mensual y ver reportes por categoría. Los datos se guardan localmente con Hive y la app no necesita cuentas, servicios externos ni conexión.

## Funciones implementadas
- Registrar, consultar, editar y eliminar movimientos (la eliminación pide confirmación).
- Historial con búsqueda por descripción o categoría y filtros por tipo y categoría.
- Categorías personalizadas (no se permiten duplicados ni el nombre reservado "Todas").
- Presupuesto mensual con límite, gastado, disponible o exceso y barra de progreso.
- Reportes de gastos por categoría y comparación con el mes anterior.
- Selector de mes que afecta las cuatro secciones.

## Reglas de negocio
- Una sola moneda: USD, sin conversiones.
- Cantidades positivas con hasta 2 decimales (coma o punto; sin separador de miles).
- El dinero se almacena como enteros en centavos ($12.35 se guarda como 1235).
- El importe siempre es positivo; el tipo (ingreso o gasto) determina su efecto en el balance.
- El balance mostrado es el del mes (ingresos − gastos), no un saldo acumulado.
- Solo los gastos consumen presupuesto; si se supera, la app avisa y permite seguir.
- El presupuesto se guarda por año y mes; un mes sin presupuesto muestra un mensaje y no divide entre cero.

## Versiones y plataforma probada
- Flutter: 3.47.5
- Dart: 3.13.4
- Equipo: HP Laptop (Windows)
- Plataforma probada: **Chrome (Flutter web, localhost)**. No se logro correr por un emulador o telefono propio

## Cómo ejecutarlo desde un clon limpio
```bash
git clone https://github.com/Eloy841/finanzas-app.git
cd finanzas-app
flutter pub get
flutter run
```
Para Chrome: `flutter run -d chrome`.

## Estructura del proyecto
```
lib/
  main.dart            inicia Hive, abre las cajas y lanza la app
  domain.dart          modelo Movement y cálculos (centavos, totales, categorías)
  store.dart           repositorio FinanceStore (único acceso a Hive)
  home.dart            Inicio, Historial, Presupuesto y Reportes
  movement_form.dart   formulario para crear y editar
test/                  pruebas de dominio, repositorio y widgets
docs/                  entorno, pruebas manuales, reflexión y capturas
```

**Cajas Hive**
- `movements_v1`: claves enteras autogeneradas → mapas de movimientos.
- `settings_v1`: lista de categorías y presupuestos (`budget:AAAA-MM` → centavos).

## Comprobaciones
```bash
dart format lib test
flutter analyze
flutter test
```
Resultados reales:
dart format lib test:Formatted lib\domain.dart
Formatted lib\home.dart
Formatted lib\main.dart
Formatted lib\movement_form.dart
Formatted lib\store.dart
Formatted test\widget_test.dart
Formatted 6 files (6 changed) in 0.12 seconds.
flutter analyze: Analyzing finanzas_app...                                               
No issues found! (ran in 5.0s)
flutter test: 00:08 +1: All tests passed!  

## Capturas
Los archivos que dicen Prueba de codigo corriendo

## Limitaciones y mejoras futuras
- No hay sincronización, respaldo ni cifrado; los datos viven solo en el dispositivo o navegador.
- Las categorías no se renombran ni se eliminan.
- [Una mejora propia: exportar a CSV, gastos recurrentes, varias cuentas…]

## Créditos y fuentes
- Código base: material de referencia del curso (tutorial de finanzas personales con Flutter y Hive).
- Paquetes: hive 2.2.3 y hive_flutter 1.1.0.
- Ayuda utilizada: Ayuda resibida del la AI de Claude para arreglar problemas en codigo y lograr ver si podia correr la app en un emulador

## Video y versión evaluable
- Video: https://youtu.be/PPY6Fr8XV3Y
- Etiqueta de entrega: v1.0.0