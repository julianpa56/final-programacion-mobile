# Guion de Demostración — Control Dólar e Inversiones

Este documento detalla el paso a paso ordenado para presentar y defender la aplicación ante la cátedra, demostrando el cumplimiento riguroso de cada requerimiento funcional, técnico y de arquitectura.

---

## 📋 Resumen del Escenario de Prueba

- **Aplicación:** Control Dólar e Inversiones (`dolar_app`)
- **Modo de Ejecución:** Emulador Android o Dispositivo Físico (`flutter run --release` o instalando el APK generado en `build/app/outputs/flutter-apk/app-release.apk`).
- **Características Clave:**
  - Consentimiento explícito de conexión en primer arranque (privacidad y control).
  - Autenticación local simulada (BCrypt en isolate secundario + JWT HS256 local con vigencia de 2 horas).
  - Consulta y visualización de cotizaciones en tiempo real vía DolarApi.com con auto-refresco y pausa en background.
  - Modo offline transparente: detección de conectividad y uso de respaldos persistidos en SQLite (Drift).
  - Registro de operaciones (compra/venta) con costo promedio ponderado, validación de stock y detección de inconsistencias por borrado.
  - Cartera e Inversiones: tenencias activas, valor de mercado, ganancia no realizada y ganancia realizada.
  - Dashboard analítico con KPIs y 3 gráficos vectoriales con `fl_chart`.

---

## 🎬 Paso a Paso de la Demostración

### Paso 1: Primer Arranque y Consentimiento de Red
1. Abrir la aplicación por primera vez (o tras borrar datos de la app).
2. **Observar:** Se presenta de forma obligatoria la pantalla de **Consentimiento de conexión**.
3. **Puntos a destacar ante los evaluadores:**
   - La app respeta la privacidad: no realiza ninguna llamada a internet antes de que el usuario lo autorice explícitamente.
   - Informa con total transparencia que el único endpoint consultado es `https://dolarapi.com/v1/dolares`.
   - Si se deniega el permiso, la app continúa operativa en **Modo Offline** utilizando datos de respaldo locales.
4. Presionar el botón **"Permitir conexión a DolarApi.com"**.

---

### Paso 2: Autenticación Local Simulada
1. Tras otorgar consentimiento, el `AuthGuard` redirige automáticamente a la pantalla de **Iniciar Sesión**.
2. Tocar el enlace **"¿No tenés cuenta? Registrate acá"**.
3. En la pantalla **Crear cuenta local**:
   - Ingresar un nombre: `Julián Inversor`.
   - Ingresar un email: `julian@facultad.edu.ar`.
   - Ingresar una contraseña válida: `clave123` (validada entre 6 y 72 caracteres según el límite nativo de BCrypt).
4. Presionar **"Registrarme"**.
5. **Puntos a destacar:**
   - El hash BCrypt se calcula en un **Isolate secundario** (`compute`) para garantizar que la UI no sufra frames caídos ni bloqueos.
   - Se genera una clave secreta simétrica de 256 bits única por dispositivo, almacenada en `FlutterSecureStorage` (KeyStore en Android / Keychain en iOS).
   - Se emite un token JWT firmado con HS256 local con vigencia estricta de 2 horas.
   - El inicio de sesión es automático tras registrarse.

---

### Paso 3: Dashboard Principal y Cotizaciones en Vivo
1. El usuario aterriza en el **Dashboard**:
   - Saludo personalizado: *"Hola, Julián"*.
   - Badge de origen: **"En vivo (API)"** en color verde.
   - Tarjetas de KPIs iniciales: Total Invertido ($0,00), Valor de Mercado ($0,00), Ganancia No Realizada ($0,00) y Ganancia Realizada ($0,00).
   - Cotizaciones de referencia rápida: Dólar Blue y Dólar Oficial.
