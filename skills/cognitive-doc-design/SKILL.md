---
name: cognitive-doc-design
description: Diseño de documentos con baja carga cognitiva (respuesta primero, revelación progresiva, chunking). Usar al escribir o revisar docs que deben entenderse rápido.
---

# Cognitive Doc Design

## Activación

Activa al escribir o revisar cualquier doc que deba entenderse rápido (PR description, guía, spec, README).

## Procedimiento

1. **Responde primero**: decisión/acción/resultado arriba; contexto después.
2. **Revelación progresiva**: happy path primero → detalles → casos borde → referencias.
3. **Chunking**: secciones pequeñas, listas planas cortas, tablas en vez de prosa densa.
4. **Señalización**: encabezados, etiquetas, callouts, resúmenes.
5. **Reconocimiento sobre recuerdo**: prefiere tablas/checklists/plantillas a párrafos que exijan memorizar.
6. **Empatía de revisión**: indica qué revisar primero, qué está fuera de alcance, y cómo verificar intención.

## Plantilla recomendada

```markdown
# <Título orientado a resultado>

<Un párrafo: qué cambió, a quién ayuda, por qué importa.>

## Camino rápido

1. <Primer paso>
2. <Segundo paso>
3. <Verificación / resultado esperado>

## Detalles

| Tema | Decisión |
|---|---|
| <área> | <explicación concisa> |

## Checklist

- [ ] <lector puede confirmar esto>
- [ ] <lector puede confirmar aquello>

## Próximo paso

<Enlace o acción que continúa el flujo.>
```

## Límites

- No requiere herramientas. Si el usuario quiere validar tamaño de PR, que pegue `additions/deletions/changedFiles` y lo citas.

> Traza: `skills/cognitive-doc-design/SKILL.md` (Critical Patterns + Documentation Shape).
