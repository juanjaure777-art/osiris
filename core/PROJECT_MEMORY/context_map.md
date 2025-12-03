# 🗺️ OSIRIS Context Map
## Topología y Relaciones de Proyectos

**Versión:** 1.0
**Fecha:** 2025-11-11
**Propósito:** Entender cómo se relacionan los 11+ proyectos

---

## 📊 Mapa de Dependencias

```
┌─────────────────────────────────────────────────────────────────┐
│                     OSIRIS ECOSYSTEM                            │
└─────────────────────────────────────────────────────────────────┘

                    ┌──────────────────────┐
                    │   .consciousness/    │
                    │   (user identity)    │
                    └──────────────────────┘
                              ▲
                              │ guías todo
                              │
        ┌─────────────────────┴──────────────────────┐
        │                                            │
        ▼                                            ▼
┌──────────────────┐                    ┌──────────────────┐
│  CODE (Mobile)   │                    │  servicios       │
│  ✅ Production   │◄──────────┐        │  (PC Optimization)
│  Terminal client │           │        │  ✅ Production   │
└──────────────────┘           │        └──────────────────┘
        │                       │        (Smart Autotune,
        │ polling              │         Network Optimize,
        │ every 5s             │         Input Remapper)
        │                      │
        ├──────────────────────┴────────────────┬──► james-web (Framework)
        │                                       │
        │ tmux terminal                         ├──► guadis (PM + AI)
        ▼                                       │
    [main, work01,                             ├──► agents (AI Agents)
     work02, work03]                           │
                                               └──► OSIRIS core

Side Projects:
├── bluetooth        (Hardware integration)
├── chrome-optimizer (Browser tuning)
├── system-tuning    (Linux optimization)
├── utilidades       (General utils)
└── general          (Experimental space)
```

---

## 🔗 Relaciones Detalladas

### CORE DEPENDENCY CHAIN

```
CODE (mobile)
    ↓
    └─→ OSIRIS (REST API polling)
            ↓
            ├─→ james-web (framework base)
            │   ↓
            │   └─→ guadis (PM system using framework)
            │
            ├─→ agents (AI automation)
            │
            └─→ servicios (PC optimization - independent)
                    ├─→ Smart Autotune (CPU temp)
                    ├─→ Network Optimize (DNS, TCP)
                    └─→ Input Remapper (keyboard)
```

### INTEGRATION POINTS

| Proyecto | Integra | Usa | Proporciona |
|----------|---------|-----|-----------|
| **CODE** | OSIRIS API | REST client | Terminal UI |
| **OSIRIS** | Todos (orchestrator) | Contexto + Memory | Central hub |
| **servicios** | systemd | Bash scripts | PC optimization |
| **james-web** | Componentes UI | React patterns | Reusable framework |
| **guadis** | james-web | PM functionality | Task mgmt interface |
| **agents** | OSIRIS | Task execution | IA automation |
| **bluetooth** | CODE | Hardware API | Device control |
| **chrome-optimizer** | Standalone | DevTools | Perf metrics |
| **system-tuning** | Standalone | sysstat | OS optimization |
| **utilidades** | Todos | Helper functions | Utility scripts |
| **general** | Ad hoc | Misc | Experimental code |

---

## 🌊 Flujos Principales

### Flujo 1: Usuario en CODE (Mobile)
```
Usuario abre CODE en Android
    ↓
Login con API Key
    ↓
CODE conecta a OSIRIS (HTTP REST polling)
    ↓
Solicita estado de tmux session
    ↓
OSIRIS retorna terminal output
    ↓
CODE muestra en pantalla
    ↓
Usuario escribe comando
    ↓
CODE envía a OSIRIS
    ↓
OSIRIS ejecuta en tmux (work01)
    ↓
OUTPUT vuelve a CODE
```

### Flujo 2: Automatización con Agentes
```
OSIRIS heartbeat triggered (cada 10s)
    ↓
agents se ejecutan (según .consciousness/constraints)
    ↓
agents consultan guadis (qué tareas pendientes)
    ↓
agents toman decisiones
    ↓
agents ejecutan via OSIRIS
    ↓
servicios optimiza PC (temperatura, red, input)
    ↓
Resultados registrados en PROJECT_MEMORY
    ↓
BITACORA.md actualizado
    ↓
git commit automático
```

