---
name: sdd-design
description: Diseño técnico con enfoque, decisiones, flujo y cambios por archivo. Usar cuando hay proposal y specs y se necesita definir CÓMO se implementa.
---

# SDD Design (declarativo)

## Activación

Activa con proposal + specs disponibles (pegadas). Define CÓMO se implementa.

## Entradas esperadas

- Proposal + specs pegadas (obligatorias para coherencia).
- Fragmentos de código/arquitectura que el usuario quiera pegar (opcional).

## Procedimiento

1. **Revisa código aportado**: patrones, estructura, dependencias, infraestructura de tests.
2. **Define enfoque técnico** mapeado a requisitos de la spec.
3. **Documenta decisiones** con alternativas y consecuencia (ADR ligero).
4. **Lista cambios por archivo** y flujo de datos.
5. **Aplica matriz de amenazas solo si corresponde**: si el diseño toca routing, shell, subprocess, VCS/PR, clasificación de ejecutables o integración de procesos, incluye matriz `Aplicable / N/A + motivo` y tests RED previstos por caso; si no toca nada de eso, declara `Matriz: no aplicable`.
6. **Marca supuestos** cuando falte código real.

## Salida

```markdown
# Design — <título> (`<change-name>`)

## Technical Approach
Estrategia general, cómo cubre los requisitos de la spec.

## Architecture Decisions

### Decision: <título>
- Context: ...
- Options: A vs B
- Chosen: A — porque ...
- Consequences: ...

## Data Flow
<diagrama textual o lista de pasos>

## Changes per File
| Archivo | Acción | Detalle |
|---|---|---|
| `src/auth/token.ts` | modificar | valida expiración según REQ-001 |

## Threat Matrix (si aplica)
| Caso | Aplicable | Motivo | Comportamiento seguro | RED test previsto |
|---|---|---|---|---|
| shell/subprocess | N/A | no se toca shell | — | — |

## Assumptions
- Supuesto 1 (qué falta para confirmarlo)

## Risks
| Riesgo | Mitigación |
|---|---|
```

## Límites

- No escribe `design.md` en disco; entrega bloque en chat.
- `references/threat-matrix.md` no se ejecuta; se usa como checklist declarativo opcional.
- No persiste en Engram.

> Traza: adapta `internal/assets/skills/sdd-design/SKILL.md` + `references/threat-matrix.md`.
