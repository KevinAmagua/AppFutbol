# Historia de Usuario 1: Ver partidos del día actual

## 1. Descripción de la Historia
* **ID:** HU-01
* **Título:** Ver partidos del día actual
* **Como:** usuario
* **Quiero:** abrir la app y que se muestren los partidos automáticamente del día actual de las ligas disponibles
* **Para:** ver de forma inmediata qué encuentros están programados sin necesidad de configurar nada.

---

## 2. Contrato de Criterios de Aceptación (Inmutables)

### Escenario 1: Partidos programados para el día actual
* **Dado que** la app se inicia y la fecha actual corresponde a un día con partidos en alguna de las ligas disponibles,
* **Cuando** el *home screen* termina de cargar,
* **Entonces** se muestra una lista con los partidos del día **agrupados por liga**, cada uno con:
  * El **nombre de los equipos local y visitante**.
  * El **marcador** o el indicador **"vs"** si el partido aún no ha comenzado.
  * La **hora de inicio en hora local** del dispositivo.

### Escenario 2: No hay partidos para el día actual
* **Dado que** la app se inicia y la fecha actual no tiene partidos programados en ninguna de las ligas disponibles,
* **Cuando** la llamada a la API se completa exitosamente (lista vacía),
* **Entonces** se muestra el mensaje exacto `"No hay partidos programados en esta fecha"` en el **centro de la pantalla**.

### Escenario 3: La API no responde o devuelve error
* **Dado que** la app intenta cargar los partidos del día,
* **Cuando** falle la llamada a la API por cualquier razón (error de red, timeout, código HTTP 4xx/5xx, etc.),
* **Entonces**:
  1. Se muestra al usuario un **mensaje de error comprensible** en la pantalla.
  2. El **detalle técnico** (tipo de error y código de estado HTTP, si existe) se **registra en consola** (`debugPrint` / `print`) para que el desarrollador pueda diagnosticarlo.

### Escenario 4: La app está cargando
* **Dado que** la app inició la llamada a la API,
* **Cuando** la petición está en curso y aún no hay respuesta (`ConnectionState.waiting`),
* **Entonces** se muestra un **indicador de carga circular** (`Center(child: CircularProgressIndicator())`) en el **centro de la pantalla**.

---

## 3. Estructura de Carpetas Obligatoria (Clean Architecture + Vertical Slicing)

```text
lib/
├── core/
│   ├── constants/
│   │   └── api_constants.dart               # Base URL, endpoints y token/header de football-data.org
│   ├── error/
│   │   └── failures.dart                    # Clases de excepción/fallo con tipo de error y statusCode
│   └── network/
│       └── dio_client.dart                  # Instancia configurada de Dio (BaseOptions, headers, timeouts)
│
├── features/
│   └── daily_matches/                       # Vertical Slice para listado de partidos (HU-01 / HU-02)
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── match_entity.dart        # Entidad pura del partido (equipos, marcador/estado, hora, liga)
│       │   │   └── league_matches_group.dart # Entidad para agrupar partidos por liga
│       │   ├── repositories/
│       │   │   └── daily_matches_repository.dart # Interfaz abstracta
│       │   └── usecases/
│       │       └── get_matches_by_date_usecase.dart # Caso de uso que obtiene y agrupa por liga los partidos de una fecha
│       ├── data/
│       │   ├── datasources/
│       │   │   └── daily_matches_remote_datasource.dart # Petición GET /matches?dateFrom=YYYY-MM-DD&dateTo=YYYY-MM-DD con Dio
│       │   ├── models/
│       │   │   └── match_model.dart         # Mapeo JSON -> MatchEntity (conversión UTC a hora local)
│       │   └── repositories/
│       │       └── daily_matches_repository_impl.dart # Implementación del repositorio + log técnico en consola en caso de error
│       └── presentation/
│           ├── pages/
│           │   └── daily_matches_page.dart  # Home Screen usando FutureBuilder (carga, error, vacío, lista agrupada)
│           └── widgets/
│               ├── league_section_widget.dart # Encabezado de liga + lista de sus partidos
│               └── match_card_widget.dart     # Fila/tarjeta con equipo local, marcador o "vs", equipo visitante y hora local
│
└── main.dart                                # Inicialización de dependencias y carga directa de DailyMatchesPage
```

---

## 4. Notas Técnicas Específicas para HU-01
1. **Fecha actual:** Obtener la fecha local actual del dispositivo en formato `YYYY-MM-DD` para consultar la API (`dateFrom` y `dateTo` iguales al día actual).
2. **Conversión a hora local:** Parsear `utcDate` con `DateTime.parse(utcDate).toLocal()` para formatear y mostrar la hora local (`HH:mm`).
3. **Indicador de marcador vs no iniciado:** Si el partido no ha comenzado (`SCHEDULED` / `TIMED`) o los goles son `null`, mostrar `"vs"`; de lo contrario, mostrar el marcador (ej. `"2 - 1"`).
4. **Estado de carga y errores en `FutureBuilder`:** Cuando `snapshot.connectionState == ConnectionState.waiting`, renderizar exactamente un `CircularProgressIndicator` centrado en pantalla. Al capturar error, registrar en consola el tipo de error y código HTTP y mostrar un mensaje amigable.