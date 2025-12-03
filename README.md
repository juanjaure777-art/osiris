# OSIRIS - Sistema Completo de Gestión de Proyectos

**Versión:** 2.0
**Estado:** Production Ready ✅
**Última reorganización:** 2025-11-12

---

## 📂 ESTRUCTURA DE CARPETAS

```
OSIRIS/
├── docs/                                    (📚 DOCUMENTACIÓN CENTRAL)
│   ├── ARCHITECTURE.md                      - Arquitectura del sistema
│   ├── RULES_OPERATIONAL.md                 - Reglas operacionales
│   ├── BACKUP_STRATEGY.md                   - Estrategia de backups
│   ├── INTEGRITY_GUIDE.md                   - Guía de integridad (7 capas)
│   ├── AUDIT_CHECKLIST.md                   - Procedimiento de auditoría
│   ├── NAVIGATION_GUIDE.md                  - Guía de navegación
│   ├── FEATURES.md                          - Características principales
│   ├── QUICKSTART.md                        - Inicio rápido
│   └── README.md                            - Este archivo
│
├── core/                                    (⚙️ CORE DE OSIRIS)
│   ├── scripts/                             (Scripts operacionales)
│   │   ├── core/                            (Scripts principales)
│   │   │   ├── BRAIN.sh                     - Orquestador central
│   │   │   ├── INIT_OSIRIS_FULL.sh          - Inicialización completa
│   │   │   ├── STARTUP_INIT.sh              - Inicialización al arranque
│   │   │   ├── INIT-ORCHESTRATOR.sh         - Orquestador
│   │   │   └── OSIRIS_CLI.sh                - Interfaz CLI
│   │   │
│   │   ├── tools/                           (Herramientas de soporte)
│   │   │   ├── integrity_check.sh           - Validación SHA256
│   │   │   ├── validate_changes.sh          - Validación pre-commit
│   │   │   ├── file_monitor.sh              - Monitoreo en tiempo real
│   │   │   ├── HTTPS_SETUP.sh               - Configuración HTTPS
│   │   │   └── OSIRIS_TESTING.sh            - Suite de testing
│   │   │
│   │   ├── monitoring/                      (Daemons y APIs)
│   │   │   ├── OSIRIS_DAEMON.sh             - Daemon principal
│   │   │   └── OSIRIS_REST_API_v1.1.py      - REST API
│   │   │
│   │   └── utils/                           (Utilidades)
│   │       ├── PROJECT_HISTORY_v1.1.sh      - Historial de proyectos
│   │       ├── PROJECT_MEMORY_MANAGER.sh    - Gestor de memoria
│   │       └── claude_osiris_alias.sh       - Aliases CLI
│   │
│   ├── config/                              (Configuración)
│   │   └── ORCHESTRATOR.json                - Configuración del orquestador
│   │
│   ├── metadata/                            (Metadatos del sistema)
│   │   ├── BITACORA.md                      - Bitácora de eventos (append-only)
│   │   ├── STATUS.md                        - Estado actual del sistema
│   │   ├── SESSION_CONTEXT.md               - Contexto de sesión
│   │   ├── CONTINUIDAD.md                   - Sistema de continuidad
│   │   ├── COMANDOS_RAPIDOS.md              - Comandos de acceso rápido
│   │   └── orchestrator_manager.py          - Gestor del orquestador
│   │
│   ├── agentes/                             (Agents y workers)
│   │   ├── auto_backup_daemon.sh            - Daemon de backup automático
│   │   ├── intelligent_backup.sh            - Sistema de backup inteligente
│   │   └── ... (otros agentes)
│   │
│   ├── PROJECT_MEMORY/                      (Sistema de memoria persistente)
│   │   ├── CODE.md, guadis.md, james-web.md- Contextos de proyectos
│   │   ├── context_map.md                   - Mapa de relaciones
│   │   └── .tasks/                          - Tareas persistentes
│   │
│   ├── backups/                             (Sistema de backups)
│   │   ├── recovery_point/                  - Punto de recuperación principal
│   │   ├── incremental/                     - Backups incrementales
│   │   ├── snapshots/                       - Snapshots de cambios
│   │   ├── weekly_archives/                 - Archivos semanales
│   │   └── known_good_state/                - Estado conocido bueno
│   │
│   ├── docs/                                (Documentación técnica)
│   │   ├── ARCHITECTURE.md
│   │   ├── ORCHESTRATION.md
│   │   ├── PRODUCTION.md
│   │   ├── MEMORY_SYSTEM.md
│   │   ├── CLI_GUIDE.md
│   │   └── ... (más documentación)
│   │
│   └── manuales/, batches/                  (Directorios vacíos/legacy)
│
├── projects/                                (📦 PROYECTOS DE DESARROLLO)
│   ├── apps/                                (Aplicaciones principales)
│   │   ├── CODE/                            - App Flutter/Python (Cliente + Servidor)
│   │   ├── guadis/                          - Plataforma de gestión
│   │   ├── james-web/                       - Sistema Web con agentes
│   │   ├── agents/                          - Framework de agentes
│   │   └── servicios/                       - Servicios internos
│   │
│   └── utilities/                           (Utilidades y herramientas)
│       ├── general/                         - Utilidades generales
│       └── utilidades/                      - Scripts de utilidad
│
├── pc-hardware/                             (💻 SCRIPTS DE HARDWARE DEL PC)
│   ├── bluetooth/                           - Configuración y optimización Bluetooth
│   ├── chrome-optimizer/                    - Optimizaciones para Chrome
│   ├── system-tuning/                       - Tuning del sistema operativo
│   └── README.md                            - Documentación de hardware
│
└── backups/                                 (🔄 BACKUPS DEL SISTEMA)
    ├── recovery_point/                      - Punto de recuperación
    ├── incremental/                         - Backups incrementales horarios
    ├── snapshots/                           - Snapshots automáticos
    ├── weekly_archives/                     - Archivos semanales
    └── known_good_state_YYYYMMDD.tar.gz     - Backups comprimidos

```

