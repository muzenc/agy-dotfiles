#!/usr/bin/env bash
set -euo pipefail

# Antigravity plugins & skills 一键同步接入脚本（支持 macOS / Linux）
# 用法:
#   ./setup.sh                      # 软链接本仓库 plugins/ 和 skills/ 到 ~/.gemini/config/，并安装商店插件
#   ./setup.sh --skip-marketplace   # 仅链接自建 plugin/skill，跳过商店插件安装

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${HOME}/.gemini/config"
SKIP_MARKETPLACE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --skip-marketplace)
      SKIP_MARKETPLACE=1
      shift
      ;;
    -h|--help)
      sed -n '4,7p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "[setup] 未知参数: $1" >&2
      exit 2
      ;;
  esac
done

mkdir -p "$CONFIG_DIR/plugins" "$CONFIG_DIR/skills"

link_items() {
  local kind="$1"
  local src_root="$REPO_DIR/$kind"
  local dst_root="$CONFIG_DIR/$kind"
  [[ -d "$src_root" ]] || return 0

  for item in "$src_root"/*; do
    [[ -d "$item" ]] || continue
    local name dst
    name="$(basename "$item")"
    dst="$dst_root/$name"

    if [[ -L "$dst" ]]; then
      local current_target
      current_target="$(readlink "$dst")"
      if [[ "$current_target" == "$item" ]]; then
        echo "[setup] Already linked: $kind/$name -> $item"
        continue
      fi
      rm -f "$dst"
    elif [[ -e "$dst" ]]; then
      local backup_dir="$CONFIG_DIR/.agy-dotfiles-backup/$(date +%Y%m%d_%H%M%S)/$kind"
      mkdir -p "$backup_dir"
      mv "$dst" "$backup_dir/$name"
      echo "[setup] Backed up existing $dst -> $backup_dir/$name"
    fi

    ln -s "$item" "$dst"
    echo "[setup] Linked: $dst -> $item"
  done
}

link_items "plugins"
link_items "skills"

# 安装 Marketplace 插件清单（跨平台自动拉取对应版本与依赖）
if [[ "$SKIP_MARKETPLACE" -eq 0 && -f "$REPO_DIR/marketplace-plugins.txt" ]]; then
  if command -v agy >/dev/null 2>&1; then
    INSTALLED_OUT="$(agy plugin list 2>/dev/null || true)"
    while IFS= read -r raw || [[ -n "$raw" ]]; do
      line="$(echo "$raw" | sed 's/#.*//' | xargs)"
      [[ -n "$line" ]] || continue
      plugin_name="${line%%@*}"
      if echo "$INSTALLED_OUT" | grep -qE "^- ${plugin_name} \("; then
        echo "[setup] Marketplace plugin '${plugin_name}' already installed, skipping."
      else
        echo "[setup] Installing marketplace plugin: $line"
        agy plugin install "$line"
      fi
    done < "$REPO_DIR/marketplace-plugins.txt"
  else
    echo "[setup] 未检测到 agy CLI，跳过 Marketplace 插件自动安装；装好 Antigravity 后可重跑 ./setup.sh"
  fi
fi

echo "[setup] Done! 以后更新只需在 $REPO_DIR 中执行 git pull（新增 plugin/skill 后再跑一次 ./setup.sh 建链接即可）。"
