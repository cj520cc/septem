#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if ! command -v gh >/dev/null 2>&1; then
  echo "请先安装并登录 GitHub CLI: brew install gh && gh auth login"
  exit 1
fi

gh repo create septem --public --source=. --remote=origin --push
