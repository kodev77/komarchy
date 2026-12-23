#!/usr/bin/env bash
# neovim: lazyvim extra: lang.json (jsonls formatting) and leader-cj jq pretty-print
set -euo pipefail

LAZYVIM="$HOME/.config/nvim/lazyvim.json"
KEYMAPS="$HOME/.config/nvim/lua/config/keymaps.lua"

if [[ -f "$LAZYVIM" ]] && ! grep -q "lazyvim.plugins.extras.lang.json" "$LAZYVIM"; then
  sed -i 's|"lazyvim.plugins.extras.editor.neo-tree"|"lazyvim.plugins.extras.editor.neo-tree",\n    "lazyvim.plugins.extras.lang.json"|' "$LAZYVIM"
fi
echo "  lazyvim extra: lang.json"

# leader-cj: pretty-print the buffer with jq (works on single-line files that trip bigfile mode)
if [[ -f "$KEYMAPS" ]] && ! grep -q 'leader>cj' "$KEYMAPS"; then
  cat >> "$KEYMAPS" << 'KEYMAPSEOF'

-- Pretty-print JSON with jq (works even when bigfile mode disables the LSP)
vim.keymap.set("n", "<leader>cj", "<cmd>%!jq .<cr>", { desc = "Format JSON (jq)" })
KEYMAPSEOF
  echo "  keymaps.lua: leader-cj patched"
fi

echo ""
echo "restart nvim to apply changes (jsonls installs on first start)"
