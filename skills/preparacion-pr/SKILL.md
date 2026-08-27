---
name: preparacion-pr
description: Preparación declarativa de PRs revisables dentro del presupuesto 400 líneas y con trazabilidad a issue. Fusiona y adapta skills/branch-pr y skills/chained-pr a modo sin CLI.
---

# Preparación de PR (declarativo)

## Activación

Activa al preparar un PR o al decidir cómo partir un cambio grande. No crea ramas/PRs; propone contenido listo para copiar.

## Entradas esperadas

- Issue/tarea que motiva el PR (si existe) y su estado de aprobación.
- `tasks` o lista de commits/unidades entregables.
- Números de cambio (additions/deletions/changedFiles) si el usuario los aporta.

## Procedimiento

1. **Valida precondición**: cada PR debe referenciar un issue/tarea aprobado. Si no existe, declara el faltante y ofrece formato `Closes #N` para el body.
2. **Presupuesto 400 líneas** (`additions + deletions` autoradas, excluyendo goldens generados si se indican):
   - `≤400` y foco claro → un solo PR.
   - `>400` → propone corte **antes** de detallar PR.
3. **Elige estrategia** (pregunta al usuario si no la dio):

   | Estrategia | Cuándo | Nota |
   |---|---|---|
   | Stacked a `main` | Cada slice puede aterrizar independiente | Diff por slice debe aislarse; si no, acepta `size:exception` con justificación |
   | Feature Branch Chain (tracker) | Feature atómica que integra junta | Requiere que el mantenedor publique ramas `slice/*` en upstream; el contribuidor solo no puede forzarla |

   No mezcles estrategias tras elegir.
4. **Compone body** por PR siguiendo plantilla honesta (ver salida). No marques `[x]` que no puedas probar con lo aportado; registra pendientes como `Pending repository workflow actions`.
5. **Registra dependencias**: diagrama breve con `📍` en el PR actual, `size:exception` si aplica.

## Salida

```markdown
## 🔗 Linked Issue
Closes #<N>

## 🏷️ PR Type
- [x] type:feature  (exactamente uno)

## 📝 Summary
Un párrafo: qué + por qué.

## 📂 Changes
| Archivo | Líneas | Notas |
|---|---|---|

## 🧪 Test Plan
Comandos ejecutados por el usuario + resultado observado (o "pendiente").

## ✅ Contributor Checklist
- [ ] cada claim refleja lo aportado; pendientes listados abajo

## Pending repository workflow actions
- [ ] `type:feature` requiere instrucción directa del mantenedor (si aplica)
- [ ] `size:exception` requiere justificación documentada + autoridad

## 💬 Notes for Reviewers
Cadena: tracker → PR1 (📍) → PR2 · Merge order: ... · Fuera de alcance: ...
```

## Límites

- No ejecuta `git`, `gh pr create`, `gh pr view`, ni aplica labels.
- No asume permisos del actor; si el usuario dice tener `TRIAGE` o menos, deriva lo protegido al mantenedor.
- Título sugerido: `^(feat|fix|chore|docs|style|refactor|perf|test|build|ci|revert)(\(scope\))?!?: <desc>` con un único scope.

> Traza: fusiona `skills/branch-pr/SKILL.md` (reglas 1–4, workflow, automated checks) + `skills/chained-pr/SKILL.md` (Hard Rules, Decision Gates, tracker). Eliminadas ejecuciones `gh`/`git` y `pr-check.yml` como gate automático; reexpresadas como checklist honesta.
