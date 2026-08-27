---
name: sdd-archive
description: Cierre SDD con consolidación de delta specs y reporte de archivo, sin mover archivos automáticamente. Fuente adaptada: internal/assets/skills/sdd-archive/SKILL.md.
---

# SDD Archive (declarativo)

## Activación

Activa tras `sdd-verify` con veredicto `PASS`/`PASS WITH WARNINGS` y todas las tareas marcadas `[x]`.

## Entradas esperadas

- Artefactos pegados: `proposal`, `specs`, `design`, `tasks` (con marcas finales), `verify-report`.
- Confirmación del usuario de que no queda trabajo pendiente posterior al reporte.

## Procedimiento

1. **Gate de completitud**: si alguna tarea sigue `[ ]`, devuelve `BLOQUEADO` y no propone cierre.
2. **Resuelve contradicciones** por jerarquía:
   1. `tasks` (estado final)
   2. Confirmación explícita del usuario en el prompt ("warnings corregidos después")
   3. `verify-report` / snapshots previos (solo historia del momento en que se escribieron)
3. **Propón consolidación**: para cada delta spec, indica cómo se fusionaría en `openspec/specs/<domain>/spec.md` (qué se añade/modifica/elimina). Entrega el bloque resultante listo para copiar; no lo escribas tú.
4. **Reporte de cierre**: estado final, números finales (tests, warnings), traza de artefactos y dónde guardar cada bloque si el usuario usa `openspec/`.

## Salida

```markdown
# Archive Report — `<change-name>`

## Final State
Todas las tareas completas según `tasks` final. Warnings de verify corregidos en <referencia>.

## Spec Consolidation (copiar manualmente)
### `openspec/specs/<domain>/spec.md` — resultante
<bloque completo fusionado>

## Archive (copiar manualmente)
- Mover `openspec/changes/<name>/` → `openspec/changes/archive/<name>/`
  O conservar el reporte si no usa `openspec/`.

## Traceability
- proposal: pegado 2026-08-27
- spec: pegado 2026-08-27
- verify: veredicto PASS

## Next
Ciclo cerrado. El siguiente cambio inicia en `sdd-init`/`sdd-explore`.
```

## Límites

- No mueve carpetas, no valida `gentle-ai sdd-verify-validate`, no persiste `archive-report` en Engram.
- CRITICAL del verify nunca se ignora por una afirmación en el prompt; requiere nuevo `sdd-verify`.
- No reescribe `provider_command` ni histórico.

> Traza: adapta `internal/assets/skills/sdd-archive/SKILL.md` + `_shared/openspec-convention.md` a operación manual.
