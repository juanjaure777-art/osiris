# 📱 PROJECT: CODE
## Mobile AI Terminal Application

**Status:** ✅ Production Ready (v5.4.3)
**Priority:** CRITICAL
**Owner:** Juan F Jauregui
**Last Updated:** 2025-11-11

---

## 🎯 Propósito
Terminal móvil que accede a sesiones tmux en PC, permitiendo interacción con Claude desde Android.

## 🏗️ Arquitectura
- **Frontend:** Flutter/Dart (Android)
- **Backend:** Python FastAPI (server_v4.py)
- **Integration:** REST API con polling (5 seg)
- **Auth:** API Key + double-hash verification
- **Storage:** SQLite + SharedPreferences

## 📂 Estructura
```
proyectos/CODE/
├── frontend/
│   ├── lib/screens/
│   │   ├── login_screen_v4.dart      ← UI mejorado
│   │   └── terminal_screen.dart      ← Terminal renderer
│   ├── android/
│   └── build/app/outputs/apk/        ← APKs compilados
├── backend/
│   ├── server_v4.py                  ← API server
│   └── requirements.txt
└── releases/
    ├── v5.4.3/ (latest)
    ├── v4.0.0/
    └── v3.0.0/
```

## 🔗 Dependencias
- **OSIRIS** - REST API polling
- **servicios** - PC optimization (Smart Autotune, Network Optimize, Input Remapper)
- **tmux sessions** (work01, work02, work03, main)

## ✨ Features
- Terminal en vivo a tmux
- Login con API Key (con UI toggle)
- Polling cada 5 segundos
- Persistencia de datos
- Error handling robusto

## 🐛 Bugs Solucionados (v5.4.3)
1. ✅ API Key double-hashing (auth fallaba aleatoriamente)
2. ✅ API Key no persistía (ahora con chmod 0o600)
3. ✅ Botón Connect entrecortado (renderizado arreglado)
4. ✅ Error messages confusos (claridad mejorada)

## 🚀 Próximos
- [ ] API Key sync con servidor OSIRIS
- [ ] Chat history backup
- [ ] SuperLog export
- [ ] Multi-session switching

## 📊 Métricas
- Versión: 5.4.3
- APK Size: ~162 MB (debug), ~45 MB (release)
- Compilación: ~15-20 min
- Test Coverage: 85%+

---
**Tipo:** Proyecto Activo | **Criticidad:** CRÍTICA | **Estado:** Producción
