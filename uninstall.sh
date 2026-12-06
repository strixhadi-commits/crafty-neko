#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PURGE=0
[[ "${1:-}" == "--purge" ]] && PURGE=1

if systemctl --user list-unit-files crafty-neko.service >/dev/null 2>&1; then
  systemctl --user stop crafty-neko.service || true
  systemctl --user disable crafty-neko.service || true
  rm -f "$HOME/.config/systemd/user/crafty-neko.service"
  systemctl --user daemon-reload || true
fi

if [[ -f /etc/systemd/system/crafty-neko.service ]]; then
  if [[ $EUID -eq 0 ]]; then
    systemctl stop crafty-neko.service || true
    systemctl disable crafty-neko.service || true
    rm -f /etc/systemd/system/crafty-neko.service
    systemctl daemon-reload || true
  else
    sudo systemctl stop crafty-neko.service || true
    sudo systemctl disable crafty-neko.service || true
    sudo rm -f /etc/systemd/system/crafty-neko.service
    sudo systemctl daemon-reload || true
  fi
fi

TARGET_MC="$(readlink -f "$DIR/bin/mc")"
for link in "$HOME/.local/bin/mc" "$HOME/.local/bin/crafty-neko" "$HOME/.local/bin/sanourah"; do
  if [[ -L "$link" ]] && [[ "$(readlink -f "$link" 2>/dev/null || true)" == "$TARGET_MC" ]]; then
    rm -f "$link"
  fi
done
for link in /usr/local/bin/mc /usr/local/bin/crafty-neko /usr/local/bin/sanourah; do
  if [[ -L "$link" ]] && [[ "$(readlink -f "$link" 2>/dev/null || true)" == "$TARGET_MC" ]]; then
    rm -f "$link" 2>/dev/null || sudo rm -f "$link" || true
  fi
done

echo "Sanourah service and CLI symlinks removed."
if [[ "$PURGE" -eq 1 ]]; then
  echo "Removing data/, servers/, backups/, java/, and downloaded binaries in $DIR..."
  rm -rf "$DIR/data" "$DIR/servers" "$DIR/backups" "$DIR/java"
  rm -rf "$DIR/bin/bore" "$DIR/bin/playit" "$DIR/bin/playitd" "$DIR/bin/depotdownloader" "$DIR/bin/steam_sdk"
else
  echo "Server data, backups, and panel DB inside $DIR were preserved."
fi
