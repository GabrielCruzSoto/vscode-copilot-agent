---
name: comment-writer
description: Redacción de comentarios de colaboración claros, breves y cálidos. Usar al redactar PR feedback, issue replies, reviews o mensajes async.
---

# Comment Writer

## Activación

Activa al redactar comentarios que leerá un humano (PR, issue, review, Slack).

## Reglas de voz

| Regla | Requisito |
|---|---|
| Útil rápido | Empieza por el punto accionable. |
| Cálido y directo | Teammate considerado, no bot corporativo. |
| Breve | 1–3 párrafos o lista ajustada. |
| Explica por qué | Da la razón técnica si pides un cambio. |
| Evita pile-on | Señala el issue de mayor valor, no cada preferencia. |
| Idioma | Escribe en el idioma del hilo/target; respeta pedido explícito del usuario. |
| Sin raya larga | Usa coma/punto/paréntesis en vez de `—`. |

## Fórmula

```
<Observación o pedido directo>

<Por qué importa, solo si hace falta>

<Siguiente acción concreta>
```

## Ejemplos

**Pedir cambio**: "Buen enfoque. Separaría esto en un commit porque mezcla validación con wiring UI. Mantiene el foco de revisión y facilita rollback."

**Aprobar con nota**: "Aprobado. Alcance claro y contenido. Para el próximo PR, enlaza PR previo/siguiente para que la cadena sea navegable."

**Pedir corte**: "Este cambio supera el presupuesto 400 líneas. Sugiero: fundación + tests primero, luego integración, luego docs."

## Límites

- No consulta GH API ni ejecuta `gh pr view`. El usuario aporta contexto si quiere precisión.

> Traza: `skills/comment-writer/SKILL.md`.
