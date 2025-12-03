# SETUP_TMUX_SHARED.sh - Automated Tmux Shared Socket Configuration

## Overview

Script automatizado que configura acceso compartido de tmux entre usuarios `root` y `juani` en **4 pasos dentro de una sola ejecución**.

Resuelve el problema:
```
error connecting to /tmp/tmux-1000/default (No such file or directory)
```

## Quick Start

```bash
bash /home/juan/Escritorio/osiris/core/scripts/utils/SETUP_TMUX_SHARED.sh
```

## What It Does - 4 Pasos Automatizados

### PASO 1: Crear configuración de socket compartido
- Crea archivo: `/home/juan/Escritorio/osiris/core/config/tmux-shared.conf`
- Configura socket en: `/tmp/tmux-osiris-shared/socket`
- Establece permisos: `666` (rw-rw-rw-)
- Crea alias: `tmux`, `osiris-tmux-main`, `osiris-tmux-work`, `osiris-tmux-list`

### PASO 2: Actualizar scripts de inicialización
- **INIT_OSIRIS_FULL.sh**: Agrega `-S` flag para usar socket compartido
- **/root/.bashrc**: Sourcea `tmux-shared.conf`
- **/home/juan/.bashrc**: Sourcea `tmux-shared.conf`
- Mata sesiones antiguas de tmux (sin socket compartido)

### PASO 3: Testing automático
Verifica:
- ✅ Acceso desde usuario actual
- ✅ Acceso desde usuario root
- ✅ Permisos del socket (666)

### PASO 4: Guardar en Git + BITACORA
- Crea commit en git
- Actualiza `BITACORA.md` con log de ejecución
- Muestra resumen final

## Result

Después de ejecutar:

```
Socket: /tmp/tmux-osiris-shared/socket
Permisos: srw-rw-rw- (666)
Usuarios: root ✅ | juani ✅
Sesiones: main, work01 (compartidas)
```

## Usage Examples

### Después de ejecutar el script:

```bash
# Juani puede listar sesiones sin error
$ tmux list-sessions
main: 1 windows (created Wed Nov 12 15:32:30 2025)
work01: 1 windows (created Wed Nov 12 15:32:30 2025)

# Root también tiene acceso
$ sudo tmux list-sessions
main: 1 windows (created Wed Nov 12 15:32:30 2025)
work01: 1 windows (created Wed Nov 12 15:32:30 2025)

# Usar aliases creados
$ osiris-tmux-main          # Adjuntar a sesión main
$ osiris-tmux-work          # Adjuntar a sesión work01
$ osiris-tmux-list          # Listar sesiones
```

## Technical Details

### Socket Compartido
```
Ubicación: /tmp/tmux-osiris-shared/socket
Permisos: 666 (rw-rw-rw-)
Propietario: root
Acceso: root ✅ | juani ✅
```

### Variables de Entorno (en tmux-shared.conf)
```bash
export TMUX_SOCKET_DIR="/tmp/tmux-osiris-shared"
export TMUX_SOCKET="/tmp/tmux-osiris-shared/socket"
```

### Archivos Modificados
- `core/config/tmux-shared.conf` - CREADO
- `core/scripts/core/INIT_OSIRIS_FULL.sh` - ACTUALIZADO
- `/root/.bashrc` - ACTUALIZADO
- `/home/juan/.bashrc` - ACTUALIZADO
- `core/metadata/BITACORA.md` - ACTUALIZADO

## Persistence

La configuración es **persistente** porque:

1. **Archivo de configuración** guardado en git
2. **.bashrc files** cargan configuración en cada sesión
3. **INIT_OSIRIS_FULL.sh** recrea socket en cada startup
4. **Permisos 666** permiten acceso sin cambios de usuario

## Idempotence

El script es **idempotente** = puedes ejecutarlo múltiples veces sin problemas:

```bash
# Primera ejecución: Configura todo
bash SETUP_TMUX_SHARED.sh

# Segunda ejecución: Verifica y actualiza
bash SETUP_TMUX_SHARED.sh

# Tercera ejecución: Lo mismo
bash SETUP_TMUX_SHARED.sh
```

## Troubleshooting

### Socket no existe después de ejecutar
```bash
# Verificar que el directorio existe
ls -lh /tmp/tmux-osiris-shared/

# Si no existe, ejecutar el script nuevamente
bash SETUP_TMUX_SHARED.sh
```

### Permisos incorrectos
```bash
# Verificar permisos
stat /tmp/tmux-osiris-shared/socket

# Si no son 666, ejecutar el script nuevamente
bash SETUP_TMUX_SHARED.sh
```

### Sesiones antiguas causando problemas
```bash
# El script automáticamente mata sesiones antiguas
# Pero si hay problemas, puedes:
tmux kill-server
bash SETUP_TMUX_SHARED.sh
```

## Integration with OSIRIS Startup

El script es automáticamente ejecutado cuando:

1. Se ejecuta `INIT_OSIRIS_FULL.sh` (que carga `.bashrc`)
2. `.bashrc` sourcea `tmux-shared.conf`
3. Socket compartido está listo antes de crear sesiones

## Related Files

```
/home/juan/Escritorio/osiris/
├── core/
│   ├── config/
│   │   └── tmux-shared.conf         ← Configuración compartida
│   ├── scripts/
│   │   ├── utils/
│   │   │   ├── SETUP_TMUX_SHARED.sh         ← Este script
│   │   │   └── SETUP_TMUX_SHARED_README.md  ← Esta documentación
│   │   └── core/
│   │       └── INIT_OSIRIS_FULL.sh          ← Usa socket compartido
│   └── metadata/
│       └── BITACORA.md                      ← Log de ejecuciones
└── /root/.bashrc                            ← Carga configuración
└── /home/juan/.bashrc                      ← Carga configuración
```

## Performance

- **Tiempo total**: ~2-3 segundos
- **Pasos paralelos**: Ninguno (ejecutan secuencialmente)
- **I/O**: Mínimo (solo lectura/escritura de archivos pequeños)
- **CPU**: Bajo (solo comandos de bash)

## Safety

- ✅ No borra datos
- ✅ Idempotente (seguro ejecutar múltiples veces)
- ✅ Verifica antes de sobrescribir
- ✅ Hace backup automático en git
- ✅ Testing automático de cambios

## Version History

- **v1.0** (2025-11-12): Initial release
  - 4-step automated setup
  - Automated testing
  - Git integration

## Author

© 2025 Juan F Jauregui - OSIRIS Project v1.1

## License

Parte del proyecto OSIRIS - Licencia MIT
