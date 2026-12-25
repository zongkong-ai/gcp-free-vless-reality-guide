#!/usr/bin/env bash
# ==============================================================================
# 一键补注册 3x-ui systemd 服务并启动（修复安装后访问 502 / x-ui.service not found）
# 用法：在 GCP 网页 SSH 中先 sudo -i，然后执行：bash fix-3xui-systemd.sh [端口]
# ==============================================================================
set -euo pipefail

PANEL_PORT="${1:-20530}"

if [[ "${EUID}" -ne 0 ]]; then
  echo "[ERROR] 请先运行 sudo -i 切换到 root 后再执行本脚本。"
  exit 1
fi

if [[ ! -f /usr/local/x-ui/x-ui.service.debian ]]; then
  echo "[ERROR] 未找到 /usr/local/x-ui/x-ui.service.debian，请确认已完成 3x-ui 安装。"
  exit 1
fi

cp -f /usr/local/x-ui/x-ui.service.debian /etc/systemd/system/x-ui.service
cp -f /usr/local/x-ui/x-ui.sh /usr/bin/x-ui
chmod +x /usr/bin/x-ui

systemctl daemon-reload
systemctl enable --now x-ui
sleep 2

echo "=== systemd 状态 ==="
systemctl is-active x-ui

echo "=== 端口监听核验 (port ${PANEL_PORT}) ==="
ss -tulpn | grep ":${PANEL_PORT}" || echo "[WARN] 未检测到 ${PANEL_PORT} 监听，请用 x-ui 检查实际面板端口。"
