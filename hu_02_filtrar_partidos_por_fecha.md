# Historia de Usuario 2: Filtrar partidos por fecha

## 1. Descripción de la Historia
* **ID:** HU-02
* **Título:** Filtrar partidos por fecha
* **Como:** usuario
* **Quiero:** seleccionar una fecha específica mediante un `DatePicker`
* **Para:** consultar los partidos de días anteriores o próximos sin estar limitado a la fecha actual.

---

## 2. Contrato de Criterios de Aceptación (Inmutables)

### Escenario 1: El usuario selecciona una fecha con partidos
* **Dado que** el usuario se encuentra en el *home screen*,
* **Cuando** abre el `DatePicker`, selecciona una fecha dentro del rango permitido que tiene partidos, y confirma la selección,
* **Entonces** la pantalla realiza una **nueva llamada a la API con la fecha seleccionada** y muestra la **lista de partidos correspondientes a ese día** (agrupados por liga, manteniendo el formato de equipos, marcador o `"vs"`, y hora local).

### Escenario 2: El usuario selecciona una fecha sin partidos
* **Dado que** el usuario selecciona una fecha dentro del rango permitido que no tiene partidos programados,
* **Cuando** la llamada a la API con esa fecha se completa exitosamente (lista vacía),
* **Entonces** se muestra el mensaje exacto `"No hay partidos programados en esta fecha"` en el centro de la pantalla.

### Escenario 3: El `DatePicker` limita el rango seleccionable
* **Dado que** el usuario abre el `DatePicker`,
* **Cuando** intenta seleccionar una fecha anterior a **30 días antes de la fecha actual** o posterior a **30 días después de la fecha actual**,
* **Entonces**:
  1. Esas fechas aparecen **deshabilitadas** y no pueden seleccionarse.
  2. El rango (`firstDate` y `lastDate`) se calcula a partir de la **fecha actual del dispositivo**, de modo que la **fecha actual siempre es seleccionable**.
  3. El `DatePicker` se abre posicionado en la **fecha que se está mostrando actualmente** en pantalla (`initialDate: _selectedDate`).

### Escenario 4: El usuario cierra el `DatePicker` sin seleccionar
* **Dado que** el usuario abre el `DatePicker`,
* **Cuando** lo cierra sin confirmar ninguna fecha (cancela o toca fuera del diálogo),
* **Entonces** la pantalla **mantiene la fecha y la lista de partidos** que tenía antes de abrir el `DatePicker` (sin disparar una nueva llamada innecesaria a la API ni resetear la vista).

---

## 3. Evolución en Clean Architecture + Vertical Slicing

Dado que esta historia extiende directamente el comportamiento del *home screen* (`daily_matches`), se mantiene dentro del mismo *vertical slice* `lib/features/daily_matches/` evolucionando el caso de uso y la UI sin romper el contrato de HU-01:

```text
lib/features/daily_matches/
├── domain/
│   ├── entities/
│   │   ├── match_entity.dart
│   │   └── league_matches_group.dart
│   ├── repositories/
│   │   └── daily_matches_repository.dart        # Contrato: Future<List<MatchEntity>> getMatchesByDate(DateTime date)
│   └── usecases/
│       └── get_matches_by_date_usecase.dart     # Recibe DateTime date, consulta repositorio y agrupa por liga
├── data/
│   ├── datasources/
│   │   └── daily_matches_remote_datasource.dart # Formatea DateTime a YYYY-MM-DD para dateFrom y dateTo en Dio
│   ├── models/
│   │   └── match_model.dart
│   └── repositories/
│       └── daily_matches_repository_impl.dart
└── presentation/
    ├── pages/
    │   └── daily_matches_page.dart              # Mantiene _selectedDate y _matchesFuture; botón/selector para showDatePicker + FutureBuilder
    └── widgets/
        ├── date_selector_header_widget.dart     # (Opcional) Barra/botón visible con la fecha seleccionada y acción para abrir DatePicker
        ├── league_section_widget.dart
        └── match_card_widget.dart
```

---

## 4. Notas Técnicas Específicas para HU-02
1. **Cálculo estricto del rango en `showDatePicker`:**
   * Normalizar la fecha actual sin horas/minutos (`final now = DateTime.now(); final today = DateTime(now.year, now.month, now.day);`).
   * `firstDate: today.subtract(const Duration(days: 30))`
   * `lastDate: today.add(const Duration(days: 30))`
   * `initialDate: _selectedDate` (asegurando que esté dentro de `[firstDate, lastDate]`).
2. **Preservación del estado con `FutureBuilder`:**
   * Guardar el `Future` activo en una variable de estado (`late Future<List<LeagueMatchesGroup>> _matchesFuture;`) en `initState()` y actualizarla **únicamente** dentro de `setState()` cuando `showDatePicker` retorne una fecha no nula (`pickedDate != null`) y distinta a la actual (o confirmada por el usuario).
   * Esto garantiza que:
     * Al cerrar el `DatePicker` (`pickedDate == null`), no se reasigne `_matchesFuture` y se mantenga intacta la fecha y lista previa (Escenario 4).
     * Mientras la nueva petición está en curso, `FutureBuilder` entre nuevamente en `ConnectionState.waiting` y muestre el indicador de carga circular en el centro (Escenario 4 de HU-01).
3. **Visibilidad de la fecha seleccionada:** Mostrar en el `AppBar` o en la cabecera del *home screen* la fecha actualmente consultada junto con un ícono/botón de calendario claro para abrir el `DatePicker`.