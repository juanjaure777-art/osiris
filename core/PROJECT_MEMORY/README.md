# 📚 PROJECT_MEMORY - Sistema Centralizado de Contexto

**Ubicación:** `/home/juan/Escritorio/osiris/core/PROJECT_MEMORY/`
**Propósito:** Almacenar contexto persistente de proyectos e infraestructura del sistema OSIRIS

---

## 🏗️ Estructura Correcta

### 📦 PROYECTOS REALES (2)
Ubicación: `/home/juan/Escritorio/osiris/proyectos/`

- **CODE.md** - App móvil Android para terminal remota
- **guadis.md** - Sistema de gestión de proyectos + IA

### 🤖 AGENTES (1)
Ubicación: `/home/juan/Escritorio/osiris/core/agentes/`

- **james-web.md** - Agente especializado en desarrollo web profesional

### 🛠️ HERRAMIENTAS DEL SISTEMA (3)
Ubicación: `/home/juan/Escritorio/osiris/pc-hardware/`

- **servicios.md** - Gestor de servicios (Smart Autotune, Network, Input Remapper)
- **system-tuning.md** - Optimización del SO
- **chrome-optimizer.md** - Optimización de Chrome

### 🎛️ SISTEMA CORE (2)
- **OSIRIS.md** - Meta-contexto del orquestador centralizado
- **context_map.md** - Mapa de dependencias y flujos

### 📂 ESPECIAL
- **.tasks/** - Tracking de tareas específicas

**TOTAL: 8 archivos principales + README**

---

## 📋 Almacenamiento CRÍTICO

⚠️ **Todas las rutas DEBEN estar en:**
```
/home/juan/Escritorio/osiris/
```

❌ **NUNCA usar** `/root/Desktop/` o `/root/.claude/`

---

## 🔄 Flujo de Actualización

1. **Durante sesiones**: Editar archivos `.md` correspondientes
2. **Crítico**: Sincronizar context_map.md
3. **Periódicamente**: BRAIN.sh lee estos para mantener contexto
4. **Versioning**: Git preserva historial completo

---

## ⚡ Uso Rápido

**Ver proyecto CODE:**
```bash
cat /home/juan/Escritorio/osiris/core/PROJECT_MEMORY/CODE.md
```

**Ver dependencias:**
```bash
cat /home/juan/Escritorio/osiris/core/PROJECT_MEMORY/context_map.md
```

**Ver tareas:**
```bash
cat /home/juan/Escritorio/osiris/core/PROJECT_MEMORY/.tasks/CODE.json
```

---

**Última actualización:** 2025-11-12
**Mantenido por:** BRAIN.sh, Claude
**Base:** /home/juan/Escritorio/osiris/.git
