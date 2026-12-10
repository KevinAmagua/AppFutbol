# Contexto del Proyecto y Reglas de Desarrollo para el Agente de IA

## 1. Propósito de este Documento

Este archivo establece el marco técnico, la arquitectura de software, las herramientas obligatorias y las reglas de flujo de trabajo que el agente de IA debe seguir estrictamente durante la construcción paso a paso de la aplicación en **Flutter**.

## 2. Regla de Oro: Contrato de los Criterios de Aceptación

* **Inmutabilidad del Contrato:** Los **Criterios de Aceptación** definidos en cada Historia de Usuario constituyen un **contrato cerrado y obligatorio** que determina cuándo una historia está terminada.
* **Prohibición de Desviaciones:** El agente de IA **NO tiene autorización** para modificar, omitir, simplificar ni alterar los criterios de aceptación por iniciativa propia (por ejemplo, está estrictamente prohibido aplicar cambios bajo argumentos como *"lo hice distinto porque me pareció mejor"* o *"cambié la librería/navegación por otra más moderna"*).
* **Ejecución Paso a Paso:** Se implementará únicamente la historia de usuario solicitada en cada turno, verificando punto por punto que cada criterio de aceptación se cumpla tal como fue especificado antes de darla por finalizada. Si existe alguna ambigüedad, el agente debe preguntar antes de asumir o cambiar el contrato.

## 3. Arquitectura Obligatoria: Clean Architecture + Vertical Slicing

El proyecto debe organizarse combinando **Vertical Slicing** (división por funcionalidades/casos de uso de negocio en lugar de agrupar todo el proyecto por capas técnicas globales) y **Clean Architecture** dentro de cada *slice* (corte vertical), respetando la regla de dependencia hacia adentro (`presentation` -> `domain` <- `data`).

### Estructura de Carpetas Base (`lib/`)

```text
lib/
├── core/                              # Elementos transversales compartidos entre slices
│   ├── network/                       # Configuración centralizada de Dio, headers y timeouts
│   ├── error/                         # Excepciones y manejo de fallos de red/dominio
│   └── constants/                     # Constantes globales (ej. endpoints, configuraciones)
│
├── features/                          # Vertical Slices (cada funcionalidad es autocontenida)
│   └── <nombre_del_slice>/            # Ej: matches_list, match_detail
│       ├── domain/                    # Reglas de negocio puras (sin dependencias de Flutter ni Dio)
│       │   ├── entities/              # Modelos puros del dominio
│       │   ├── repositories/          # Contratos / interfaces abstractas
│       │   └── usecases/              # Casos de uso específicos del slice
│       ├── data/                      # Implementación de acceso a datos del slice
│       │   ├── datasources/           # Llamadas remotas usando el cliente Dio de core/
│       │   ├── models/                # DTOs con serialización (fromJson / toJson) que extienden/mapean Entities
│       │   └── repositories/          # Implementación concreta del repositorio de domain/
│       └── presentation/              # Interfaz de usuario y navegación del slice
│           ├── pages/                 # Pantallas (ej. MatchesPage, MatchDetailPage)
│           └── widgets/               # Widgets reutilizables propios del slice
│
└── main.dart                          # Punto de entrada de la aplicación
```

### Reglas de la Arquitectura

1. **Aislamiento por Slice (`features/`):** Cada Historia de Usuario o funcionalidad principal vive en su propio *slice* vertical con sus propias capas `domain`, `data` y `presentation`. Evitar acoplar directamente la capa `data` o `presentation` de un slice con otro.
2. **Pureza de `domain/`:** Las entidades, contratos de repositorio y casos de uso no deben importar `package:dio` ni widgets de Flutter; solo Dart puro.
3. **Mapeo en `data/`:** Los modelos (`models/`) transforman la respuesta JSON de la API hacia entidades del dominio (`entities/`).
4. **Inyección de dependencias simple:** Conectar `DataSource` -> `Repository` -> `UseCase` -> `Page` de forma limpia y explícita (sin cambiar las herramientas exigidas en la Sección 4).

## 4. Stack Tecnológico y Herramientas Obligatorias

Toda implementación debe construirse utilizando exclusivamente las siguientes herramientas y patrones nativos de Flutter:

1. **Framework:**
   * **Flutter** (Dart).

2. **Cliente HTTP y Red (`Dio`):**
   * Se debe usar el paquete **`dio`** para gestionar todas las peticiones REST.
   * **Configuración centralizada (`core/network/`):** Debe existir una configuración centralizada de `Dio` (`BaseOptions` / interceptores) que gestione:
     * La `baseUrl` de la API.
     * Los **headers de autenticación** (enviando la API Key mediante header).
     * Los **timeouts de red** (`connectTimeout`, `receiveTimeout`, `sendTimeout`).

3. **API de Datos Deportivos:**
   * Se utilizará una API REST de fútbol que permita:
     * Consultar partidos filtrados por fecha.
     * Consultar el detalle de un partido específico mediante su `id`.
     * Autenticarse mediante una API Key enviada en el header HTTP.
   * **Referencia principal sugerida:** `football-data.org` (v4):
     * **Base URL:** `https://api.football-data.org/v4`
     * **Header de autenticación:** `X-Auth-Token: <API_KEY>`
     * **Endpoints clave:**
       * Listado / filtro por fecha: `GET /matches?dateFrom=YYYY-MM-DD&dateTo=YYYY-MM-DD` (o `GET /matches`).
       * Detalle por ID: `GET /matches/{id}`.
   * **Tolerancia de latencia:** No es requisito que los datos sean en tiempo real estricto; un *delay* tolerable propio del plan gratuito de la API es completamente aceptable.

4. **Gestión de Estados Asíncronos en UI (`FutureBuilder`):**
   * En la capa `presentation/`, se debe utilizar el widget nativo **`FutureBuilder`** de Flutter para manejar el ciclo de vida de las operaciones asíncronas (ejecutando el `UseCase` correspondiente), contemplando explícitamente los tres estados:
     1. **Carga** (`ConnectionState.waiting`).
     2. **Error** (`snapshot.hasError`).
     3. **Datos disponibles** (`snapshot.hasData`).
   * *Nota:* No reemplazar `FutureBuilder` por gestores de estado externos (como Bloc, Riverpod o GetX) a menos que una historia de usuario futura lo indique explícitamente.

5. **Navegación (`Navigator.push`):**
   * La transición entre la pantalla principal (listado de partidos) y la pantalla de detalle del partido se realizará exclusivamente mediante **`Navigator.push`** (con `MaterialPageRoute`).

## 5. Flujo de Trabajo Esperado del Agente

1. Leer este archivo de contexto antes de escribir cualquier línea de código.
2. Esperar cada **Historia de Usuario** con sus respectivos **Criterios de Aceptación**.
3. Ubicar el desarrollo en el *slice* vertical correspondiente respetando las capas `domain`, `data` y `presentation`, así como `core/` para configuraciones compartidas.
4. Implementar únicamente lo requerido para cumplir al 100% los criterios de aceptación de la historia activa, respetando el stack definido en la Sección 4.
5. Entregar el código limpio, estructurado y listo para compilar, enumerando al final cómo se cumplió cada criterio de aceptación.