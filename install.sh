#!/usr/bin/env bash
# Gentle-Orquestator installer — POSIX-friendly Bash for Linux/macOS
# No network, no sudo, no MCPs.
set -euo pipefail

# ---------- helpers ----------
die() { printf 'error: %s\n' "$*" >&2; exit 1; }
info() { printf '%s\n' "$*"; }
warn() { printf 'warn: %s\n' "$*" >&2; }

# Resolve script dir securely, independent of cwd.
resolve_script_dir() {
  local src="${BASH_SOURCE[0]:-$0}"
  local dir
  dir="$(cd "$(dirname "$src")" && pwd -P 2>/dev/null)" || die "no se pudo resolver el directorio del instalador"
  printf '%s' "$dir"
}

SCRIPT_DIR="$(resolve_script_dir)"
SRC_AGENT_FILE="$SCRIPT_DIR/agents/gentle-orchestrator.agent.md"
SRC_SKILLS_DIR="$SCRIPT_DIR/skills"

# Skills list (derived from SRC_SKILLS_DIR at runtime, but also enumerated for uninstall safety)
# We enumerate directories under skills/ that contain SKILL.md
list_source_skills() {
  local d
  for d in "$SRC_SKILLS_DIR"/*; do
    [ -d "$d" ] || continue
    [ -f "$d/SKILL.md" ] || continue
    basename "$d"
  done
}

# VS Code User prompts dir (global) per OS.
# Respects XDG_CONFIG_HOME / APPDATA only when HOME is real user home.
is_real_home() {
  local home="$1"
  local real
  real="$(cd "$HOME" 2>/dev/null && pwd -P 2>/dev/null)" || return 1
  [ "$(cd "$home" 2>/dev/null && pwd -P 2>/dev/null)" = "$real" ]
}

vscode_user_prompts_dir() {
  local home_dir="$1"
  local os
  os="$(uname -s 2>/dev/null || echo Linux)"
  case "$os" in
    Darwin)
      printf '%s' "$home_dir/Library/Application Support/Code/User/prompts"
      ;;
    *)
      # Linux / others
      if [ -n "${XDG_CONFIG_HOME:-}" ]; then
        case "$XDG_CONFIG_HOME" in
          /*) if is_real_home "$home_dir"; then printf '%s' "$XDG_CONFIG_HOME/Code/User/prompts"; return; fi ;;
        esac
      fi
      printf '%s' "$home_dir/.config/Code/User/prompts"
      ;;
  esac
}

backup_if_exists() {
  local dest="$1"
  local dry="$2"
  if [ -e "$dest" ]; then
    local ts
    ts="$(date +%Y%m%d%H%M%S 2>/dev/null || date +%s)"
    local bak="${dest}.bak.${ts}"
    if [ "$dry" = "1" ]; then
      info "  [dry-run] backup: $dest -> $bak"
    else
      # Ensure parent exists for backup is same dir; just copy
      cp -p "$dest" "$bak" 2>/dev/null || cp "$dest" "$bak"
      info "  backup: $dest -> $bak"
    fi
  fi
}

# Copy helpers with backup + idempotent.
install_file() {
  local src="$1" dest="$2" dry="$3"
  if [ "$dry" = "1" ]; then
    if [ -e "$dest" ]; then
      info "  [dry-run] actualizar: $dest (desde $src) + backup"
    else
      info "  [dry-run] crear: $dest (desde $src)"
    fi
    return 0
  fi
  local parent
  parent="$(dirname "$dest")"
  mkdir -p "$parent"
  backup_if_exists "$dest" "0"
  # Use cp; no -a to stay portable on macOS
  cp -p "$src" "$dest" 2>/dev/null || cp "$src" "$dest"
}

install_skill_dir() {
  local skill="$1" src_dir="$2" dest_base="$3" dry="$4"
  local src="$src_dir/$skill/SKILL.md"
  local dest="$dest_base/$skill/SKILL.md"
  [ -f "$src" ] || die "fuente faltante: $src"
  if [ "$dry" = "1" ]; then
    if [ -e "$dest" ]; then
      info "  [dry-run] actualizar skill: $skill -> $dest + backup"
    else
      info "  [dry-run] crear skill: $skill -> $dest"
    fi
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  backup_if_exists "$dest" "0"
  mkdir -p "$(dirname "$dest")"
  cp -p "$src" "$dest" 2>/dev/null || cp "$src" "$dest"
}

usage() {
  cat <<'USAGE'
Uso: install.sh --scope <project|user> [opciones]

Alcances:
  --scope project   Instala en <project-dir>/.github/agents y .github/skills
  --scope user      Instala en ~/.copilot/skills y prompts del usuario VS Code

Opciones:
  --project-dir PATH  Ruta del proyecto (solo con --scope project). Default: directorio actual.
  --dry-run           Muestra qué haría sin escribir.
  --uninstall         Desinstala el alcance seleccionado (no toca el otro alcance).
  --help, -h          Muestra esta ayuda.

Ejemplos:
  install.sh --scope project --project-dir /ruta/a/proyecto --dry-run
  install.sh --scope project --project-dir /ruta/a/proyecto
  install.sh --scope user --dry-run
  install.sh --scope user
  install.sh --scope project --project-dir /ruta/a/proyecto --uninstall
  install.sh --scope user --uninstall

Notas:
  --scope es obligatorio. --dry-run y --uninstall son excluyentes.
  No requiere sudo, no usa red, no instala MCPs.
USAGE
}

# ---------- arg parsing ----------
SCOPE=""
PROJECT_DIR=""
DRY_RUN="0"
UNINSTALL="0"

while [ $# -gt 0 ]; do
  case "$1" in
    --scope)
      [ $# -ge 2 ] || die "--scope requiere un valor: project|user"
      SCOPE="$2"; shift 2
      ;;
    --scope=*)
      SCOPE="${1#--scope=}"; shift
      ;;
    --project-dir)
      [ $# -ge 2 ] || die "--project-dir requiere un PATH"
      PROJECT_DIR="$2"; shift 2
      ;;
    --project-dir=*)
      PROJECT_DIR="${1#--project-dir=}"; shift
      ;;
    --dry-run)
      DRY_RUN="1"; shift
      ;;
    --uninstall)
      UNINSTALL="1"; shift
      ;;
    --help|-h)
      usage; exit 0
      ;;
    --)
      shift; break
      ;;
    -*)
      die "opción desconocida: $1 (usa --help)"
      ;;
    *)
      die "argumento posicional no esperado: $1 (usa --help)"
      ;;
  esac
done

# Validation: scope required
if [ -z "$SCOPE" ]; then
  die "--scope es obligatorio (project|user). Usa --help."
fi
case "$SCOPE" in
  project|user) ;;
  *) die "--scope debe ser 'project' o 'user' (recibido: $SCOPE)" ;;
esac

if [ "$DRY_RUN" = "1" ] && [ "$UNINSTALL" = "1" ]; then
  die "--dry-run y --uninstall son excluyentes"
fi

if [ -n "$PROJECT_DIR" ] && [ "$SCOPE" != "project" ]; then
  die "--project-dir solo aplica con --scope project"
fi

# Resolve project dir for project scope
if [ "$SCOPE" = "project" ]; then
  if [ -z "$PROJECT_DIR" ]; then
    PROJECT_DIR="$(pwd -P 2>/dev/null || pwd)"
    info "info: --project-dir no especificado, usando directorio actual: $PROJECT_DIR"
  fi
  # Normalize / ensure absolute
  if [ ! -d "$PROJECT_DIR" ]; then
    # For dry-run/uninstall we can still operate if dir missing? For install we should fail.
    if [ "$UNINSTALL" = "0" ] && [ "$DRY_RUN" = "0" ]; then
      die "--project-dir no existe o no es directorio: $PROJECT_DIR"
    fi
    warn "--project-dir no existe aún: $PROJECT_DIR (continuando en dry-run/uninstall)"
  fi
  # Canonicalize if exists
  if [ -d "$PROJECT_DIR" ]; then
    PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd -P 2>/dev/null || printf '%s' "$PROJECT_DIR")"
  fi
fi

# Validate sources before any write
if [ ! -f "$SRC_AGENT_FILE" ]; then
  die "fuente faltante: $SRC_AGENT_FILE"
fi
if [ ! -d "$SRC_SKILLS_DIR" ]; then
  die "fuente faltante: $SRC_SKILLS_DIR"
fi
SKILL_COUNT="$(list_source_skills | wc -l | tr -d ' ')"
if [ "$SKILL_COUNT" = "0" ] || [ -z "$SKILL_COUNT" ]; then
  die "no se encontraron skills en $SRC_SKILLS_DIR"
fi

# ---------- destinations ----------
if [ "$SCOPE" = "project" ]; then
  DEST_AGENT_DIR="$PROJECT_DIR/.github/agents"
  DEST_SKILLS_BASE="$PROJECT_DIR/.github/skills"
  DEST_AGENT_FILE="$DEST_AGENT_DIR/gentle-orchestrator.agent.md"
else
  HOME_DIR="${HOME:-}"
  [ -n "$HOME_DIR" ] || die "HOME no está definido (necesario para --scope user)"
  HOME_DIR="$(cd "$HOME_DIR" && pwd -P 2>/dev/null || printf '%s' "$HOME_DIR")"
  DEST_SKILLS_BASE="$HOME_DIR/.copilot/skills"
  PROMPTS_DIR="$(vscode_user_prompts_dir "$HOME_DIR")"
  DEST_AGENT_FILE="$PROMPTS_DIR/gentle-ai.instructions.md"
fi

# ---------- uninstall ----------
do_uninstall() {
  local removed=0
  if [ "$SCOPE" = "project" ]; then
    info "Desinstalando alcance 'project' en: $PROJECT_DIR"
    # Agent
    if [ -e "$DEST_AGENT_FILE" ]; then
      if [ "$DRY_RUN" = "1" ]; then
        info "  [dry-run] eliminar: $DEST_AGENT_FILE"
      else
        rm -f "$DEST_AGENT_FILE"
        info "  eliminado: $DEST_AGENT_FILE"
      fi
      removed=$((removed+1))
    else
      info "  (no existe) $DEST_AGENT_FILE"
    fi
    # Skills — remove only our skills
    for skill in $(list_source_skills); do
      local p="$DEST_SKILLS_BASE/$skill/SKILL.md"
      local dir="$DEST_SKILLS_BASE/$skill"
      if [ -e "$p" ]; then
        if [ "$DRY_RUN" = "1" ]; then
          info "  [dry-run] eliminar: $p"
        else
          rm -f "$p"
          # Remove dir if empty
          rmdir "$dir" 2>/dev/null || true
          info "  eliminado: $p"
        fi
        removed=$((removed+1))
      else
        info "  (no existe) $p"
      fi
    done
    # Also remove our manifest copy if we placed one
    for mf in "$PROJECT_DIR/.github/gentle-orchestrator.manifest.md" "$PROJECT_DIR/.github/agents/gentle-orchestrator.manifest.md"; do
      if [ -e "$mf" ]; then
        if [ "$DRY_RUN" = "1" ]; then
          info "  [dry-run] eliminar: $mf"
        else
          rm -f "$mf"
          info "  eliminado: $mf"
        fi
      fi
    done
  else
    info "Desinstalando alcance 'user' en: $HOME_DIR"
    info "  prompts: $PROMPTS_DIR"
    info "  skills:  $DEST_SKILLS_BASE"
    if [ -e "$DEST_AGENT_FILE" ]; then
      if [ "$DRY_RUN" = "1" ]; then
        info "  [dry-run] eliminar: $DEST_AGENT_FILE"
      else
        rm -f "$DEST_AGENT_FILE"
        info "  eliminado: $DEST_AGENT_FILE"
      fi
      removed=$((removed+1))
    else
      info "  (no existe) $DEST_AGENT_FILE"
    fi
    for skill in $(list_source_skills); do
      local p="$DEST_SKILLS_BASE/$skill/SKILL.md"
      local dir="$DEST_SKILLS_BASE/$skill"
      if [ -e "$p" ]; then
        if [ "$DRY_RUN" = "1" ]; then
          info "  [dry-run] eliminar: $p"
        else
          rm -f "$p"
          rmdir "$dir" 2>/dev/null || true
          info "  eliminado: $p"
        fi
        removed=$((removed+1))
      else
        info "  (no existe) $p"
      fi
    done
    for mf in "$DEST_SKILLS_BASE/.gentle-orchestrator.manifest.md" "$PROMPTS_DIR/.gentle-orchestrator.manifest.md"; do
      if [ -e "$mf" ]; then
        if [ "$DRY_RUN" = "1" ]; then
          info "  [dry-run] eliminar: $mf"
        else
          rm -f "$mf"
          info "  eliminado: $mf"
        fi
      fi
    done
  fi
  if [ "$removed" = "0" ]; then
    info "Nada que desinstalar para --scope $SCOPE."
  else
    if [ "$DRY_RUN" = "1" ]; then
      info "[dry-run] Desinstalación simulada ($removed archivos)."
    else
      info "Desinstalación completa para --scope $SCOPE ($removed archivos)."
    fi
  fi
}

# ---------- install ----------
do_install() {
  # Pre-flight: ensure we can create destinations or simulate them
  if [ "$DRY_RUN" = "1" ]; then
    info "[dry-run] Instalación --scope $SCOPE"
  else
    info "Instalando --scope $SCOPE"
  fi

  if [ "$SCOPE" = "project" ]; then
    info "  proyecto: $PROJECT_DIR"
    info "  agente -> $DEST_AGENT_FILE"
    info "  skills -> $DEST_SKILLS_BASE/<skill>/SKILL.md"
  else
    info "  usuario: $HOME_DIR"
    info "  agente (prompts) -> $DEST_AGENT_FILE"
    info "  skills           -> $DEST_SKILLS_BASE/<skill>/SKILL.md"
    info "  prompts dir      -> $PROMPTS_DIR"
  fi

  # Validate we won't leave partial on failure: collect all sources first
  local missing=0
  if [ ! -f "$SRC_AGENT_FILE" ]; then warn "faltante: $SRC_AGENT_FILE"; missing=1; fi
  for skill in $(list_source_skills); do
    if [ ! -f "$SRC_SKILLS_DIR/$skill/SKILL.md" ]; then warn "faltante: $SRC_SKILLS_DIR/$skill/SKILL.md"; missing=1; fi
  done
  if [ "$missing" = "1" ]; then
    die "validación de fuentes falló — abortando sin escribir"
  fi

  # Create dirs (or simulate)
  if [ "$DRY_RUN" = "1" ]; then
    info "  [dry-run] mkdir -p $(dirname "$DEST_AGENT_FILE")"
    info "  [dry-run] mkdir -p $DEST_SKILLS_BASE"
  else
    mkdir -p "$(dirname "$DEST_AGENT_FILE")"
    mkdir -p "$DEST_SKILLS_BASE"
    # Verify writable
    if [ ! -w "$(dirname "$DEST_AGENT_FILE")" ]; then die "sin permiso de escritura en $(dirname "$DEST_AGENT_FILE")"; fi
    if [ ! -w "$DEST_SKILLS_BASE" ]; then die "sin permiso de escritura en $DEST_SKILLS_BASE"; fi
  fi

  # Install agent file
  install_file "$SRC_AGENT_FILE" "$DEST_AGENT_FILE" "$DRY_RUN"

  # Install each skill
  for skill in $(list_source_skills); do
    install_skill_dir "$skill" "$SRC_SKILLS_DIR" "$DEST_SKILLS_BASE" "$DRY_RUN"
  done

  # Place a small manifest copy alongside install for traceability (per scope)
  if [ "$SCOPE" = "project" ]; then
    local mf_src="$SCRIPT_DIR/manifest.md"
    local mf_dst="$PROJECT_DIR/.github/gentle-orchestrator.manifest.md"
    if [ -f "$mf_src" ]; then
      if [ "$DRY_RUN" = "1" ]; then
        info "  [dry-run] manifiesto: $mf_dst"
      else
        backup_if_exists "$mf_dst" "0"
        mkdir -p "$(dirname "$mf_dst")"
        cp -p "$mf_src" "$mf_dst" 2>/dev/null || cp "$mf_src" "$mf_dst"
        info "  manifiesto: $mf_dst"
      fi
    fi
  else
    # For user scope, keep manifest next to skills for auditability, not in Code/User
    local mf_src2="$SCRIPT_DIR/manifest.md"
    local mf_dst2="$DEST_SKILLS_BASE/.gentle-orchestrator.manifest.md"
    if [ -f "$mf_src2" ]; then
      if [ "$DRY_RUN" = "1" ]; then
        info "  [dry-run] manifiesto: $mf_dst2"
      else
        backup_if_exists "$mf_dst2" "0"
        mkdir -p "$(dirname "$mf_dst2")"
        cp -p "$mf_src2" "$mf_dst2" 2>/dev/null || cp "$mf_src2" "$mf_dst2"
        info "  manifiesto: $mf_dst2"
      fi
    fi
  fi

  if [ "$DRY_RUN" = "1" ]; then
    info "[dry-run] Instalación simulada completa."
  else
    info "Instalación completa para --scope $SCOPE."
  fi
}

# ---------- dispatch ----------
if [ "$UNINSTALL" = "1" ]; then
  do_uninstall
else
  do_install
fi
