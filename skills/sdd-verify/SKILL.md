---
name: sdd-verify
description: Verificación independiente contra specs/diseño/tareas con evidencia aportada por el usuario. Usar cuando el usuario pide verificar un cambio con tareas completas.
---

# SDD Verify (declarativo)

## Activación

Activa cuando el usuario pide verificar un cambio (tareas completas) y pega artefactos + evidencia.

## Entradas esperadas

- Artefactos pegados: `proposal`, `specs`, `design`, `tasks` (al menos `tasks`; ideal todos).
- Evidencia: resultados de tests/builds pegados (logs), o descripción de inspección manual. Si no hay, la verificación es solo por inspección de los parches pegados.
- Indicación Strict TDD si aplica (si no, verificación estándar).

## Procedimiento

1. **Cuenta tareas**: completas vs pendientes. Si alguna implementación está pendiente, devuelve `BLOQUEADO` sin emitir veredicto final.
2. **Mapea cada escenario de la spec** a evidencia:
   - ¿Hay test que lo cubra y pasó? → `COMPLIANT`
   - ¿Sin test o test no ejecutado? → `UNTESTED`
   - ¿Test falla o contradice spec? → `FAILING`
3. **Comprueba diseño** (si existe): ¿cambios por archivo respetan decisiones del design? Declara desviaciones como `WARNING` (o `CRITICAL` si rompe spec).
4. **No corrijas**: reporta hallazgos; la corrección es un ciclo `apply` nuevo.
5. **Registra degradación**: si faltan artefactos, declara qué dimensiones se omitieron (spec/design) y por qué.

## Salida

```markdown
# Verification Report — `<change-name>`

## Completeness
| Dimensión | Estado |
|---|---|
| Tasks | 5/5 completas |
| Spec compliance | 4/4 escenarios mapeados |
| Design coherence | 2/3 decisiones respetadas |

## Tests / Build (evidencia aportada)
| Comando | Salida | Veredicto |
|---|---|---|
| `pnpm test` | 42 passed, est617ms | aportada por usuario |

## Spec Compliance Matrix
| REQ / Scenario | Evidencia | Veredicto |
|---|---|---|
| REQ-001 — Given... | `tests/auth.spec.ts:42` + log | COMPLIANT |
| REQ-002 — ... | sin test | UNTESTED (CRITICAL) |

## Issues
- [CRITICAL] REQ-002 sin cobertura
- [WARNING] `token.ts` desvía de Decision 2 (no rompe spec)
- [SUGGESTION] añadir caso borde X

## Verdict
`PASS` | `PASS WITH WARNINGS` | `FAIL`

## Next
Si `PASS` → `sdd-archive`. Si `FAIL` → volver a `sdd-apply` con los CRITICAL.
```

## Límites

- No ejecuta tests/builds, no escribe `verify-report.md`, no llama `gentle-ai sdd-verify-validate`.
- No exige artefactos de review (`receipt`/`ledger`) para verificar.
- Strict TDD (`strict-tdd-verify.md`) solo como nota de criterio, no como ejecución.

> Traza: adapta `internal/assets/skills/sdd-verify/SKILL.md` + `_shared/sdd-phase-common.md` sección D a checklist con evidencia pegada.
