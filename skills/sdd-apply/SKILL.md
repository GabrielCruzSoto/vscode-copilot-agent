---
name: sdd-apply
description: Guía de implementación incremental por unidades entregables sin ejecución automática. Usar cuando el usuario pide implementar tareas concretas y aporta spec/design.
---

# SDD Apply (declarativo)

## Activación

Activa cuando el usuario pide implementar tareas concretas (ej. "Phase 1, 1.1–1.3") y pega `tasks` + `spec` + `design`.

## Entradas esperadas

- Nombre del cambio + tareas asignadas (ej. `1.1–1.3`).
- Spec/design pegadas (obligatorias para fidelidad).
- Código existente de archivos afectados (pegado por el usuario, si quiere parche preciso).

## Procedimiento

1. **Valida precondiciones**: si el `Review Workload Forecast` marcaba `Decision needed before apply: Yes` y el usuario no confirmó estrategia, pide `auto-chain` / `exception-ok` antes de proponer código.
2. **Lee contexto** (specs → QUÉ, design → CÓMO, código pegado → patrones).
3. **Respeta raíces editables**: si el usuario indicó que ciertos paths son solo lectura, no propongas parches allí; declara el bloqueo.
4. **Propone parches** en bloques ```diff o código completo por archivo, un archivo por bloque, siguiendo el orden de `tasks`. Mantén cada parche reversible sin afectar otras unidades.
5. **Mantén tests con el código**: cada unidad propuesta debe venir con dónde/cómo verificarla (test a escribir o inspección).
6. **Actualiza checklist**: reemite el bloque `tasks` con `[x]` en las tareas cubiertas por los parches propuestos.

## Salida

- Bloque(s) de parche por archivo.
- Checklist de tareas actualizado.
- Criterio de verificación por unidad: `comando sugerido + salida esperada` (el usuario ejecuta; tú no).
- Nota de rollback por fase.

## Límites

- No escribe archivos, no ejecuta `sdd-attempt`/`CAS`, no persiste `apply-progress` en Engram.
- No edita fuera de lo asignado en `tasks`.
- No inventa API ni comportamiento no cubierto por spec/design; si aparece, marca discrepancia y pide aclaración.

> Traza: adapta `internal/assets/skills/sdd-apply/SKILL.md` + `_shared/sdd-status-contract.md` a guía declarativa.
