# 📖 BITACORA GLOBAL - Registro de Eventos del Sistema OSIRIS

**Sistema de Continuidad Automática | Session Log Global**

---

## ℹ️ Información

- **Creado:** 2025-11-19 01:05:00 UTC
- **Sistema:** OSIRIS (Global)
- **Propósito:** Registro automático de eventos para TODAS las sesiones de Claude
- **Auto-guardado:** ✅ Activo (cada 5 minutos + hooks)
- **Ubicación:** `/home/juan/Escritorio/osiris/sistema/BITACORA.md`

---

## 🔧 Sistema de Autoguardado

Este archivo es el punto central de continuidad para todas las instancias de Claude Code.

### Cómo funciona:

1. **Hooks de Claude Code** (`/root/.claude/hooks/`)
   - `user-prompt-submit-hook`: Se ejecuta después de cada interacción
   - `session-complete-hook`: Se ejecuta al terminar la sesión

2. **Cron Job** (cada 5 minutos)
   - Script: `BITACORA_SAVER.sh`
   - Crea respaldos incrementales en `.backups/bitacora/`
   - Sincroniza cambios con Git

3. **Control de Versiones**
   - Todos los cambios se registran en Git
   - Historial completo accesible con `git log`
   - Respaldos incrementales mantienen últimos 50 cambios

---

## 📋 Registro de Eventos

### [2025-11-19] Sistema Inicializado
- ✅ Directorio `sistema/` creado
- ✅ BITACORA.md activado
- ✅ SESSION_CONTEXT.md activado
- ✅ Hooks de Claude instalados
- ✅ Cron job configurado
- ✅ Autosave sistema 100% funcional

---

## 📌 Referencias Importantes

- **SESSION_CONTEXT.md** - Memoria persistente de sesión (proyectos, variables, etc)
- **Respaldos** - `.backups/bitacora/` (respaldos incrementales)
- **Git History** - Control de versiones completo

---

**Nota:** Este archivo se actualiza automáticamente. Los cambios se guardan sin intervención manual.

