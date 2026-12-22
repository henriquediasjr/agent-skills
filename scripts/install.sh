#!/usr/bin/env bash
# Installs the skills (and the llm-agent-engineer agent) into the skill/agent
# folders of GitHub Copilot CLI, Claude Code and/or tools that read ~/.agents.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: scripts/install.sh [--target copilot|claude|agents|all] [--link] [--force] [--no-agent]

  --target   Where to install (default: copilot)
               copilot -> ~/.copilot/skills + ~/.copilot/agents
               claude  -> ~/.claude/skills  + ~/.claude/agents
               agents  -> ~/.agents/skills  (shared by tools that read it)
               all     -> all of the above
  --link     Symlink instead of copy (updates follow `git pull`)
  --force    Replace existing items (a timestamped backup is kept)
  --no-agent Install skills only
EOF
}

target="copilot"; link=0; force=0; with_agent=1
while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) target="${2:?missing value for --target}"; shift 2 ;;
    --link) link=1; shift ;;
    --force) force=1; shift ;;
    --no-agent) with_agent=0; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
stamp="$(date +%Y%m%d%H%M%S)"

place() {
  local src="$1" dest="$2"
  if [[ -e "$dest" || -L "$dest" ]]; then
    if [[ $force -eq 0 ]]; then
      echo "  skip    $dest (exists; use --force to replace)"
      return
    fi
    mv "$dest" "$dest.bak-$stamp"
    echo "  backup  $dest.bak-$stamp"
  fi
  if [[ $link -eq 1 ]]; then
    ln -s "$src" "$dest"
  else
    cp -R "$src" "$dest"
  fi
  echo "  install $dest"
}

install_skills() {
  local dir="$1"
  mkdir -p "$dir"
  for skill in "$repo_dir"/skills/*/; do
    place "${skill%/}" "$dir/$(basename "$skill")"
  done
}

install_agent_copilot() {
  mkdir -p "$HOME/.copilot/agents"
  place "$repo_dir/agents/llm-agent-engineer.agent.md" "$HOME/.copilot/agents/llm-agent-engineer.agent.md"
}

# Claude Code subagents use a different `tools:` format; omitting it inherits all tools.
install_agent_claude() {
  local dest="$HOME/.claude/agents/llm-agent-engineer.md"
  mkdir -p "$HOME/.claude/agents"
  if [[ -e "$dest" || -L "$dest" ]] && [[ $force -eq 0 ]]; then
    echo "  skip    $dest (exists; use --force to replace)"
    return
  fi
  if [[ -e "$dest" || -L "$dest" ]]; then
    mv "$dest" "$dest.bak-$stamp"
    echo "  backup  $dest.bak-$stamp"
  fi
  grep -v '^tools:' "$repo_dir/agents/llm-agent-engineer.agent.md" > "$dest"
  echo "  install $dest"
}

run_target() {
  case "$1" in
    copilot)
      echo "GitHub Copilot CLI"
      install_skills "$HOME/.copilot/skills"
      if [[ $with_agent -eq 1 ]]; then install_agent_copilot; fi ;;
    claude)
      echo "Claude Code"
      install_skills "$HOME/.claude/skills"
      if [[ $with_agent -eq 1 ]]; then install_agent_claude; fi ;;
    agents)
      echo "Shared agents folder ($HOME/.agents)"
      install_skills "$HOME/.agents/skills" ;;
    *) echo "Unknown target: $1" >&2; usage >&2; exit 2 ;;
  esac
}

if [[ "$target" == "all" ]]; then
  for t in copilot claude agents; do run_target "$t"; done
else
  run_target "$target"
fi

echo
echo "Done. In a project, ask your agent to 'set up the llm skills' to create docs/agents/llm-agent-profile.md."
