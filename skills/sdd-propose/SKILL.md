---
name: sdd-propose
description: Propuesta estructurada de cambio con intención, alcance, enfoque y capacidades. Usar cuando el usuario quiere formalizar intención/alcance antes de escribir specs.
---

# SDD Propose (declarativo)

## Activación

Activa cuando el usuario quiere formalizar intención/alcance/enfoque antes de escribir specs. Requiere nombre del cambio (kebab-case).

## Entradas esperadas

- Nombre del cambio (ej. `add-dark-mode`) — obligatorio.
- Contexto previo: `exploration` pegada (opcional pero recomendada), restricciones, criterios de aceptación deseados.

## Procedimiento

1. **Valida nombre** kebab-case. Si no lo da, propone uno.
2. **Redacta** las secciones con el contenido que el usuario aportó; si falta, marca supuesto.
3. **Corta ambigüedad**: cada "En alcance" debe ser un entregable concreto; cada "Fuera de alcance" evita scope creep.
4. **Mapea capacidades** afectadas (nuevo vs modificado) — será el contrato para `sdd-spec`.

## Salida

```markdown
# Proposal — <Título> (`<change-name>`)

## Intent
Qué problema resolvemos, para quién, por qué ahora.

## Scope

### In Scope
- Entregable concreto 1
- Entregable concreto 2

### Out of Scope
- Explícitamente excluido 1

## Approach
Resumen técnico de alto nivel (sin detallar diseño).

## Capabilities

### New Capabilities
- `capability-a` — breve descripción

### Modified Capabilities
- `capability-b` — qué cambia y por qué

## Risks & Mitigations
| Riesgo | Mitigación |
|---|---|

## Open Questions
- [ ] Pregunta bloqueante 1

## Aprobación
> El usuario confirma "aprobado" para continuar a `sdd-spec`.
```

El usuario guarda el bloque donde prefiera (ej. `openspec/changes/<name>/proposal.md`). No lo escribes tú.

## Límites

- No crea directorios ni lee `openspec/specs/` automáticamente.
- No persiste en Engram.
- No inventa capacidades sin base en el contexto aportado.

> Traza: adapta `internal/assets/skills/sdd-propose/SKILL.md` (sección Write proposal.md) a salida en chat.
