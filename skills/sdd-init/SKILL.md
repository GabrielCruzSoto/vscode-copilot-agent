---
name: sdd-init
description: Inicialización declarativa de contexto SDD (stack, convenciones, capacidades de testing, modo) sin escritura automática. Usar cuando el usuario pide iniciar SDD, inicializar contexto o no existe contexto previo para un cambio.
---

# SDD Init (declarativo)

## Activación

Activa cuando el usuario pide `iniciar SDD`, `sdd-init`, inicializar contexto del proyecto, o no existe contexto previo para un cambio nuevo.

## Entradas esperadas

Pide solo lo que falte; no exijas todo:

- Raíz del workspace (monorepo o repo único) y rutas de proyectos relevantes.
- Contenido pegado de `package.json` / `go.mod` / `pyproject.toml` / `Cargo.toml` (si existen) o descripción del stack.
- Comandos de test/lint/typecheck/formatter que el proyecto usa (o "no hay").
- Preferencia de idioma para artefactos técnicos (por defecto inglés).

## Procedimiento

1. **Identifica proyectos in-scope**: con lo que el usuario pegue, lista cada proyecto detectado (ruta relativa + stack + convenciones visibles).
2. **Capacidades de testing**: por proyecto, recoge runner, comando, capas (unit/integration/e2e), coverage, linter, type checker, formatter. Si no hay, declara `sin runner`.
3. **Resuelve Strict TDD**: verdadero solo si el usuario confirma un comando de test a nivel workspace que cubra todos los proyectos in-scope y lo marca explícitamente; en cualquier otro caso, `strict_tdd: false` y explica por qué (falta comando global, proyectos descubiertos vacíos, etc.).
4. **Persistencia**: no escribas `openspec/config.yaml`, `.atl/skill-registry.md` ni Engram. Produce un bloque Markdown listo para copiar que el usuario guarde donde corresponda.
5. **Salida estructurada**: enumera artefactos sugeridos (path + contenido resumido) y `next_recommended`.

## Salida

```markdown
# Init — <proyecto>

## Proyectos in-scope
| Ruta | Stack | Convenciones |
|---|---|---|
| ./ | Node 22 + Go 1.25 | Conventional Commits, pnpm |

## Capacidades de testing
| Proyecto | Runner | Comando | Capas | Linter | TypeCheck | Formatter |
|---|---|---|---|---|---|---|
| ./ | Vitest | `pnpm test` | unit | ESLint | tsc --noEmit | Prettier |

## Strict TDD
`strict_tdd: false` — sin comando workspace-wide que cubra todos los proyectos.

## Artefactos sugeridos (copiar manualmente)
- `openspec/config.yaml` → ...
- `.atl/skill-registry.md` → (lista de skills locales de este agente)

## Próximo paso
`sdd-explore` sobre <tema> o `sdd-propose` si la idea ya está clara.
```

## Límites

- No accede al filesystem, no ejecuta detección automática, no escribe archivos.
- Si el usuario no pega contenido, trabaja con lo disponible y marca cada fila no confirmada como **supuesto**.
- No invoca MCPs, Engram, `gentle-ai`, ni subagentes.

> Traza: adapta `internal/assets/skills/sdd-init/SKILL.md` eliminando `references/init-details.md` como ejecución, `Engram` y creación automática de `openspec/`.
