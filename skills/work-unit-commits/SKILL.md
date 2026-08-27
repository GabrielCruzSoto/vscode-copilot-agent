---
name: work-unit-commits
description: Partición del trabajo en unidades entregables y revisables. Usar cuando se planifica implementación, se quiere partir el cambio en commits/PRs o el forecast marca riesgo de 400 líneas.
---

# Work-Unit Commits (declarativo)

## Activación

Activa cuando el usuario planifica implementación, quiere partir un cambio en commits/PRs, o el forecast marca riesgo de presupuesto 400 líneas.

## Entradas esperadas

- `tasks` o lista de cambios previstos.
- Estimación aproximada de líneas por fase (si la tiene).

## Procedimiento

1. **Agrupa por unidad entregable** (no por tipo de archivo). Cada commit/PR debe tener sentido aplicado solo.
2. **Mantén tests con el código** que verifican; docs con el cambio que explican.
3. **Cuenta historia**: cada unidad debe poder leerse como `feat(scope): <resultado>` conrollback claro.
4. **Aplica guarda SDD**:

   | Forecast | Acción |
   |---|---|
   | Low | Un solo PR |
   | Medium | Commit por work-unit, vigila 400 |
   | High | Sigue `delivery_strategy` de `tasks` — pregunta si `ask-on-risk`, corta si `auto-chain` |

## Salida

- Lista de work units propuestas con archivos, criterio de verificación y rollback.
- Mapa a PRs sugeridos si el cambio supera 400 líneas autoradas.

## Límites

- No ejecuta `git diff --stat`, `git log`, ni crea commits. El usuario aporta diffs si quiere validar tamaño.
- No impone `size:exception` sin confirmación del mantenedor.

> Traza: `skills/work-unit-commits/SKILL.md` (tabla Critical Rules y Split Examples).
