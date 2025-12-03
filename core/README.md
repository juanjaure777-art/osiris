# 🏡 OSIRIS - Sistema Orquestado Centralizado

**Firmware Versión:** 2.0
**Última Actualización:** 2025-11-09
**Estado:** ✅ OPERATIVO
**Sistema Base:** Multi-Instance Orchestration

---

## ⚡ Inicio Rápido

### 🚀 Inicializar Sistema Completo

**Un solo comando para levantar TODO:**

```bash
bash /home/juan/Escritorio/osiris/sistema/INIT-ORCHESTRATOR.sh [tipo_instancia]
```

**Opciones de tipo_instancia:**
- `main` (default) - Instancia principal
- `dev` - Desarrollo
- `testing` - Pruebas
- `api` - API handlers

**Ejemplo:**
```bash
bash INIT-ORCHESTRATOR.sh main       # Instancia principal
bash INIT-ORCHESTRATOR.sh dev        # Instancia de desarrollo
```

✨ **El script automáticamente:**
- Detecta instancias activas
- Habilita multi-ventana si existen otras
- Levanta Bridge Backend (puerto 14441)
- Mantiene heartbeat (sin timeout)
- Prepara ambiente para app móvil

### 📂 Estructura

```
/home/juan/Escritorio/osiris/

├── RULES                  ← Firmware (memoria ROM)
├── README.md              ← Este archivo
├── INDEX_MAESTRO.md       ← Índice de todo
│
├── scripts/               ← Herramientas
│   ├── chrome-optimizer/  ← Optimización Chrome
│   ├── system-tuning/     ← Optimización Sistema
│   └── general/           ← Scripts sin categoría
│
├── proyectos/             ← Apps y Proyectos
│   ├── james-web/         ← Gestor Web
│   ├── sistema/           ← Scripts Sistema
│   ├── servicios/         ← Gestor de Servicios
│   ├── agents/            ← Agents
│   ├── guadis/            ← Proyecto GUADIS
│   ├── CODE/              ← Proyectos de Código
│   └── utilidades/        ← Herramientas
│
└── ARCHIVO_HISTORICO/     ← Documentación vieja
```

### 🎯 Scripts Disponibles

**Chrome Optimizer:** `/home/juan/Escritorio/osiris/scripts/chrome-optimizer/`

**System Tuning:** `/home/juan/Escritorio/osiris/scripts/system-tuning/`

**General:** `/home/juan/Escritorio/osiris/scripts/general/` (Temporal - para scripts sin categoría clara)

### 📋 Archivos Maestros

- **RULES** → Firmware que define comportamiento de Claude
- **INDEX_MAESTRO.md** → Índice de todo disponible
- **CONFIG-MAESTRO.json** → Configuración
- **STATUS.json** → Estado del sistema
- **MANIFEST.json** → Inventario completo

---

## 📖 Documentación

Ver `INDEX_MAESTRO.md` para referencias completas.

Documentación histórica en `ARCHIVO_HISTORICO/` (invisible día a día).

---

## 🤖 Cómo Funciona

### Crear un Script

Claude automáticamente:
```
/home/juan/Escritorio/osiris/scripts/[categoria]/
├── script.sh
├── README.md
└── [documentación]
```

### Crear una App

Claude automáticamente:
```
/home/juan/Escritorio/osiris/proyectos/[nombre]/
├── src/
├── config/
├── README.md
└── [estructura clara]
```

### Organizar la Carpeta

Simplemente pides:
```
"Claude, organiza todo"
"Claude, limpia la carpeta"
"Claude, revisa duplicados"
```

Claude automáticamente ejecuta SECCIÓN 4 de RULES.

---

## 🔌 El Firmware RULES

`/home/juan/Escritorio/osiris/RULES` es la memoria ROM de Claude que define:

- ✓ Comportamiento automático
- ✓ Estructura de carpetas
- ✓ Reglas de creación
- ✓ Reglas de limpieza
- ✓ Prohibiciones
- ✓ Comandos

Claude la carga automáticamente y actúa de acuerdo a ella.

---

## 📞 Comandos Útiles

**Organizar:**
- `"Claude, organiza todo"`
- `"Claude, limpia la carpeta"`
- `"Claude, revisa duplicados"`
- `"Claude, revisa archivos viejos"`

**Ver:**
- `"Claude, muéstrame qué hay en scripts/"`
- `"Claude, muéstrame qué hay en proyectos/"`
- `"Claude, hazme un resumen de la carpeta"`

---

## ✨ Regla de Oro

```
Si es pequeño → scripts/
Si es grande → proyectos/
Si es viejo → eliminar
Si es nuevo → documentar
```

---

**Tu carpeta está limpia, organizada y lista para trabajar.** 🚀
