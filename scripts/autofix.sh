#!/usr/bin/env bash
set -euo pipefail

echo "[1/3] Setting executable permissions on scripts/*.sh..."
chmod +x scripts/*.sh
echo "  [OK] Permissions updated."

echo "[2/3] Ensuring .env exists from .env.example..."
if [[ ! -f .env && -f .env.example ]]; then
  cp .env.example .env
  echo "  [OK] Created .env from .env.example."
else
  echo "  [OK] .env already present."
fi

echo "[3/3] Verifying .gitignore protects .env, target/, and *.war..."
if grep -q "^\.env$" .gitignore && grep -q "target/" .gitignore && grep -q "\*\.war" .gitignore; then
  echo "  [OK] .gitignore hygiene verified."
else
  echo "  [WARN] Verify .env, target/, and *.war entries in .gitignore!"
fi

echo "[DONE] Autofix checks completed."


