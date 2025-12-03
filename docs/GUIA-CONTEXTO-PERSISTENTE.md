# Guía Rápida - CONTEXTO PERSISTENTE

## Para Juanito: Cómo funciona tu nuevo sistema de contexto persistente

---

## El Problema que Solvimos

Antes: James Web tenía que leer 7 archivos diferentes para entender el proyecto
- PROYECTO-INFO.md
- FASES.md
- BITACORA.md
- ESTRUCTURA-EXPLICADA.md
- REVISION-COMPLETA-20251104.md
- PLAN-ACCION-INMEDIATO.md
- paleta-colores.md

**Resultado:** Contexto disperso, información duplicada, pérdida potencial de detalles

---

## La Solución: CONTEXTO-PERSISTENTE.md

**Un archivo único** que consolida TODA la información del proyecto en un solo lugar.

### ¿Qué es?
Un dashboard consolidado que sirve como **fuente única de verdad** del proyecto Guadis.

### ¿Dónde está?
```
/home/juan/Escritorio/osiris/proyectos/guadis/CONTEXTO-PERSISTENTE.md
```

### ¿Cuándo se usa?
**AL INICIO DE CADA SESIÓN CON JAMES WEB**

---

## Cómo Funciona (Proceso Automático)

### Sesión Actual (Primera vez)

1. ✅ **Creado CONTEXTO-PERSISTENTE.md** (15 KB)
   - 10 secciones con toda la información del proyecto
   - Consolidación de 7 archivos en 1
   - Estructurado para lectura rápida

2. ✅ **Actualizada BITACORA.md**
   - Nueva entrada explicando el archivo
   - Instrucciones para futuras sesiones

3. ✅ **Esta guía (GUIA-CONTEXTO-PERSISTENTE.md)**
   - Explicación en lenguaje humano
   - Cómo mantener y actualizar el archivo

### Sesiones Futuras

Cuando inicies una nueva sesión con James Web:

1. **James Web LEERÁ automáticamente:**
   ```
   CONTEXTO-PERSISTENTE.md (PRIMERO)
   ↓
   Entiende estado actual del proyecto
   ↓
   Consulta próximos pasos
   ↓
   Comienza tareas según timeline
   ```

2. **Después de hacer cambios:**
   - Actualiza CONTEXTO-PERSISTENTE.md si son cambios significativos
   - Actualiza BITACORA.md con entrada de cambios
   - Mantiene sincronización entre ambos

---

## Las 10 Secciones Explicadas

### 1. INFORMACIÓN GENERAL
**Qué contiene:**
- Cliente: Guadalupe Juarez
- Proyecto: Guadis
- Descripción, ubicación, fecha creación
- Fase actual y progreso total

**Para qué sirve:** Referencia rápida de qué proyecto es y dónde estamos

### 2. ESTADO ACTUAL
**Qué contiene:**
- Progreso por sección (%)
- Bloqueantes críticos
- Próximas acciones inmediatas

**Para qué sirve:** Entender qué está hecho, qué falta y qué nos bloquea

### 3. ESTRUCTURA FINANCIERA
**Qué contiene:**
- Presupuesto total: $1,000 USD
- Desglose por fases
- Plan de pagos en cuotas
- Estado de pagos recibidos

**Para qué sirve:** Control de dinero y saber si podemos avanzar

### 4. ESPECIFICACIONES TÉCNICAS
**Qué contiene:**
- Stack: HTML + SCSS + JavaScript
- Requerimientos (Lighthouse 95+, responsive, etc.)
- Paleta de colores definida
- Tecnologías a usar

**Para qué sirve:** Qué tecnologías usar y cómo hacer las cosas

### 5. ESTRUCTURA DEL PROYECTO
**Qué contiene:**
- Diagrama completo de carpetas
- Estado de cada archivo (Completado/En Progreso/No iniciado)
- Qué va en cada carpeta

**Para qué sirve:** Saber dónde poner cada archivo y qué falta

### 6. HISTORIAL RECIENTE
**Qué contiene:**
- Últimos cambios realizados
- Decisiones técnicas tomadas
- Metodología implementada

**Para qué sirve:** Saber qué se hizo recientemente y por qué

### 7. CONTACTO Y REFERENCIAS
**Qué contiene:**
- Datos del cliente
- Ubicación de documentos
- Links a archivos importantes

**Para qué sirve:** Encontrar rápido lo que necesito

### 8. TIMELINE ESTIMADO
**Qué contiene:**
- Hitos planificados
- Fechas estimadas
- Cuándo cobrar cada cuota

**Para qué sirve:** Saber si vamos a tiempo y cuándo se supone entreguemos

### 9. INSTRUCCIONES PARA JAMES WEB
**Qué contiene:**
- Cómo usar este archivo
- Reglas de actualización
- Qué requiere actualizar este archivo

**Para qué sirve:** Que James Web sepa cómo funciona el sistema

### 10. NOTAS FINALES
**Qué contiene:**
- Fortalezas del proyecto
- Riesgos identificados
- Próxima sesión recomendada

**Para qué sirve:** Entender en qué estado estamos y qué podría salir mal

---

## ¿Cuándo Actualizar CONTEXTO-PERSISTENTE.md?

### ACTUALIZAR SI: (Cambios Significativos)
- ✅ Cambio de fase o progreso > 20%
- ✅ Nueva información de cliente
- ✅ Cambios en stack tecnológico
- ✅ Nuevos bloqueantes críticos
- ✅ Cambios en timeline o fechas
- ✅ Nuevos documentos importantes creados

