# Control Dólar e Inversiones 💵📈

Aplicación móvil desarrollada en **Flutter** para la cátedra de Programación Mobile (Facultad de Ingeniería / Informática). La aplicación permite realizar un seguimiento en tiempo real de las diversas cotizaciones del dólar en Argentina, registrar operaciones de compra y venta multimoneda, calcular el rendimiento de cartera bajo el método contable de **costo promedio ponderado**, y visualizar métricas y gráficos estadísticos avanzados, operando bajo un esquema **offline-first** sin servidor propio.

---

## 🚀 Características Principales

1. **Arquitectura Limpia & Tipado Estricto:**
   - Separación estricta por capas: `core/`, `domain/`, `data/`, `application/` y `presentation/`.
   - Reglas de linter estrictas en `analysis_options.yaml` (`strict-casts`, `strict-inference`, `strict-raw-types`, `avoid_dynamic_calls`), sin uso de `dynamic`.

2. **Privacidad y Consentimiento de Red:**
   - En el primer arranque, la aplicación exige el consentimiento explícito del usuario antes de emitir cualquier petición HTTP.
   - El único servicio externo consultado es la API pública `https://dolarapi.com/v1/dolares` (con timeout de 5 segundos y manejo de fallos).

3. **Autenticación Local Simulada:**
   - Registro y login local sin backend.
   - Hasheo de contraseñas con **BCrypt** (cost factor 10) ejecutado en un **Isolate secundario** (`compute`) para no bloquear el hilo de interfaz de usuario.
   - Firma y verificación de tokens **JWT con HS256 local** mediante una clave simétrica de 256 bits generada y resguardada en `FlutterSecureStorage`.
   - Vigencia estricta de sesión de 2 horas.

4. **Persistencia Local con SQLite (Drift):**
   - Base de datos relacional SQLite utilizando Drift y `sqlite3_flutter_libs` nativas.
   - Tablas para `Usuarios`, `CotizacionesRespaldo`, `HistoricoCotizaciones`, `Operaciones` y `Ajustes`.
   - Relaciones foráneas (`PRAGMA foreign_keys = ON;`) e integridad referencial por `usuarioId`.

5. **Precisión Financiera (Aritmética Entera):**
   - Value Object `Dinero` inmutable que almacena todos los montos en **centavos enteros de 64 bits**, eliminando por completo los errores de redondeo de punto flotante IEEE 754.
   - Redondeo estándar `half-up`: `costoEnCentavos = (cantidad * precio + 50) ~/ 100`.

6. **Reglas de Negocio de Cartera:**
   - Cálculo de **Costo Promedio Ponderado** tras cada compra.
   - Reducción proporcional del costo en ventas parciales y cálculo de **Ganancia/Pérdida Realizada**.
   - Validación de stock disponible: rechaza ventas cuando la cantidad supere las tenencias del usuario.
   - Detección de inconsistencias: alerta al usuario si el borrado de una compra histórica deja sin stock a ventas posteriores.

7. **Dashboard y Gráficos Interactivos (`fl_chart`):**
   - Gráfico de torta (`PieChart`): Distribución porcentual de la cartera por tipo de dólar.
   - Gráfico de barras (`BarChart`): Compras vs. Ventas diarias en pesos argentinos.
   - Gráfico de líneas (`LineChart`): Resultado acumulado neto realizado en el tiempo y evolución histórica de cotizaciones (rangos de 6h, 24h, 48h y 7d).

8. **Modo Offline & Respaldo Automático:**
   - Detección automática del estado de red con `connectivity_plus`.
   - Caché en memoria de 60 segundos para evitar saturación de red.
   - Respaldo persistido en SQLite para permitir la operatoria sin conexión.
   - Generador de datos históricos de demostración (48 horas) etiquetados con `esDemo = true`.

---

## 📂 Estructura del Proyecto

