#!/system/bin/sh
# 卸载只清理模块自身的状态文本，不动系统任何文件。
MODDIR=$(cd "$(dirname "$0")" && pwd)
[ -f "$MODDIR/state/last_report.txt" ] && : > "$MODDIR/state/last_report.txt"
exit 0