2. Navegar a la pestaña **"Cotizaciones"** (segundo ícono de la barra inferior):
   - Se observa el listado completo de tipos de cambio (Oficial, Blue, Bolsa/MEP, CCL, Tarjeta, Mayorista, Cripto).
   - Para cada casa se muestra: Precio de Compra, Precio de Venta y el **Spread cambiario** (diferencia monetaria y porcentual).
   - Cada cotización exhibe el chip verde **"En vivo (API)"** con la hora exacta de la última actualización.
3. **Demostración de ciclo de vida:**
   - Explicar a la cátedra que la pantalla cuenta con auto-actualización cada 10 segundos, pero implementa `WidgetsBindingObserver` para suspender el temporizador cuando la app pasa a segundo plano, ahorrando batería y datos.

---

### Paso 4: Carga de Datos Históricos de Ejemplo (Demo)
1. Navegar a la pestaña **"Histórico"** (tercer ícono).
2. Si aún no hay capturas acumuladas, presionar el botón **"Cargar datos de ejemplo (48 hs)"**.
3. **Observar:**
   - Se genera una curva histórica realista de 48 horas con fluctuaciones de mercado y la bandera `esDemo = true` en SQLite.
   - Cambiar entre los selectores de rango temporal: `6 h`, `24 h`, `48 h`, `7 días`.
   - Cambiar entre casas de dólar (Blue, MEP, Oficial, CCL). El gráfico de líneas (`fl_chart`) se redibuja suavemente con tooltips interactivos al tocar los puntos.

---

### Paso 5: Registro de Operaciones y Validación de Stock
1. Navegar a la pestaña **"Operaciones"** (cuarto ícono).
2. Presionar el botón flotante **"+ Nueva operación"**:
   - **Operación 1 (Compra Blue):**
     - Seleccionar Tipo: **Compra**.
     - Seleccionar Tipo de dólar: **Dólar Blue**.
     - Tocar el botón **"Precio actual"**: el campo Precio se autocompleta con la cotización de venta del mercado en ese momento.
     - Ingresar Cantidad: `1.000` USD.
     - Presionar **"Registrar operación"**.
   - **Operación 2 (Segunda compra a distinto precio para demostrar costo ponderado):**
     - Registrar otra Compra de `500` USD a `$ 1.400,00`.
3. **Validación de Regla de Negocio (Intento de Venta sin Stock):**
   - Presionar **"+ Nueva operación"**.
   - Seleccionar Tipo: **Venta**.
   - Seleccionar Casa: **Dólar Blue**.
   - Ingresar Cantidad: `2.000` USD (tenemos solo 1.500 USD).
   - Intentar guardar: **Observar** el mensaje de validación en rojo:
     > *"No tenés suficiente stock para vender. Stock disponible: 1.500,00 USD."*
4. **Venta Exitosa:**
   - Corregir la cantidad a `500` USD a un precio de `$ 1.500,00`.
   - Guardar la operación.

---

### Paso 6: Verificación de Inversiones y Fórmulas Financieras
1. Navegar a la pestaña **"Inversiones"** (quinto ícono).
2. **Observar la tarjeta de Dólar Blue:**
   - **Cantidad en cartera:** `1.000,00 USD`.
   - **Costo Promedio Ponderado:** calculado al centavo exacto sin errores de coma flotante (usando la clase inmutable `Dinero` con aritmética entera y redondeo half-up oficial).
   - **Valor de mercado actual:** `1.000 USD × Precio de compra actual`.
   - **Ganancia / Pérdida no realizada:** diferencia entre el valor de mercado y el costo ponderado restante.
3. Volver a la pestaña **"Dashboard"**:
   - El gráfico de **Distribución de Inversión** (torta) muestra el porcentaje de cartera por tipo de dólar.
   - El gráfico de **Compras vs Ventas por Día** (barras) compara los flujos en pesos de cada jornada.
   - El gráfico de **Resultado Acumulado Realizado** (línea) muestra la ganancia neta consolidada tras la venta realizada.

---

