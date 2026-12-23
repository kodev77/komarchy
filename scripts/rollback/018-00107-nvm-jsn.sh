#!/usr/bin/env bash
# neovim: rollback lazyvim extra: lang.json (jsonls formatting) and leader-cj jq pretty-print
set -euo pipefail

LAZYVIM="$HOME/.config/nvim/lazyvim.json"
KEYMAPS="$HOME/.config/nvim/lua/config/keymaps.lua"

if [[ -f "$KEYMAPS" ]] && grep -q 'leader>cj' "$KEYMAPS"; then
  echo "removing leader-cj keymap..."
  sed -i '/-- Pretty-print JSON with jq/,/{ desc = "Format JSON (jq)" })/d' "$KEYMAPS"
  echo "leader-cj keymap removed"
else
  echo "leader-cj keymap not found, skipping"
fi

if [[ ! -f "$LAZYVIM" ]] || ! grep -q "lazyvim.plugins.extras.lang.json" "$LAZYVIM"; then
  echo "lang.json extra not found, skipping"
  exit 0
fi

echo "removing lang.json extra..."
sed -i '/"lazyvim.plugins.extras.lang.json"/d' "$LAZYVIM"
# clean up trailing comma if needed
sed -i ':a;N;$!ba;s/,\n\s*]/\n    ]/g' "$LAZYVIM"
echo "lang.json extra removed"

echo "uninstalling json-lsp from mason..."
nvim --headless -c "lua local r = require('mason-registry'); local ok, p = pcall(r.get_package, 'json-lsp'); if ok and p:is_installed() then p:uninstall(); print('uninstalled') else print('not installed, skipping') end" -c "sleep 2" -c "qa" 2>&1 || true
