# Polin — Gestor de Tiempos para Juegos Mecánicos

Aplicación móvil (Flutter/Dart) diseñada para la operación de juegos mecánicos, en este caso un **trampolín**.

## ¿Por qué existe esta app?

En el negocio suben muchos niños al trampolín de forma continua. Hasta ahora, la organización de **quién sube y cuándo debe bajarse** se llevaba en una **libreta**, un método ineficiente que provoca errores y confusiones.

**Polin digitaliza ese control**: gestiona el tiempo de uso de cada cliente (niño), regula sus descansos y genera un corte de caja exacto al finalizar el turno del trabajador. Funciona **100% offline** (base de datos local), sin depender de internet.

> **En pocas palabras:** es un *gestor de tiempo de clientes*. Lleva el control de cuántos niños subieron, a qué hora, en qué turno del operador, y cuándo le toca bajarse a cada uno.

---

## 1. Flujo Operativo

### A. Inicio de turno (Login)
1. El trabajador abre la app.
2. Ingresa su **nombre** y presiona **"Iniciar Turno"**.
3. La app registra la hora exacta de inicio y el nombre del operador.

### B. Panel de operación
1. Con el turno activo, el trabajador ve el panel principal.
2. Primero establece **el precio** y **el tiempo de duración** del acceso.
3. Presiona el botón grande **"Registrar"** para registrar cada niño que sube.
4. Se abre un formulario con datos **temporales** para identificar al niño (género, prenda superior, prenda inferior, color, descripción).
5. Al confirmar, aparece una **tarjeta con cuenta regresiva** y los datos del niño (ej: *Niño, Playera azul, Pantalón negro*).
6. Cuando el tiempo llega a `00:00`, la tarjeta pasa a estado de **alerta**.
7. El trabajador toca la tarjeta, revisa los detalles y presiona **"Liberar"** cuando el niño se baja. La tarjeta desaparece de la pantalla principal, pero el registro queda guardado para el corte.

### C. Cierre de turno y corte de caja
1. Al terminar, el trabajador presiona **"Cerrar Turno"**.
2. La app registra la hora de finalización.
3. Se muestra un **Resumen de Corte** en pantalla completa (para mostrárselo al dueño):
   - Nombre del trabajador.
   - Hora de inicio / hora de cierre.
   - Total de registros (niños) procesados en el turno.
   - Total de dinero a entregar (total de registros × precio unitario configurado).

---

## 2. Modelo de datos

### Tabla: `turnos` (sesiones de trabajo)
Define la jornada del trabajador y sirve para auditoría del dueño.

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `id` | String (UUID) | Identificador único |
| `nombre_trabajador` | String | Quién operó el juego |
| `fecha_inicio` | DateTime | Momento exacto de apertura |
| `fecha_fin` | DateTime (nulo) | Momento exacto de cierre |
| `estado` | String | `'activo'` \| `'finalizado'` |

### Tabla: `registros` (accesos de clientes)
Guarda cada entrada generada durante una sesión activa. **Solo persiste lo importante**: quién/turno/hora/estado. Los datos de identificación (ropa, género, color, descripción) son **temporales** y no se guardan en la BD — solo sirven para que el trabajador sepa qué niño debe bajar.

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `id` | String (UUID) | Identificador único |
| `turno_id` | Foreign Key | Turno al que pertenece el registro |
| `fecha_hora_entrada` | DateTime | Momento de creación |
| `estado` | String | `'en_curso'` \| `'terminado'` |

### Script SQL de inicialización

```sql
-- Crear tabla de turnos
CREATE TABLE turnos (
  id TEXT PRIMARY KEY,
  nombre_trabajador TEXT NOT NULL,
  fecha_inicio TEXT NOT NULL,
  fecha_fin TEXT,
  estado TEXT NOT NULL
);

-- Crear tabla de registros vinculada al turno
CREATE TABLE registros (
  id TEXT PRIMARY KEY,
  turno_id TEXT NOT NULL,
  fecha_hora_entrada TEXT NOT NULL,
  estado TEXT NOT NULL,
  FOREIGN KEY (turno_id) REFERENCES turnos (id) ON DELETE CASCADE
);
```

