# 🔄 SISTEMA DE CONTINUIDAD - OSIRIS v2.0

**Propósito:** Mantener contexto, historial y estado entre sesiones de Claude

---

## 📋 Archivos de Continuidad

### 1. **BITACORA.md** - Historial de Sesiones
- Registro de TODAS las sesiones completadas
- Cambios principales realizados
- Estado del sistema después de cada sesión
- Comandos útiles disponibles

**Uso:** Consultar `cat BITACORA.md` para ver el historial completo

### 2. **SESSION_CONTEXT.md** - Contexto Actual
- Proyecto en el que estamos trabajando
- Cambios sin commitear
- Próximos pasos planificados
- Notas importantes

**Uso:** Actualizar antes de cerrar sesión

### 3. **STATUS.md** - Estado del Sistema
- Sistema operativo actual
- Versión de OSIRIS
- Componentes activos
- Problemas conocidos

**Uso:** Verificar antes de iniciar sesión

### 4. **COMANDOS_RAPIDOS.md** - Quick Reference
- Comandos más usados
- Aliases útiles
- Atajos frecuentes

**Uso:** Copiar y pegar comandos comunes

---

## ⚙️ Cómo Funciona

### Al Iniciar Sesión

```bash
# 1. Ejecutar STARTUP_INIT para cargar todo
bash /home/juan/Escritorio/osiris/../STARTUP_INIT.sh

# 2. Leer BITACORA para entender el historial
cat /home/juan/Escritorio/osiris/../BITACORA.md

# 3. Leer SESSION_CONTEXT para saber en qué estamos
cat /home/juan/Escritorio/osiris/../SESSION_CONTEXT.md

# 4. Leer STATUS para ver el estado actual
cat /home/juan/Escritorio/osiris/../STATUS.md

# 5. INICIAR OSIRIS
bash /home/juan/Escritorio/osiris/../INIT-ORCHESTRATOR.sh main
```

### Al Cerrar Sesión

1. **Actualizar BITACORA.md** - Qué se completó hoy
2. **Actualizar SESSION_CONTEXT.md** - En qué estamos ahora
3. **Actualizar STATUS.md** - Estado actual del sistema
4. **Commitear cambios** - Si aplicable

---

## 🔑 Archivos Maestros Clave

| Archivo | Propósito | Actualización |
|---------|-----------|---------------|
| **RULES** | Firmware del sistema | Raro |
| **BITACORA.md** | Historial de sesiones | Cada sesión |
| **SESSION_CONTEXT.md** | Contexto actual | Cada sesión |
| **STATUS.md** | Estado del sistema | Cada sesión |
| **COMANDOS_RAPIDOS.md** | Referencia rápida | Cuando sea necesario |
| **ORCHESTRATOR.json** | Estado de instancias | Automático |

---

## 💡 Tips

- **Siempre leer antes de trabajar** - Recupera contexto previo
- **Actualizar al terminar** - Mantiene info fresca para la próxima sesión
- **BITACORA es histórico** - Se acumula, nunca se borra
- **SESSION_CONTEXT es dinámico** - Actualizar con info actual

---

**Última Actualización:** 2025-11-09
**Versión:** 2.0
**Sistema:** OSIRIS
