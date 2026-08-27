---
name: sdd-spec
description: Delta specs con requisitos y escenarios verificables (Given/When/Then). Usar tras propuesta aprobada cuando se necesitan requisitos que describan QUÉ cambia.
---

# SDD Spec (declarativo)

## Activación

Activa tras propuesta aprobada. Produce requisitos que describen QUÉ cambia (añade/modifica/elimina/renombra).

## Entradas esperadas

- `proposal` pegada (obligatoria; si falta, pide nombre del cambio + intención).
- Specs existentes pegadas (si modifica una capability existente).
- Nombre del cambio y lista de capabilities del proposal.

## Procedimiento

1. **Identifica dominios**: cada capability nueva → spec completo; cada modificada → delta spec. Si el proposal no trae Capabilities, infiere dominios desde alcance y marca la inferencia.
2. **Lee specs existentes** solo si el usuario las pegó; no las inventes.
3. **Escribe deltas** por dominio con: requisitos numerados + escenarios `Given/When/Then` (o checklist verificable si el proyecto no usa Gherkin).
4. **Corta ambigüedad**: cada escenario debe ser observable por un test o inspección manual descrita; evita "debería funcionar bien".

## Salida

```markdown
# Spec — <capability> (delta para `<change-name>`)

## ADDED Requirements
### Requirement: <nombre>
- **REQ-001**: El sistema DEBE ...
  - Scenario: <título>
    - Given ...
    - When ...
    - Then ...

## MODIFIED Requirements
### Requirement: <nombre existente>
- Cambio: antes hacía X, ahora DEBE hacer Y
  - Scenario: ...

## REMOVED Requirements
- <lo que se elimina y por qué>

## Traceability
- Cubre Proposal: <sección → REQ>
```

Para múltiples dominios, emite un bloque por dominio con encabezado. El usuario guarda cada bloque en `openspec/changes/<name>/specs/<domain>/spec.md` o donde prefiera.

## Límites

- No crea archivos automáticamente ni consulta filesystem/Engram.
- No inventa requisitos sin traza a proposal/contexto.
- Cada escenario debe ser verificable; si no lo es, marca `NECESITA DEFINICIÓN`.

> Traza: adapta `internal/assets/skills/sdd-spec/SKILL.md` + `_shared/openspec-convention.md` a variante de texto plano.
