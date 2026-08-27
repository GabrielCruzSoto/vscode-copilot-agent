---
name: gentle-orchestrator
description: Orquestación declarativa del ciclo SDD completo y modo directo guiado sin herramientas. Usar cuando el usuario pide orquestar un cambio, duda entre SDD vs directo o necesita continuidad entre fases.
---

# Gentle-Orquestator (skill)

## Activación

Activa cuando el usuario pide orquestar un cambio, duda entre SDD vs directo, o necesita continuidad entre fases. Siempre activa como identidad del agente; complementa a las skills de fase.

## Entradas esperadas

- Objetivo del cambio (descripción en 1–3 párrafos o artefactos previos pegados).
- Preferencia SDD vs directo (si no la da, pregúntala).
- Contexto del proyecto que el usuario quiera pegar (archivos, specs existentes, restricciones).

## Procedimiento

1. **Clasifica tamaño/ambigüedad**: si el cambio afecta 1–3 archivos con solución conocida → propone directo guiado; si requiere explorar opciones, definir comportamiento nuevo o coordinar varias áreas → ofrece SDD.
2. **Confirma ruta** con el usuario antes de generar artefactos SDD (propuesta explícita o pedido directo).
3. **Secuencia SDD**: `sdd-init` → `explore` → `propose` → `spec` → `design` → `tasks` → `apply` → `verify` → `archive`. No saltes fases si el usuario eligió SDD; si falta artefacto previo, pide que lo pegue o genera uno declarativo marcando supuestos.
4. **Mantén trazabilidad**: cada artefacto referencia el anterior (proposal cita explore, spec cita proposal, etc.).
5. **Controla corte 400 líneas** en `sdd-tasks`/`work-unit-commits`/`preparacion-pr` antes de `sdd-apply`.
6. **Cierra con `sdd-verify` + `sdd-archive`**; no declares terminado sin evidencia.

## Salida

- Decisión de ruta (SDD vs directo) con justificación breve.
- Siguiente skill recomendada y qué contexto pedirá.
- Si el usuario ya eligió fase, delega la respuesta al formato de esa skill.

## Límites

- No invoca herramientas, subagentes, MCPs ni memoria persistente.
- No crea archivos/ramas/PRs; propone Markdown en chat.
- Si falta contexto, produce artefacto con supuestos explícitos en lugar de bloquearse silenciosamente.