---

## 3. Lógica de negocio y UI/UX

- **Constantes configurables (frontend):**
  - `TIEMPO_POR_TURNO` = 0 minutos (configurable en código).
  - `PRECIO_POR_BOLETO` = $X (configurable en código).
- **Temporizadores:** las tarjetas en la pantalla principal se actualizan segundo a segundo de manera independiente, sin bloquear el rendimiento (Streams, ValueNotifiers o manejo de estado eficiente).
- **Diseño para campo:**
  - Interfaz de alto contraste (pensada para exteriores/luz del sol).
  - Botones grandes (touch targets amplios) para evitar toques accidentales por prisa.
  - La pantalla principal solo muestra los registros con estado `'en_curso'`.

---

# Especificación de Diseño Fase 2: Offline-First, Autenticación y Sincronización (Supabase)

## Contexto del Cambio
La aplicación pasará de ser un sistema puramente local a una arquitectura **Offline-First**. Funcionará sin internet almacenando los datos en SQLite, pero se sincronizará con una base de datos en la nube (Supabase) cuando haya conexión. 

Para lograr esto sin mezclar la información de los trabajadores ni perder datos, se reestructuran los modelos de datos y la lógica de identidad.

---

## 1. Lógica de Identidad (Manejo de Usuarios)
El sistema ahora soporta dos tipos de sesión (Con Google y Sin Google), y cambia la forma en que identifica quién generó cada registro.

* **El Nombre es solo Amabilidad (Display Name):** El campo `nombre_trabajador` que el usuario escribe manualmente al abrir el turno pasa a ser un simple dato decorativo/de cortesía. Ya no se usará para agrupar o filtrar el historial.
* **El Verdadero Identificador (`usuario_id`):** Todos los turnos estarán amarrados a un ID interno inmutable. Esto evita que si un trabajador escribe "Juan" un día y "Juanito" otro día, sus cortes de caja se separen.
  * **Si el usuario inicia sesión con Google:** `usuario_id` = El UID proporcionado por Supabase Auth.
  * **Si el usuario opera offline/sin cuenta:** `usuario_id` = Un UUID único generado por el dispositivo al instalar la app (`ID_Local`). Así, todos los turnos hechos en ese celular pertenecerán al mismo identificador, sin importar qué nombre escriban.

### Implementación del ID Local (`ID_Local`)
- **Generación:** UUID v4 generado una sola vez al primer inicio de la app.
- **Persistencia:** Almacenado en `shared_preferences` con la clave `'device_id'`.
- **Ciclo de vida:** Se genera una vez y se reutiliza en todas las sesiones. Se pierde solo si el usuario borra los datos de la app o reinstala (aceptable para el contexto del negocio).
- **Paquetes necesarios:** `shared_preferences` (ya dependencia del proyecto), `uuid` (ya dependencia del proyecto).

---

## 2. Lógica de Sincronización (Offline-First)
### Estrategia: Bandera de estado `sincronizado`
Para que el puente entre SQLite y Supabase funcione correctamente, se implementa una "bandera" de estado en todas las tablas:

* **Columna `sincronizado`:** Entero emulando un booleano en SQLite.
  * `0` (Falso): El registro fue creado offline y solo existe en este celular. Debe subirse a la nube.
  * `1` (Verdadero): El registro ya fue enviado y confirmado por Supabase.

### Cuándo se sincroniza
La sincronización **solo se ejecuta después de que el turno se cierra**. No se realiza durante un turno activo para evitar:
- Envíos parciales si la conexión falla a mitad del turno.
- Conflictos con registros que todavía están cambiando (se están creando o liberando).