```
dolar_app/
├── android/                  # Configuración nativa Android (minSdkVersion 23, permisos)
├── assets/                   # Recursos visuales
├── lib/
│   ├── app.dart              # Widget raíz MaterialApp, temas claro/oscuro y localización es-AR
│   ├── main.dart             # Punto de entrada, inicialización de Riverpod y SQLite
│   ├── core/                 # Utilidades base del sistema
│   │   ├── dinero.dart       # Value Object Dinero (enteros en centavos) y redondeo half-up
│   │   ├── formato.dart      # Formateadores para moneda ($ y USD) y fechas es-AR
│   │   └── reloj.dart        # Abstracción de reloj inyectable para pruebas de tiempo
│   ├── domain/               # Capa de dominio (entidades y reglas puras, sin Flutter)
│   │   ├── entidades.dart    # Modelos: Usuario, Cotizacion, HistoricoPunto, Operacion, Ajustes
│   │   ├── enums.dart        # Enums: CasaDolar, TipoOperacion, OrigenDato
│   │   └── cartera/          # Lógica financiera pura
│   │       ├── cartera_calculator.dart   # Motor de cálculo de costo promedio ponderado
│   │       ├── estadisticas_cartera.dart # Modelos de agrupación para gráficos
│   │       ├── resumen_cartera.dart      # Resumen consolidado de la cartera
│   │       └── tenencia.dart             # Posición activa por tipo de dólar
│   ├── data/                 # Capa de datos (persistencia, DTOs y repositorios)
│   │   ├── datasources/      # Clientes y servicios externos
│   │   │   ├── almacenamiento_seguro.dart # Abstracción e implementación de SecureStorage
│   │   │   ├── cache_cotizaciones.dart    # Caché volátil con reloj inyectable
│   │   │   ├── clave_firma_service.dart   # Clave secreta simétrica de 256 bits
│   │   │   ├── conectividad_service.dart  # Detección de conectividad online/offline
│   │   │   ├── datos_ejemplo.dart         # Generador de histórico demo (48 hs)
│   │   │   ├── dolar_api_client.dart      # Cliente HTTP para DolarApi.com (timeout 5s)
│   │   │   ├── dolar_api_dto.dart         # DTO y parseo robusto tolerante a nulos
│   │   │   ├── hash_service.dart          # Hashing BCrypt ejecutado en Isolate
│   │   │   ├── jwt_service.dart           # Generador y validador de JWT HS256
│   │   │   └── sesion_storage.dart        # Persistencia de token en secure storage
│   │   ├── db/               # Base de datos local Drift SQLite
│   │   │   ├── app_database.dart          # Conexión, migraciones y DAOs
│   │   │   ├── tablas.dart                # Esquema de tablas relacionales
│   │   │   └── daos/                      # Data Access Objects específicos
│   │   └── repositories/     # Implementación concreta de repositorios
│   ├── application/          # Gestores de estado (Riverpod Notifiers y Providers)
│   │   ├── ajustes_notifier.dart
│   │   ├── auth_notifier.dart
│   │   ├── cartera_notifier.dart
│   │   ├── cotizaciones_notifier.dart
│   │   ├── operaciones_notifier.dart
│   │   └── providers.dart
│   └── presentation/         # Interfaz de usuario (Widgets y Pantallas)
│       ├── ajustes/          # Pantalla de configuración y gestión de demo/offline
│       ├── auth/             # Login, Registro y AuthGuard
│       ├── consentimiento/   # Pantalla de primer arranque para permisos de red
│       ├── cotizaciones/     # Lista en vivo, spreads y actualización automática
│       ├── dashboard/        # KPIs y 3 gráficos analíticos fl_chart
│       ├── historico/        # Curva de cotizaciones, rangos temporales y demo
│       ├── home/             # MainNavigationScreen con NavigationBar (5 pestañas)
│       ├── inversiones/      # Desglose de tenencias y costos ponderados
│       ├── operaciones/      # Listado con filtros, alta y confirmación de borrado
│       └── widgets/          # Banners de conexión y estado vacío reutilizable
├── test/                     # Suite completa de tests unitarios y de widgets
│   ├── core/dinero_test.dart
│   ├── data/datasources/dolar_api_client_test.dart
│   ├── data/datasources/hash_service_test.dart
│   ├── data/datasources/jwt_service_test.dart
│   ├── data/db/app_database_test.dart
│   ├── data/repositories/auth_repository_test.dart
│   ├── data/repositories/cotizaciones_repository_test.dart
│   ├── data/repositories/operaciones_repository_test.dart
│   ├── domain/cartera/cartera_calculator_test.dart
│   ├── presentation/main_navigation_test.dart
│   └── widget_test.dart
└── pubspec.yaml
```

---

## 🛠️ Tecnologías y Paquetes Empleados

- **Flutter SDK:** `^3.47.0` (Dart `^3.13.0`)
- **Gestión de Estado:** `flutter_riverpod: ^3.5.0` (arquitectura basada en `AsyncNotifier` y `Provider` sin generación de código)
- **Persistencia Relacional:** `drift: ^2.35.4`, `drift_flutter: ^0.3.1`, `sqlite3_flutter_libs: ^0.6.0+eol`
- **Criptografía & Seguridad:** `bcrypt: ^1.2.0`, `dart_jsonwebtoken: ^3.4.1`, `flutter_secure_storage: ^10.3.1`
- **Red & Conectividad:** `http: ^1.6.0`, `connectivity_plus: ^7.3.2`
- **Gráficos Interactivos:** `fl_chart: ^1.3.1`
- **Internacionalización:** `intl: any`, `flutter_localizations`

---

## ⚙️ Instrucciones de Instalación y Ejecución

### 1. Clonar el repositorio
```bash
git clone <URL_DEL_REPOSITORIO>
cd dolar_app
```

### 2. Instalar dependencias
```bash
flutter pub get
```

### 3. Ejecutar análisis estático
Para validar que el código respete el 100% de las reglas estrictas de tipado y estilo:
```bash
flutter analyze
```

### 4. Ejecutar la suite completa de pruebas
```bash
flutter test
```
*Total de 62 pruebas automáticas cubriendo la lógica financiera, persistencia SQLite, criptografía en isolates, vigencia de tokens y navegación de widgets.*

### 5. Compilar el APK de Release
```bash
flutter build apk --release
```
El archivo ejecutable se generará en:
`build/app/outputs/flutter-apk/app-release.apk`

---

## 📖 Guion de Demostración

Para ver la secuencia recomendada para presentar la app a la cátedra, consultar el archivo [`DEMO.md`](DEMO.md).