---

## 🚀 INICIO RÁPIDO

### 1. Inicializar OSIRIS
```bash
bash core/scripts/core/INIT_OSIRIS_FULL.sh
```

### 2. Ejecutar el CLI
```bash
bash core/scripts/core/OSIRIS_CLI.sh
```

### 3. Verificar integridad
```bash
bash core/scripts/tools/integrity_check.sh verify
```

### 4. Monitorear cambios (opcional)
```bash
bash core/scripts/tools/file_monitor.sh start
```

---

## 📋 SISTEMAS PRINCIPALES

### 1. **Sistema de Integridad (7 capas)**
- Layer 1: Git version control
- Layer 2: SHA256 checksums
- Layer 3: File permissions
- Layer 4: Known good state snapshots
- Layer 5: Change validation (pre-commit hooks)
- Layer 6: BITACORA auditing (append-only)
- Layer 7: Real-time file monitoring

Documentación: `docs/INTEGRITY_GUIDE.md`

### 2. **Auditoría y Trazabilidad**
Procedimiento estándar con 8 fases:
- Fase 0: Pre-auditoría
- Fase 1-7: Verificación de dependencias, duplicados, huérfanos, etc.
- Fase 8: Reporte final

Documentación: `docs/AUDIT_CHECKLIST.md`

### 3. **Backup Inteligente (5 niveles)**
- Recovery Point: Punto de recuperación principal
- Incremental: Backups cada X minutos
- Snapshots: Snapshots automáticos de cambios
- Weekly Archives: Archivos semanales
- Known Good State: Último estado verificado bueno

Documentación: `docs/BACKUP_STRATEGY.md`

### 4. **Memoria Persistente**
- Contexto por proyecto
- Mapa de dependencias
- Sistema de tareas persistente
- Ubicación: `core/PROJECT_MEMORY/`

---

## 📁 CONVENCIONES DE NOMBRES

### Proyectos
- **apps/**: Aplicaciones principales (CODE, guadis, james-web)
- **utilities/**: Herramientas de soporte (general, utilidades)
- **pc-hardware/**: Scripts específicos para hardware del PC

### Documentación
- `.md`: Archivos Markdown
- Ubicación central: `docs/`
- Ubicación técnica: `core/docs/`

### Scripts
- `.sh`: Scripts Bash
- `.py`: Scripts Python
- Organizados por función en `core/scripts/`

---

## 🔗 RUTAS IMPORTANTES

| Ruta | Propósito |
|------|-----------|
| `core/scripts/core/` | Scripts principales de OSIRIS |
| `core/scripts/tools/` | Herramientas de soporte (integridad, validación) |
| `core/scripts/monitoring/` | Daemons y APIs |
| `core/config/` | Archivos de configuración JSON |
| `core/metadata/` | Estado del sistema (BITACORA, STATUS, etc) |
| `projects/apps/` | Todos los proyectos principales |
| `projects/utilities/` | Utilidades y herramientas generales |
| `pc-hardware/` | Scripts específicos para hardware |
| `docs/` | Documentación central |

---

## ✅ CHECKLIST POST-REORGANIZACIÓN

- [x] Estructura limpia y profesional
- [x] Proyectos agrupados por tipo (apps, utilities, hardware)
- [x] Documentación centralizada en `docs/`
- [x] Core de OSIRIS bien organizado en `core/`
- [x] Rutas actualizadas en todos los scripts
- [x] Sistema de integridad (7 capas) activo
- [x] Auditoría y trazabilidad configurada
- [x] Backups inteligentes funcionando

---

## 🔐 PRÓXIMOS PASOS

1. **Ejecutar auditoría inicial**: `bash core/scripts/tools/validate_changes.sh`
2. **Activar monitoreo**: `bash core/scripts/tools/file_monitor.sh start`
3. **Verificar integridad**: `bash core/scripts/tools/integrity_check.sh verify`
4. **Revisar documentación**: `docs/ARCHITECTURE.md`

---

## 📞 SOPORTE

Para más información, ver:
- `docs/QUICKSTART.md` - Guía de inicio rápido
- `docs/INTEGRITY_GUIDE.md` - Cómo usar el sistema de integridad
- `docs/AUDIT_CHECKLIST.md` - Procedimiento de auditoría
- `docs/ARCHITECTURE.md` - Arquitectura técnica

---

**Última actualización:** 2025-11-12
**Estado:** ✅ Production Ready
