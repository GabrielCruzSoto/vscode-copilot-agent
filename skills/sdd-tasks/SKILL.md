---
name: sdd-tasks
description: Descomposición en tareas accionables con forecast de carga y estrategia de entrega. Usar con proposal/specs/design para generar plan ejecutable ordenado.
---

# SDD Tasks (declarativo)

## Activación

Activa con proposal + specs + design pegadas. Produce plan ejecutable ordenado.

## Entradas esperadas

- Artefactos previos pegados (al menos design; idealmente proposal/specs/design).
- Preferencia de estrategia si el usuario la tiene (`ask-on-risk` | `auto-chain` | `single-pr` | `exception-ok`).

## Procedimiento

1. **Deriva tareas** de `Changes per File` + escenarios de la spec. Respeta orden de dependencias (qué debe ir primero).
2. **Estima carga** (líneas cambiadas autoradas) y decide corte:

   | Forecast | Acción |
   |---|---|
   | `≤400` líneas y foco claro | Un solo PR |
   | `>400` o foco disperso | Proponer corte en PRs encadenados |

3. **Define estrategia de entrega** y `chain strategy` (`stacked-to-main` | `feature-branch-chain` | `size-exception` | `pending`). Si `High` y no hay decisión, marca `Decision needed before apply: Yes` y pide confirmación.
4. **Numera tareas** `1.1`, `1.2` ... con criterio de terminado verificable (test/inspección) por tarea. No crees tareas vagas tipo "hacer feature".
5. **Registra matriz de amenazas** si el design la trajo: cada caso aplicable debe tener RED test previsto; `N/A` se ignora.

## Salida

```markdown
# Tasks — <título> (`<change-name>`)

## Review Workload Forecast

| Campo | Valor |
|---|---|
| Líneas estimadas | ~320 |
| Riesgo presupuesto 400 | Low / Medium / High |
| PRs encadenados recomendados | Yes / No |
| Corte sugerido | single PR / PR1 → PR2 → PR3 |
| Delivery strategy | ask-on-risk / auto-chain / single-pr / exception-ok |
| Chain strategy | stacked-to-main / feature-branch-chain / size-exception |
| Decision needed before apply | Yes / No |

## Phase 1 — Fundaciones
- [ ] 1.1 <tarea> — archivos: ... — verifica: <criterio> — depende: —
- [ ] 1.2 <tarea> — ...

## Phase 2 — Integración
- [ ] 2.1 ...

## Rollback
Revertir Phase N deja <qué se retira sin afectar resto>.

## Next
`sdd-apply` sobre Phase 1 (1.1–1.2) cuando el usuario confirme.
```

## Límites

- No escribe `tasks.md` en disco; entrega bloque en chat.
- No actualiza `mem_update` ni mueve archivos.
- Si faltan artefactos, degrada: con solo tasks → plan sin coherencia spec/design (y lo declara).

> Traza: adapta `internal/assets/skills/sdd-tasks/SKILL.md`; mantiene Review Workload Forecast como herramienta de corte manual.
