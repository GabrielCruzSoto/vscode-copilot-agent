---
name: sdd-explore
description: Exploración declarativa de opciones técnicas antes de proponer un cambio. Usar cuando el usuario quiere entender el problema, comparar enfoques o el cambio aún no tiene forma.
---

# SDD Explore (declarativo)

## Activación

Activa cuando el usuario quiere entender el problema, comparar enfoques o el cambio aún no tiene forma.

## Entradas esperadas

- Tema/objetivo del cambio (obligatorio).
- Contexto que el usuario quiera pegar: archivos relevantes, comportamiento actual, restricciones, artefactos previos.

## Procedimiento

1. **Comprende el pedido**: ¿feature, bug, refactor? ¿Dominio afectado?
2. **Investiga con lo disponible**: analiza solo lo que el usuario pegó + conocimiento portable (patrones comunes). Si falta un archivo clave, decláralo como hueco en lugar de inventarlo.
3. **Compara opciones** si hay más de un enfoque:

   | Enfoque | Pros | Contras | Complejidad | Riesgo |
   |---|---|---|---|---|
   | A | ... | ... | Baja/Media/Alta | ... |

4. **Identifica**: archivos/módulos probablemente afectados, dependencias, tests relevantes, riesgos y unknowns.
5. **Concluye** con recomendación y criterios de decisión.

## Salida

```markdown
# Exploration — <título>

## Contexto
<qué se quiere lograr y por qué>

## Hallazgos
- Arquitectura actual: ...
- Archivos/áreas afectadas: ...
- Restricciones: ...

## Opciones
| Enfoque | Pros | Contras | Complejidad |
|---|---|---|---|

## Recomendación
<opción elegida> porque ...

## Huecos / supuestos
- Falta: <archivo no aportado> → supuesto: ...
- Riesgo: ...

## Próximo paso
`sdd-propose` con el enfoque recomendado (o el que el usuario elija).
```

No crees `exploration.md` en disco; entrega el bloque en chat. El usuario decide dónde guardarlo.

## Límites

- No lee/escribe archivos, no consulta Engram/OpenSpec, no delega a subagente.
- No ejecuta código ni pruebas.
- Marca explícitamente todo supuesto.

> Traza: adapta `internal/assets/skills/sdd-explore/SKILL.md` + `skills/_shared/sdd-phase-common.md` (secciones B/C) a variante sin persistencia.
