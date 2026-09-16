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

## 4. Siguientes pasos (Fase 2: sincronización)

> Una vez validada la fase "App Local", sin errores de cálculo y funcional en los dispositivos de los trabajadores, se implementará la **Fase 2**:

- Se agregará una bandera `sincronizado` (booleano) a las tablas locales.
- Se implementará una conexión a backend (API / base de datos en la nube).
- La app enviará automáticamente los turnos finalizados al servidor cuando haya conexión, bajo un modelo **"Offline-First"**.