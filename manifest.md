# Manifiesto — Gentle-Orquestator para VS Code + GitHub Copilot

> Fuente: `gentle-ai/` en el directorio de trabajo (`/`) — versión consultada 2026-08-27.
> Destino: distribución autocontenida `vscode-copilot-agent/` (no modifica `gentle-ai/`).

## 1. Inventario del origen

### Skills del repositorio (`skills/` — 11 skills de orquestación general)

| Skill origen | Ruta origen | Clasificación | Decisión | Adaptación |
|---|---|---|---|---|
| `gentle-ai-branch-pr` | `skills/branch-pr/SKILL.md` | `adaptable` | **Excluida como skill independiente** | Contenido PR incorporado como checklist declarativo en `preparacion-pr` (sin `gh`/`git`). Ver trazabilidad en `skills/preparacion-pr/SKILL.md`. |
| `gentle-ai-chained-pr` | `skills/chained-pr/SKILL.md` | `adaptable` | **Excluida como skill independiente** | Estrategia de corte 400 líneas incorporada en `preparacion-pr` + `work-unit`. Sin automatización. |
| `cognitive-doc-design` | `skills/cognitive-doc-design/SKILL.md` | `reutilizable` | **Incluida** → `skills/cognitive-doc-design/SKILL.md` | Copia casi literal, eliminadas referencias a comandos `gh`/`git diff` como requisitos. Mantenidos como opcionales si el usuario los aporta. |
| `comment-writer` | `skills/comment-writer/SKILL.md` | `reutilizable` | **Incluida** → `skills/comment-writer/SKILL.md` | Mantenida. Eliminada sección `Commands` ejecutable. |
| `gentle-ai-bench` | `skills/gentle-ai-bench/SKILL.md` | `no compatible` | **Excluida** | Requiere `go test ./bench`, `gentle-ai-bench run --binary`, harness local y CI. No portable a modo declarativo sin herramientas. |
| `gentle-ai-collab-perfect` | `skills/gentle-ai-collab-perfect/SKILL.md` | `no compatible` | **Excluida** | Workflow issue-first para `Gentleman-Programming/gentle-ai` con permisos `gh api`, labels protegidos y CI. No generalizable sin red/GitHub. |
| `issue-root-resolution` | `skills/issue-root-resolution/SKILL.md` | `no compatible` | **Excluida** | Requiere CodeGraph, worktrees, `go test ./...`, goldens, verificación en `origin/main`. No declarativo. |
| `rdd-advisory-transport` | `skills/rdd-advisory-transport/SKILL.md` | `no compatible` | **Excluida** | Contrato Go `ReviewProviderContract`, adapters, captura byte-budget, bench corpus. Requiere runtime nativo. |
| `rdd-defect-workflow` | `skills/rdd-defect-workflow/SKILL.md` | `no compatible` | **Excluida** | RDD receipts, `gentle-ai review start`, lineage, bundler nativo. Requiere CLI nativo y red. |
| `systemic-issue-triage` | `skills/systemic-issue-triage/SKILL.md` | `no compatible` | **Excluida** | Triage sistémico con `gh issue list/view`, clustering por raíz causal y pruebas de regresión. Requiere GH CLI y ejecución. |
| `work-unit-commits` | `skills/work-unit-commits/SKILL.md` | `adaptable` | **Incluida** → `skills/work-unit-commits/SKILL.md` | Adaptada: mantiene criterio de unidad entregable; elimina `git diff --stat`, `git log` como acciones ejecutadas por el agente. El usuario aporta diffs si quiere verificación. |

### Skills internas (`internal/assets/skills/` — 22 skills SDD + especializadas)