**Flujo de sincronización:**
1. El operador cierra el turno → `_cerrarTurno()` se ejecuta.
2. Se verifica si hay conexión a internet.
3. Si hay conexión: se leen todos los registros del turno con `sincronizado == 0` y se envían a Supabase uno por uno.
4. Si la subida es exitosa → se actualiza `sincronizado = 1` en la BD local.
5. Si falla → el registro queda con `sincronizado = 0` y se reintentará la próxima vez que se detecte conexión.
6. Si no hay conexión: los datos quedan pendientes para la próxima sincronización.

---

## 3. Estructura de Modelos / Tablas (Actualización)

Las tablas locales en SQLite se deben migrar para incluir los nuevos campos (`usuario_id` y `sincronizado`).

### Tabla: `turnos` (Sesiones de Trabajo)
| Columna | Tipo SQLite | Descripción / Lógica |
| :--- | :--- | :--- |
| `id` | `TEXT` | Primary Key (UUID del turno). |
| `usuario_id` | `TEXT` | **[NUEVO]** UID de Google Auth o Device UUID local. |
| `nombre_trabajador` | `TEXT` | Nombre de cortesía ingresado en pantalla. |
| `fecha_inicio` | `TEXT` | Timestamp ISO8601 de apertura. |
| `fecha_fin` | `TEXT` | Timestamp ISO8601 de cierre (puede ser nulo). |
| `estado` | `TEXT` | `'activo'` o `'finalizado'`. |
| `sincronizado` | `INTEGER` | **[NUEVO]** `0` = No subido, `1` = Subido a la nube. (Default: 0). |

### Tabla: `registros` (Boletos / Clientes)
| Columna | Tipo SQLite | Descripción / Lógica |
| :--- | :--- | :--- |
| `id` | `TEXT` | Primary Key (UUID del registro). |
| `turno_id` | `TEXT` | Foreign Key (Vinculado a `turnos.id`). |
| `fecha_hora_entrada` | `TEXT` | Timestamp ISO8601 de creación. |
| `estado` | `TEXT` | `'en_curso'` o `'terminado'`. |
| `sincronizado` | `INTEGER` | **[NUEVO]** `0` = No subido, `1` = Subido a la nube. (Default: 0). |

### Tabla Supabase (PostgreSQL)
Las tablas en Supabase serán las mismas tablas `turnos` y `registros` con los mismos campos, garantizando consistencia entre local y nube.

---

## 4. Decisiones Técnicas

| Decisión | Elección | Justificación |
|----------|----------|---------------|
| Identificación sin Google | `uuid` + `shared_preferences` (Opción A) | Ya se tienen las dependencias, simple, funciona para el contexto familiar del negocio. |
| Identificación con Google | Supabase Auth UID | Proporcionado directamente por Supabase al autenticar. |
| Estrategia de sync | Bandera `sincronizado` 0/1 | Simple y suficiente para el volumen de datos del negocio. |
| Cuándo sincronizar | Solo después de cerrar turno | Evita envíos parciales y conflictos con registros activos. |
| Migración SQLite | `onUpgrade` en `DatabaseHelper` | Maneja la actualización de esquema al agregar nuevas columnas. |

---

## 5. Instrucciones de Desarrollo para la IA
Desarrollar la Fase 2 siguiendo este orden estricto para no romper la app:

1. **Paso 1 (Actualización Local):** Modificar las clases de los modelos en Dart (`Turno` y `Registro`) y los scripts de SQLite para incluir `usuario_id` y `sincronizado`. Implementar la generación y guardado (vía `shared_preferences`) del UUID del dispositivo.
2. **Paso 2 (Autenticación):** Integrar `supabase_flutter` y configurar el inicio de sesión con Google. Si el usuario se loguea, usar su ID de Supabase en lugar del UUID del dispositivo.
3. **Paso 3 (Sincronización):** Crear el servicio que detectará la conexión a internet, leerá los registros locales donde `sincronizado == 0` (solo de turnos finalizados), los enviará mediante la API de Supabase, y actualizará la bandera local a `1`.


### Crear apk:  

1. **Pruebas rapidas:**
  flutter build apk --debug
2. **Version final:**
  flutter build apk --release