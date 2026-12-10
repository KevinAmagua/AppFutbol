# Historia de Usuario 3: Ver detalle de un partido

## 1. Descripción de la Historia
* **ID:** HU-03
* **Título:** Ver detalle de un partido
* **Como:** usuario final que revisa los partidos
* **Quiero:** tocar una tarjeta de partido en la lista para navegar a una pantalla con detalle, donde se pueda ver información completa del encuentro como los equipos, el marcador actual, la liga y su país, la jornada, el estadio y la fecha y hora local
* **Para:** conocer toda la información relevante de un encuentro específico de manera clara y ordenada.

---

## 2. Contrato de Criterios de Aceptación (Inmutables)

### Escenario 1: El usuario navega al detalle de un partido
* **Dado que** el usuario ve la lista de partidos en el *home screen*,
* **Cuando** toca la tarjeta de un partido,
* **Entonces**:
  1. La app navega a la pantalla de detalle usando **`Navigator.push`** (con `MaterialPageRoute`).
  2. La pantalla de detalle consulta la API con el **`id`** del partido seleccionado (`GET /matches/{id}`).

### Escenario 2: El detalle muestra la información completa
* **Dado que** la pantalla de detalle cargó exitosamente la información del partido,
* **Cuando** el usuario visualiza la pantalla,
* **Entonces** se muestran:
  * Los **nombres de los equipos local y visitante**.
  * El **marcador** actual o el indicador **"vs"** si el partido aún no ha comenzado.
  * El **nombre de la liga y su país** (`competition.name` y `area.name` en la API).
  * La **jornada** (`matchday`), **si aplica**.
  * El **estadio** (`venue`), **si está disponible**.
  * La **fecha y hora convertida a hora local** del dispositivo (`DateTime.parse(utcDate).toLocal()`).

### Escenario 3: El usuario vuelve al home desde el detalle
* **Dado que** el usuario está en la pantalla de detalle de un partido,
* **Cuando** presiona el botón de retroceso del dispositivo o el ícono de navegación del `AppBar`,
* **Entonces** la app regresa al *home screen* mostrando **exactamente la misma lista y fecha** que tenía antes de navegar al detalle (sin reiniciar la fecha a hoy ni volver a disparar innecesariamente la petición de lista).

### Escenario 4: El partido no tiene jornada definida
* **Dado que** el partido consultado corresponde a una competición o fase sin jornadas (por ejemplo, la fase eliminatoria de una copa donde `matchday` es `null` o no aplica),
* **Cuando** la pantalla de detalle muestra la información,
* **Entonces** el campo de **jornada no se muestra en pantalla**, **sin generar error** (`null safety`) **ni dejar un espacio vacío** en la interfaz (renderizado condicional estricto).

---

## 3. Estructura de Carpetas Obligatoria (Clean Architecture + Vertical Slicing)

Se crea un **nuevo slice vertical** independiente `lib/features/match_detail/` y se conecta únicamente el evento `onTap` desde `MatchCardWidget` en `daily_matches/` hacia `MatchDetailPage` usando `Navigator.push`:

```text
lib/
├── core/
│   ├── constants/
│   │   └── api_constants.dart               # Agregar endpoint /matches/{id}
│   ├── error/
│   │   └── failures.dart                    # Manejo centralizado de errores HTTP y red
│   └── network/
│       └── dio_client.dart                  # Cliente Dio compartido
│
├── features/
│   ├── daily_matches/                       # Slice existente (HU-01 y HU-02)
│   │   └── presentation/
│   │       └── widgets/
│   │           └── match_card_widget.dart     # Agregar onTap -> Navigator.push hacia MatchDetailPage(matchId: match.id)
│   │
│   └── match_detail/                        # NUEVO Vertical Slice para HU-03
│       ├── domain/
│       │   ├── entities/
│       │   │   └── match_detail_entity.dart # Entidad pura: id, homeTeam, awayTeam, score/status, leagueName, countryName, matchday (int?), venue (String?), localDateTime
│       │   ├── repositories/
│       │   │   └── match_detail_repository.dart # Contrato: Future<MatchDetailEntity> getMatchDetail(int matchId)
│       │   └── usecases/
│       │       └── get_match_detail_usecase.dart # Caso de uso que obtiene el detalle por ID
│       ├── data/
│       │   ├── datasources/
│       │   │   └── match_detail_remote_datasource.dart # Petición GET /matches/{id} usando Dio
│       │   ├── models/
│       │   │   └── match_detail_model.dart  # Mapeo seguro desde JSON (area.name, competition.name, matchday?, venue?, utcDate -> toLocal)
│       │   └── repositories/
│       │       └── match_detail_repository_impl.dart # Implementación del repositorio + log técnico en consola si falla
│       └── presentation/
│           ├── pages/
│           │   └── match_detail_page.dart   # Pantalla con AppBar, FutureBuilder (carga circular, error, detalle completo)
│           └── widgets/
│               └── detail_info_row_widget.dart # Fila reutilizable para datos del encuentro
│
└── main.dart
```

---

## 4. Notas Técnicas Específicas para HU-03 (API `football-data.org` v4)
1. **Endpoint de detalle:** `GET https://api.football-data.org/v4/matches/{id}` (reutilizando `DioClient` con el header `X-Auth-Token`).
2. **Mapeo seguro de campos opcionales en `MatchDetailModel`:**
   * **Equipos:** `homeTeam['name']` y `awayTeam['name']`.
   * **Marcador vs `"vs"`:** Si `status` es `SCHEDULED` o `TIMED` (o `score['fullTime']['home'] == null`), mostrar `"vs"`; en caso contrario mostrar `"${homeScore} - ${awayScore}"`.
   * **Liga y País:** `competition['name']` y `area['name']`.
   * **Jornada (`matchday`):** `json['matchday'] as int?`. Puede venir `null` en fases eliminatorias (ej. cuartos de final, semifinales, final de Champions League o copas). **Regla estricta (Escenario 4):** Si `matchday == null`, **no incluir** el widget de jornada en el árbol de widgets (usar `if (detail.matchday != null) ...`), evitando así espacios en blanco (`SizedBox` sobrantes) o errores de tipo.
   * **Estadio (`venue`):** `json['venue'] as String?`. Si `venue == null || venue.trim().isEmpty`, omitirlo limpiamente en la UI sin dejar espacios vacíos ni errores.
   * **Fecha y hora local:** `DateTime.parse(json['utcDate']).toLocal()`, formateando tanto la fecha (`dd/MM/yyyy`) como la hora local (`HH:mm`).
3. **Ciclo de vida en `MatchDetailPage`:**
   * Usar `FutureBuilder<MatchDetailEntity>` con el `Future` inicializado una sola vez en `initState()` (`_detailFuture = widget.getMatchDetailUseCase(widget.matchId);`).
   * Mientras `ConnectionState.waiting`, mostrar `Center(child: CircularProgressIndicator())`.
   * Si hay error (`snapshot.hasError`), mostrar un mensaje comprensible al usuario y registrar el detalle técnico en consola.
4. **Preservación de estado al volver (`Navigator.pop`):**
   * Al usar `Navigator.push` desde `DailyMatchesPage`, el estado de `DailyMatchesPage` (`_selectedDate` y `_matchesFuture`) permanece vivo en la pila de navegación, garantizando automáticamente que al regresar se mantenga la misma fecha y lista sin recargar.