| Skill origen | Clasificación | Decisión | Adaptación |
|---|---|---|---|
| `sdd-explore` | `adaptable` | **Incluida** → `skills/sdd-explore/SKILL.md` | Eliminada persistencia Engram/OpenSpec (`mem_save`, `openspec/changes/...`), delegación `task()`, y lectura de `.atl/skill-registry.md`. Reexpresada como protocolo de análisis estructurado que el usuario ejecuta aportando contexto. |
| `sdd-propose` | `adaptable` | **Incluida** → `skills/sdd-propose/SKILL.md` | Sin creación automática de `openspec/changes/{name}/proposal.md` vía herramienta. Plantilla Markdown declarativa para que Copilot la genere en chat. |
| `sdd-spec` | `adaptable` | **Incluida** → `skills/sdd-spec/SKILL.md` | Deltaspecs como artefacto de texto. Sin lectura/escritura automática de `openspec/specs/`. El usuario pega specs existentes si existen. |
| `sdd-design` | `adaptable` | **Incluida** → `skills/sdd-design/SKILL.md` | Eliminada `references/threat-matrix.md` como dependencia ejecutable; incorporada como checklist opcional. |
| `sdd-tasks` | `adaptable` | **Incluida** → `skills/sdd-tasks/SKILL.md` | Forecast 400 líneas mantenido como criterio de corte manual (stacked vs feature-branch). Sin `sdd-...` state machine. |
| `sdd-apply` | `adaptable` | **Incluida** → `skills/sdd-apply/SKILL.md` | Reexpresada como guía de implementación incremental (no ejecuta `sdd-attempt acquire`, ni escribe código vía herramienta). Copilot propone parches en chat; el usuario aplica. |
| `sdd-verify` | `adaptable` | **Incluida** → `skills/sdd-verify/SKILL.md` | Verificación como matriz de trazabilidad requisito→evidencia. Sin ejecución de `go test`/`build` por el agente; el usuario aporta resultados si quiere. Incluye `strict-tdd-verify.md` como nota, no como ejecución. |
| `sdd-archive` | `adaptable` | **Incluida** → `skills/sdd-archive/SKILL.md` | Merge de delta specs descrito como operación manual de archivos. Sin `gentle-ai sdd-verify-validate` ni movimientos automáticos de carpeta. |
| `sdd-init` | `adaptable` | **Incluida** → `skills/sdd-init/SKILL.md` | Detección de stack/testing como cuestionario al usuario + inspección de archivos que el usuario pegue. Sin escritura de `openspec/config.yaml` ni `.atl/skill-registry.md`. |
| `sdd-onboard` | `adaptable` | **Incluida (fusionada)** | Flujo de onboarding fusionado en `sdd-init` + nota en orquestador. No justifica skill propia en modo sin herramientas. |
| `sdd-research` | `no compatible` | **Excluida** | Requiere research lifecycle con fuentes externas y persistencia. |
| `sdd-verify/strict-tdd-verify.md` | `no compatible` | **Excluida como ejecución** | Mencionada como criterio en `sdd-verify`; no ejecutable sin runner. |
| `skill-creator` / `skill-improver` / `skill-registry` | `no compatible` | **Excluidas** | Gestión de registry y creación de skills requieren escritura de archivos y escaneo del sistema. |
| `judgment-day` | `no compatible` | **Excluida** | Revisión 4R con agents dedicados y refuter; requiere ejecución aislada. |
| `go-testing` | `no compatible` | **Excluida** | Requiere ejecución de `go test`, golden files, teatest. |
| `hermes-ephemeral-delegation` | `no compatible` | **Excluida** | Delegación efímera Hermes específica. |
| `issue-creation` | `no compatible` | **Excluida** | Creación de issues vía `gh api` con label expansion y privacy scan; requiere GH CLI y red. |

### Orquestador fuente

| Origen | Ruta | Uso |
|---|---|---|
| `internal/assets/generic/sdd-orchestrator.md` | Instrucciones genéricas del orquestador | Base para `agents/gentle-orchestrator.agent.md`; eliminadas primitivas de delegación (`task()`, sub-agentes), tool calls, y contrato de Bloqueo con `gentle-ai review mode`. |
| `internal/assets/claude/sdd-orchestrator.md` + `sdd-orchestrator-workflow.md` | Variantes Claude | Referencia secundaria para flujo SDD completo; no copiadas. |
| `internal/agents/vscode/adapter.go` | Paths globales VS Code Copilot (legado) | Referencia inicial para `~/.copilot/skills`. Corregida a spec vigente [Custom agents](https://code.visualstudio.com/docs/agent-customization/custom-agents): workspace `.github/agents/*.agent.md`, user `~/.copilot/agents/*.agent.md`. Skills según [Agent Skills](https://code.visualstudio.com/docs/agent-customization/agent-skills): workspace `.github/skills/<name>/SKILL.md`, user `~/.copilot/skills/<name>/SKILL.md`. Documentadas en README e `install.sh`. |

## 2. Qué se incluye

```
vscode-copilot-agent/
├── README.md
├── manifest.md                    ← este archivo
├── install.sh
├── agents/
│   └── gentle-orchestrator.agent.md
└── skills/
    ├── gentle-orchestrator/SKILL.md
    ├── sdd-init/SKILL.md
    ├── sdd-explore/SKILL.md
    ├── sdd-propose/SKILL.md
    ├── sdd-spec/SKILL.md
    ├── sdd-design/SKILL.md
    ├── sdd-tasks/SKILL.md
    ├── sdd-apply/SKILL.md
    ├── sdd-verify/SKILL.md
    ├── sdd-archive/SKILL.md
    ├── work-unit-commits/SKILL.md
    ├── cognitive-doc-design/SKILL.md
    ├── comment-writer/SKILL.md
    └── preparacion-pr/SKILL.md
```

14 skills totales. Cada una declara `name`, `description`, entradas, procedimiento, salida y límites sin invocar herramientas.

## 3. Qué se excluye y por qué

- **Todo lo que requiera MCP / memoria persistente / red / terminal / Git / GH CLI / ejecución de tests / escritura de archivos por el agente**: excluido o adaptado a variante declarativa. El agente solo razona sobre el contexto que el usuario pegue en el chat de Copilot.
- **Skills duplicadas**: `sdd-onboard` fusionada en `sdd-init`/orquestador; `chained-pr` + `branch-pr` fusionadas en `preparacion-pr`.
- **Configuraciones de otros harnesses**: no se copian `opencode.json`, `CLAUDE.md`, `AGENTS.md` de Claude/OpenCode, `mcp.json`, `engram`, ni prompts de Gemini/Codex.

## 4. Trazabilidad y licencias

- Origen: `gentle-ai` bajo `LICENSE` MIT (ver `gentle-ai/LICENSE`). Cada skill porta `license: MIT` y `author: gentleman-programming` cuando corresponde.
- No se modifica `gentle-ai/` en disco.
- Fecha de generación: 2026-08-27.

## 5. Menciones históricas de capacidades excluidas

Este manifiesto, `README.md` y las notas de exclusión en cada `SKILL.md` pueden mencionar MCP, Engram, OpenSpec, CLIs y red con fines históricos/auditoría. Esas menciones no son dependencias ejecutables del agente en Copilot — son registro de lo que se excluyó y por qué.
