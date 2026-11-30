#!/usr/bin/env bash
# Executado automaticamente pelo GitHub Codespaces ao criar um codespace.
# Instala Claude Code e Bun e garante que ambos estejam no PATH.
set -euo pipefail

log() { printf '\n==> %s\n' "$*"; }

# Dependências mínimas (o instalador do Bun precisa de unzip)
if ! command -v unzip >/dev/null 2>&1 && command -v apt-get >/dev/null 2>&1; then
  log "Instalando unzip"
  sudo apt-get update -y -qq && sudo apt-get install -y -qq unzip
fi

# Bun
if ! command -v bun >/dev/null 2>&1 && [ ! -x "$HOME/.bun/bin/bun" ]; then
  log "Instalando Bun"
  curl -fsSL https://bun.sh/install | bash
else
  log "Bun já instalado"
fi

# Claude Code (instalador nativo -> ~/.local/bin/claude)
if ! command -v claude >/dev/null 2>&1 && [ ! -x "$HOME/.local/bin/claude" ]; then
  log "Instalando Claude Code"
  curl -fsSL https://claude.ai/install.sh | bash
else
  log "Claude Code já instalado"
fi

# PATH para bash e zsh
PATH_BLOCK='
# >>> dotfiles: claude + bun >>>
export BUN_INSTALL="$HOME/.bun"
export PATH="$HOME/.local/bin:$BUN_INSTALL/bin:$PATH"
# <<< dotfiles: claude + bun <<<'

for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
  touch "$rc"
  grep -q '>>> dotfiles: claude + bun >>>' "$rc" || printf '%s\n' "$PATH_BLOCK" >> "$rc"
done

export PATH="$HOME/.local/bin:$HOME/.bun/bin:$PATH"
log "Versões instaladas"
bun --version || true
claude --version || true
