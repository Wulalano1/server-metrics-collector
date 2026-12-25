#!/usr/bin/env bash
# staging 一键安装：sudo ./install.sh
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET=/opt/server-metrics-collector

[[ "$(id -u)" -eq 0 ]] || { echo "请使用 sudo ./install.sh"; exit 1; }
[[ "$(uname -s)" == "Linux" ]] || { echo "仅支持 Linux"; exit 1; }

if [[ ! -f "$DIR/collector.env" ]] || ! grep -qE "^METRICS_PUSH_TOKEN=.+" "$DIR/collector.env"; then
  echo "请从 collector.env.example 创建 collector.env 并填写 METRICS_PUSH_TOKEN" >&2
  exit 1
fi

install -d -m 0755 "$TARGET"
install -m 0755 "$DIR/collector.sh" "$TARGET/collector.sh"
install -m 0600 "$DIR/collector.env" "$TARGET/collector.env"
install -m 0644 "$DIR/server-metrics-collector.service" /etc/systemd/system/

systemctl daemon-reload
systemctl enable server-metrics-collector
systemctl restart server-metrics-collector

echo "安装完成: $TARGET"
systemctl status server-metrics-collector --no-pager || true
