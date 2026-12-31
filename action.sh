#!/system/bin/sh
# 「执行」动作：只输出当前状态摘要，不做任何写操作。
MODDIR=$(cd "$(dirname "$0")" && pwd)
exec sh "$MODDIR/bin/glossary.sh" stats