### Paso 7: Alerta de Inconsistencia por Borrado
1. Volver a la pestaña **"Operaciones"**.
2. Intentar eliminar la primera compra de 1.000 USD (la cual sustentó la venta posterior de 500 USD).
3. **Observar:** El sistema detecta automáticamente la inconsistencia temporal y abre un diálogo modal de advertencia:
   > *"Advertencia de inconsistencia: Eliminar esta compra dejará ventas posteriores sin stock suficiente: Venta de 500,00 USD quedaría con stock negativo."*
4. Cancelar el borrado para mantener la integridad de la cartera.

---

### Paso 8: Simulación de Modo Offline y Respaldo Local
1. Tocar el ícono de **Ajustes** (engranaje en la esquina superior derecha del Dashboard).
2. En la sección Conectividad:
   - Desactivar el interruptor **"Conexión a DolarApi.com"** (o poner el teléfono en modo avión).
3. Regresar al Dashboard o a Cotizaciones:
   - Aparece de inmediato el banner ámbar:
     > *"Modo sin conexión: mostrando cotizaciones de respaldo guardadas localmente."*
   - Las cotizaciones cambian su badge a **"Respaldo (Offline)"** en color naranja, manteniendo la fecha y hora de la última captura persistida en SQLite.
   - La app sigue funcionando con total fluidez para consultar tenencias, registrar operaciones y ver gráficos históricos.
4. Volver a Ajustes y activar nuevamente la conexión: la app se reconecta automáticamente y refresca las cotizaciones en vivo.

---

### Paso 9: Cierre de Sesión y Aislamiento Multiusuario
1. En **Ajustes**, presionar el botón rojo **"Cerrar sesión"**.
2. La app borra el token JWT de `FlutterSecureStorage` y el `AuthGuard` vuelve a mostrar el login.
3. Registrar un segundo usuario (`otro@facultad.edu.ar`):
   - Al ingresar, sus operaciones, cartera y tenencias están completamente en cero, demostrando el estricto aislamiento por `usuarioId` en la base de datos SQLite.

---

## ✅ Lista de Cotejo para la Cátedra

| Requerimiento | Estado | Archivo de Referencia |
| :--- | :---: | :--- |
| **Arquitectura por capas limpia** | Cumplido | `lib/core/`, `lib/domain/`, `lib/data/`, `lib/application/`, `lib/presentation/` |
| **Persistencia SQLite con Drift** | Cumplido | `lib/data/db/app_database.dart` |
| **Sin backend propio (Offline-First)** | Cumplido | 100% de la lógica reside en el dispositivo |
| **API única DolarApi.com con timeout**| Cumplido | `lib/data/datasources/dolar_api_client.dart` (timeout 5s) |
| **Consentimiento de red obligatorio** | Cumplido | `lib/presentation/consentimiento/consentimiento_screen.dart` |
| **Autenticación local BCrypt + JWT** | Cumplido | `lib/data/datasources/hash_service.dart` + `jwt_service.dart` |
| **BCrypt en Isolate secundario** | Cumplido | `compute(hashPassword, ...)` en Isolate |
| **Manejo monetario sin floating-point**| Cumplido | `lib/core/dinero.dart` (enteros en centavos y half-up) |
| **Costo promedio ponderado exacto** | Cumplido | `lib/domain/cartera/cartera_calculator.dart` |
| **Validación de stock en ventas** | Cumplido | `StockInsuficienteException` con mensaje amigable |
| **Detección de inconsistencias** | Cumplido | `validarConsistenciaTrasBorrado(...)` |
| **3 gráficos vectoriales interactivos**| Cumplido | `lib/presentation/dashboard/dashboard_screen.dart` (`fl_chart`) |
| **Análisis estático sin problemas** | Cumplido | `flutter analyze` reporta 0 issues (modo estricto) |
| **Suite de pruebas automatizadas** | Cumplido | 62 tests unitarios, de repositorios y de widgets en verde |
| **APK Release compilado** | Cumplido | `build/app/outputs/flutter-apk/app-release.apk` |

