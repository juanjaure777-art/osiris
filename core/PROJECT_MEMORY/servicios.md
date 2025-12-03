# 🔧 SERVICIOS: PC System Optimization
## Gestor Centralizado de Servicios del Sistema

**Status:** ✅ Production
**Priority:** CRITICAL
**Owner:** Juan F Jauregui
**Ubicación:** `/pc-hardware/servicios/`
**Last Updated:** 2025-11-12

---

## 🎯 Propósito
Gestor centralizado de 3 servicios systemd críticos que optimizan y mantienen estable tu PC:
1. **🧠 Smart Autotune** - Control automático de temperatura CPU
2. **🌐 Network Optimize** - Optimización inteligente de red (DNS, TCP, QDISC)
3. **⌨️ Input Remapper** - Mapeo automático de controles del teclado

## 🏗️ Arquitectura
- **Base:** Bash + Systemd services
- **Monitoreo:** Temperatura CPU, carga del sistema
- **Control:** Auto-frecuencia CPU, DNS, input devices
- **Logs:** journalctl (systemd logs)
- **Estado:** ESTADO-SERVICIOS.md (siempre actualizado)

## 📂 Estructura
```
pc-hardware/servicios/
├── active/
│   ├── smart-autotuning.sh        (v2.0 standalone)
│   └── smart-autotuning-service.sh (v2.1 para systemd)
├── disabled/
│   └── (vacío - sin servicios deshabilitados)
└── ESTADO-SERVICIOS.md            (documentación actual)
```

## 🔧 Servicios Activos

### Smart Autotune (CPU Temperatura)
- **Umbrales:** 55°C (bajo) → 70°C (óptimo) → 80°C (alto) → 85°C (crítico)
- **Frecuencias:** 800 MHz (mín) → 3100 MHz (máx)
- **Check:** `sudo systemctl status smart-autotune.service`
- **Logs:** `sudo journalctl -u smart-autotune.service -f`

### Network Optimize
- **DNS:** 1.1.1.1 (Cloudflare)
- **Optimización:** Latencia, throughput, estabilidad TCP
- **Check:** `resolvectl status`

### Input Remapper (Teclado)
- **Hardware:** Eurocase EUKM-419 (USB)
- **Función:** +50% scroll, mapeo de controles
- **Check:** Usar scroll en cualquier app

## 🔗 Dependencias
- **Utilizado por:** Sistema completo (PC optimization)
- **Base de:** Estabilidad general del sistema

## ✨ Features
- ✅ Auto-start en boot
- ✅ Monitoreo en tiempo real
- ✅ Logging automático
- ✅ Sin intervención manual
- ✅ Estado siempre actualizado
- ✅ Fácil habilitar/deshabilitar

## 🚀 Gestión
```bash
# Ver estado
sudo systemctl list-units --type=service | grep -E "smart|network|input"

# Ver logs
sudo journalctl -u smart-autotune.service -f

# Reiniciar
sudo systemctl restart smart-autotune.service

# Habilitar en boot
sudo systemctl enable smart-autotune.service

# Desactivar
sudo systemctl disable smart-autotune.service
sudo systemctl stop smart-autotune.service
```

---
**Tipo:** PC Infrastructure | **Estado:** Production Ready | **Integración:** OSIRIS v2.0
