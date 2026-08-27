# Gentle-Orquestator — VS Code + GitHub Copilot (Enterprise)

Distribución instalable, reproducible y auditable del agente **Gentle-Orquestator** como instrucciones declarativas para **GitHub Copilot en VS Code**. No es el ecosistema completo Gentle AI; reutiliza solo conocimiento portable expresado en Markdown.

## Qué es

Un orquestador que guía conversaciones SDD completas (`init → explore → propose → spec → design → tasks → apply → verify → archive`) y modo directo guiado, sin invocar herramientas. Todo el trabajo se hace en el chat de Copilot con el contexto que el usuario pegue.

## Qué no es / límites de Copilot Enterprise

- No declara, invoca ni requiere **MCPs**, servicios externos, CLIs de IA, subagentes, red ni permisos administrativos.
- No usa **Engram**, **OpenSpec** como sistema vivo, memoria persistente, sockets ni escrituras automáticas.
- No asume **terminal, Git, GH CLI, secretos, variables de entorno ni escritura**; si necesita un archivo, lo pide pegado.
- Si una skill original requería esas capacidades, aquí está adaptada a variante offline o excluida (ver `manifest.md`).

> Mencionar MCP/Engram/OpenSpec en `manifest.md` y en notas de exclusión es trazabilidad histórica, no dependencia ejecutable.

## Requisitos

- VS Code con extensión **GitHub Copilot** habilitada.
- Copilot Enterprise: puede restringir extensiones/MCPs. Esta distribución no los necesita.
- Linux o macOS, shell POSIX (`bash`/`sh`). No requiere `sudo`, no descarga paquetes, no usa red.

## Instalación

`install.sh` resuelve rutas con seguridad, no depende del directorio actual, y soporta dos alcances independientes.

### Alcances

| Alcance | Dónde instala | Efecto |
|---|---|---|
| `--scope project` | `<project-dir>/.github/agents/` y `<project-dir>/.github/skills/` | Disponible solo en ese proyecto. Requiere `--project-dir PATH` o usa el directorio actual (lo muestra explícitamente). |
| `--scope user` | `~/.copilot/skills/` + prompts del usuario VS Code (`~/.config/Code/User/prompts/` en Linux, `~/Library/Application Support/Code/User/prompts/` en macOS) | Disponible en cualquier proyecto del usuario. |

No mezcla alcances: cada instalación tiene su propio backup/manifiesto/estado y su `--uninstall` solo toca ese alcance.

### Ejemplos

```bash
# Ayuda
./install.sh --help

# Vista previa — proyecto (ruta explícita)
./install.sh --scope project --project-dir /ruta/a/mi-proyecto --dry-run

# Vista previa — usuario global
./install.sh --scope user --dry-run

# Instalación real — proyecto
./install.sh --scope project --project-dir /ruta/a/mi-proyecto

# Instalación real — usuario (usa $HOME actual)
./install.sh --scope user

# Desinstalar solo proyecto (no toca global)
./install.sh --scope project --project-dir /ruta/a/mi-proyecto --uninstall

# Desinstalar solo global (no toca proyectos)
./install.sh --scope user --uninstall
```

`--scope` es **obligatorio** (sin valor por defecto). Combinaciones ambiguas (`--uninstall` + `--dry-run`) se rechazan con mensaje y salida no cero.

### Idempotencia y backups

- Crea directorios faltantes, es idempotente.
- Antes de sobrescribir un archivo existente, crea copia `*.bak.<YYYYMMDDHHMMSS>` junto al original.
- Valida que las fuentes bajo `vscode-copilot-agent/` existan antes de copiar; si falta algo, falla sin dejar instalación parcial cuando es posible.
- No modifica MCPs ni configs globales de otros agentes.

### Restaurar un backup

```bash
# Ejemplo (ajusta timestamp)
cp .github/agents/gentle-orchestrator.agent.md.bak.20260827120000 .github/agents/gentle-orchestrator.agent.md
# o para global:
cp ~/.copilot/skills/gentle-orchestrator/SKILL.md.bak.20260827120000 ~/.copilot/skills/gentle-orchestrator/SKILL.md
```

### Precedencia proyecto vs usuario

Si existen ambas, **la configuración de proyecto precede a la de usuario** para ese proyecto. Copilot resuelve `.github/agents/` y `.github/skills/` del workspace antes que `~/.copilot/skills/` y prompts globales. Mantener ambas es válido y útil: el proyecto fija la versión auditada; el usuario aporta default para repos sin instalación local.

## Contenido del paquete

```
vscode-copilot-agent/
├── README.md
├── install.sh
├── manifest.md                    # trazabilidad origen → decisión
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

Skills excluidas y por qué: ver `manifest.md`.

## Uso del agente en Copilot

1. Abre Copilot Chat en VS Code.
2. Selecciona el agente **Gentle-Orquestator** (instalado en `.github/agents/` o en prompts globales).
3. Describe el cambio. El agente clasificará SDD vs directo y pedirá el contexto mínimo de la skill activa.
4. Pega archivos/specs cuando te los pida; copia los bloques Markdown que produce a donde corresponda en tu repo.

## Validación

Ver `manifest.md` para procedencia. Validaciones incluidas en el instalador: `bash -n install.sh`, `--dry-run` por alcance, idempotencia y coexistencia project/user, desinstalación selectiva.