### Flujo 3: Desarrollo en james-web
```
Nuevo feature en james-web
    ↓
Template usado por guadis
    ↓
guadis actualiza UI
    ↓
servicios mantiene compatibilidad
    ↓
CODE ve cambios (próxima versión)
    ↓
Todos ganan componentes reutilizables
```

---

## 📦 Capas Arquitectónicas

### Capa 1: CONSCIOUSNESS
- `.consciousness/user_profile.json`
- Guía todas las decisiones
- Define quién eres y cómo trabajas

### Capa 2: ORCHESTRATION
- `OSIRIS core` (BRAIN.sh, agentes)
- Coordina todos los proyectos
- Mantiene heartbeat y validación

### Capa 3: SYSTEM OPTIMIZATION
- `servicios` (Smart Autotune, Network Optimize, Input Remapper)
- Optimización independiente del PC
- Mejora estabilidad y rendimiento

### Capa 4: APPLICATIONS
- `CODE` (mobile)
- `guadis` (PM)
- `james-web` (framework)
- `agents` (automation)

### Capa 5: UTILITIES & OPTIMIZATION
- `bluetooth`, `chrome-optimizer`, `system-tuning`
- `utilidades`, `general`
- Herramientas especializadas

### Capa 6: MEMORY & PERSISTENCE
- `PROJECT_MEMORY/` (contexto centralizado)
- `BITACORA.md` (timeline de eventos)
- `backups/` (respaldo inteligente)
- `.git/` (versionado completo)

---

## 🔄 Ciclos de Actualización

### Cada 5 minutos (heartbeat)
- CODE → servicios polling
- OSIRIS valida integridad
- BITACORA.md auto-log

### Cada 25 minutos (checkpoint)
- intelligent_backup.sh
- PROJECT_MEMORY snapshot
- git commit automático

### Cada hora
- Backup incremental
- agents ejecución
- Métricas de sistema

### Diariamente
- Snapshot completo
- Sync multi-PC
- Análisis de logs

### Semanalmente
- Archive histórico
- Review de conciencia
- Optimización de datos

---

## 🎯 Reglas de Integración

1. **Nunca modificar código que no entiendes**
   - Cada integración debe venir de `.consciousness/`

2. **Siempre documentar en PROJECT_MEMORY/**
   - Cambios quedan registrados

3. **Respetar las capas arquitectónicas**
   - CODE → servicios (nunca directo a DB)
   - Agentes → servicios (nunca hacerlo monolítico)

4. **Integración nativa, nunca workarounds**
   - Si falla algo, integra la solución en la capa correcta

5. **OSIRIS es orquestador, no proveedor**
   - OSIRIS coordina, no reemplaza

---

## 📈 Escalabilidad Futura

### Para 100 proyectos:
- Multitenancy en servicios
- Sharding en DATABASE
- Microservicios independientes
- guadis como orquestador

### Para múltiples usuarios:
- Multi-workspace support
- Isolated .consciousness/ por usuario
- Shared servicios backend
- Per-user PROJECT_MEMORY

### Para enterprise:
- OSIRIS como central
- Nodos locales con sinc
- Audit trail completo
- Compliance built-in

---

## 🔍 Cómo Navegar Este Mapa

**Si necesitas entender relaciones:**
- Lee "Mapa de Dependencias" (visual)

**Si necesitas debuggear un problema:**
- Consulta "Flujos Principales"
- Sigue el path desde inicio a fin

**Si estás integrando algo nuevo:**
- Revisa "Capas Arquitectónicas"
- Respeta el nivel correcto

**Si necesitas optimizar:**
- Mira "Ciclos de Actualización"
- Cada ciclo es oportunidad de mejora

---

## 📝 Mantenimiento de Este Archivo

- ✅ Actualizar cuando nuevo proyecto se añade
- ✅ Documentar cambios en integraciones
- ✅ Revisar cada 3 meses (escalamiento)
- ✅ Solicitar a OSIRIS para regeneración

**Última revisión:** 2025-11-12
**Próxima revisión sugerida:** 2025-11-25