### NO ACTUALIZAR SI: (Cambios Menores)
- ✗ Cambios en archivos HTML/CSS (actualizas en BITACORA.md)
- ✗ Correcciones de errores pequeños
- ✗ Mejoras de performance
- ✗ Cambios en comentarios de código

**Regla Simple:** Si otro miembro del equipo necesita saber esto para continuar el proyecto, actualiza este archivo.

---

## Cómo Actualizar el Archivo

### Paso 1: Lee el archivo actual
```bash
cat /home/juan/Escritorio/osiris/proyectos/guadis/CONTEXTO-PERSISTENTE.md
```

### Paso 2: Identifica la sección a actualizar
Ejemplo: Sección 2 (ESTADO ACTUAL)

### Paso 3: Edita solo esa sección
No toques el resto del archivo, solo actualiza lo que cambió

### Paso 4: Actualiza fecha al final
```markdown
**Última Actualización:** 2025-11-05 10:30:00
```

### Paso 5: Agrega entrada en BITACORA.md
Explica qué cambios hiciste y por qué

---

## Ejemplo de Actualización

### Escenario: Ya contactaste al cliente y tienes requirements

**Qué actualizar en CONTEXTO-PERSISTENTE.md:**

Sección 2 (ESTADO ACTUAL):
```markdown
### Bloqueantes Críticos
- ⚠️ CRÍTICO: Contacto con cliente NO ESTABLECIDO
```

**Cambiar a:**
```markdown
### Bloqueantes Críticos
- ✅ CONTACTO ESTABLECIDO: Reunión agendada para 2025-11-05
- ⏳ PENDIENTE: Assets del cliente (logo, imágenes, textos)
- ⏳ PENDIENTE: Aprobación de wireframes
- ⏳ PENDIENTE: Confirmación de dominio
```

Sección 5 (ESTRUCTURA DEL PROYECTO):
```markdown
### ❌ NO INICIADOS
- Wireframes (01-DISENO/wireframes/)
```

**Cambiar a:**
```markdown
### ⏳ EN PROGRESO
- Wireframes (01-DISENO/wireframes/) - Basados en requirements del cliente
```

**En BITACORA.md agregarias:**
```markdown
## [2025-11-05] - [10:30:00]
### Fase Actual: 1 - Landing Page Profesional
### Cambios Realizados:
- ✅ Contacto con Guadalupe Juarez establecido
- ✅ Reunión de requirements completada
- ✅ Assets provisionales recibidos
- ✅ Comenzado desarrollo de wireframes

### Actualizado en CONTEXTO-PERSISTENTE.md:
- Bloqueantes críticos reducidos de 4 a 3
- Progreso Estado Actual actualizado
- Timeline ajustado según fecha real de reunión
```

---

## Beneficios que Recibes

### 1. Contexto Persistente
- Cada sesión de James Web comienza leyendo TODO el contexto del proyecto
- No hay pérdida de información entre sesiones
- Decisiones consistentes basadas en información actual

### 2. Referencia Rápida
- En lugar de buscar en 7 archivos, tienes 1
- Busca la sección que necesitas y listo
- Más rápido para tomar decisiones

### 3. Menos Duplicación
- Antes la información estaba en 7 lugares
- Ahora está centralizada en 1 lugar
- Menos confusión, menos errores

### 4. Escala Mejor
- A medida que el proyecto crece, este archivo crece con él
- Sigue siendo fácil de leer y navegar
- Metodología probada

### 5. Auditoría Limpia
- Todo lo importante está documentado
- Fácil ver qué se hizo, cuándo y por qué
- Si el cliente pregunta, tienes la información lista

---

## Checklist: ¿Está funcionando correctamente?

Cada vez que uses James Web:

- [ ] Leo CONTEXTO-PERSISTENTE.md al inicio
- [ ] Entiendo el estado actual del proyecto
- [ ] Sé qué es el próximo paso a hacer
- [ ] Sé cuánto dinero se ha recibido
- [ ] Sé qué está bloqueando el progreso
- [ ] Sé en qué fase estamos
- [ ] Sé cuándo se supone entreguemos
- [ ] Actualizo el archivo si hay cambios significativos
- [ ] Actualizo BITACORA.md con mis cambios

Si puedes marcar TODO, el sistema está funcionando perfectamente.

---

## Soporte

### ¿Qué pasa si olvidamos actualizar el archivo?

No pasa nada crítico. BITACORA.md sigue siendo la fuente de verdad de los cambios detallados.

CONTEXTO-PERSISTENTE.md es como un "dashboard" que resume lo más importante.

Pero es mejor actualizarlo para que James Web tenga contexto fresco.

### ¿Se puede borrar este archivo?

No. Sin este archivo, James Web perdería contexto entre sesiones.

Es el pilar del sistema.

### ¿Se puede dividir en varios archivos?

Sí, pero no es recomendado. El valor está en tener TODO en UN LUGAR.

Si crece demasiado, puede dividirse por proyecto, pero para Guadis debe ser 1 archivo.

---

## Resumen Final

**CONTEXTO-PERSISTENTE.md es:**
- ✅ Tu dashboard del proyecto
- ✅ La fuente única de verdad
- ✅ El punto de referencia para cada sesión
- ✅ Tu mejor amigo para no perder contexto

**Úsalo, mantenlo actualizado, y James Web siempre sabrá dónde estamos en el proyecto.**

---

*Creado: 2025-11-04*
*Por: James Web (Claude Code)*
*Para: Juanito y el Proyecto Guadis*
