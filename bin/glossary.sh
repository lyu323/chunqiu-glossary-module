#!/system/bin/sh
# 春秋词条 · 环境自查与配置索引（全只读）
#
# 严格只读：cat / ls / stat / id / getprop / grep / awk / sed / wc / date。
# 不写属性、不删目录、不改权限、不刷模块、不重启、不注入、不联网。
# 词条数据来自公开文档《春秋检测项解决方案（跟进最新版本）中文版》。
MODDIR=$(cd "$(dirname "$0")/.." && pwd)
DATA="$MODDIR/data"
ENTRIES="$DATA/entries.tsv"
DOC="$DATA/DOCUMENT.md"

hdr() { echo "===== $* ====="; }

usage() {
  hdr "春秋词条 $(sed -n 's/^version=//p' "$MODDIR/module.prop") · 158 词条离线索引"
  echo "用法: glossary.sh <子命令> [参数]"
  echo "  stats                 各类词条数与可解/无解/误报统计"
  echo "  list [类别关键字]      列出词条（可按类别或关键字过滤）"
  echo "  search <关键字>        在词条 / 检测方式 / 文档办法里搜索"
  echo "  show <编号>            显示一条词条的完整信息"
  echo "  cats                  列出全部类别"
  echo "  plan [设备类型]        按设备类型输出配置清单与牵制项"
  echo "  check                 本机只读信号自查（不判定命中）"
  echo "  report                输出完整可复制报告"
  echo "  appendix <a|b|c>      输出附录 A 包名 / B 路径 / C 属性"
  echo "  document [关键字]      检索文档原文（已内置全文）"
  echo "  hits                  4.7.1 实测 6 项异常 → 词条索引 / 通道 / 配方编号"
  echo "  template              HMA-OSS 黑名单模板文本（截图 8 包名 + 附录 A 全量）"
  echo "  recipe <编号|名称>      输出单项处置配方（6 项实测异常）"
  echo "  recipes               列出全部配方文件"
  echo "  conflicts             互相牵制 / 二选一关系（9 组）"
  echo "  route                 4.7.1 六项异常排查路线（P0→P1）"
  echo "  channels              通道标记释义（dir / pm / gpi / intent 等）"
  echo "  safety                用途约束与安全边界（只读说明）"
  echo "  system                模块结构与子命令登记自检（只读）"
  echo "  arch                  模块四层架构与数据单源自检（只读）"
  echo "  tiers                 四型设备 × 最小栈 / 密钥 / KPM / 复测要求"
  echo "  top [P0|P1|all]       优先词条（默认 P0，按实测映射去重）"
}

stats() {
  hdr "词条统计"
  # 固定顺序输出：不再把整段结果交给 sort，否则标题、分隔符与总数会被字典序打乱
  awk -F'\t' '!/^#/ {
      n++; s[$6]++; c[$2]++; if (!($2 in order)) order[$2]=++oc
    } END {
      print "词条总数: " n;
      print "";
      split("AUTO NOFIX FLAKY GUIDE", st, " ");
      for (i=1;i<=4;i++) { k=st[i]; if (k in s) print "  状态 " k ": " s[k] }
      print "--- 类别 ---";
      for (i=1;i<=oc;i++) for (k in c) if (order[k]==i) print "  " k ": " c[k];
    }' "$ENTRIES"
  echo
  echo "状态含义: AUTO=文档给出办法 / NOFIX=待补充·无解·不提供 / FLAKY=误报·不稳定·侧信道 / GUIDE=序章·用语·附录"
}

cats() { hdr "类别"; awk -F'\t' '!/^#/ {print $2}' "$ENTRIES" | sort -u; }

list() {
  hdr "词条列表 ${1:-全部}"
  # 字面匹配：避免用户输入 [ ( * . 等被 awk 当正则编译，导致报错或漏检
  awk -F'\t' -v q="$1" 'BEGIN{q=tolower(q)}
    !/^#/ && (index(tolower($2),q)>0 || index(tolower($3),q)>0) {
      printf "%3d [%s] %-6s %s\n",$1,$6,substr($2,1,12),$3
    }' "$ENTRIES"
}

search() {
  [ -z "$1" ] && { echo "需要关键字"; return 1; }
  hdr "搜索: $1"
  # 字面匹配（tolower 做大小写不敏感），不再用 ~ 正则，任意特殊字符都安全
  awk -F'\t' -v q="$1" 'BEGIN{q=tolower(q)}
    !/^#/ && (index(tolower($3),q)>0 || index(tolower($4),q)>0 || index(tolower($5),q)>0) {
      printf "\n#%d [%s] %s\n  类别: %s\n  检测: %s\n  办法: %s\n",$1,$6,$3,$2,substr($4,1,320),substr($5,1,320); hit++
  } END { if (!hit) print "未找到匹配词条（已按字面匹配，可换关键字或用 show <编号> 速查）" }' "$ENTRIES"
}

show() {
  [ -z "$1" ] && { echo "需要编号"; return 1; }
  awk -F'\t' -v n="$1" '!/^#/ && $1==n {
    print "===== #" $1 " " $3 " ====="; print "类别: " $2; print "状态: " $6;
    print ""; print "检测方式:"; print "  " $4; print ""; print "文档办法:"; print "  " $5;
  }' "$ENTRIES"
}

appendix() {
  case "$1" in
    a) cat "$DATA/appendix_a.txt" ;;
    b) cat "$DATA/appendix_b.txt" ;;
    c) cat "$DATA/appendix_c.txt" ;;
    *) echo "用法: appendix <a|b|c>" ;;
  esac
}

document() {
  hdr "文档原文检索 ${1:-前 60 行}"
  if [ -n "$1" ]; then grep -n -i -F -- "$1" "$DOC" | head -40
  else head -60 "$DOC"; fi
}

plan() {
  d=${1:-真解锁}
  hdr "配置清单 · 设备类型: $d"
  _row=$(awk -F'\t' -v q="$d" '!/^#/ && $2==q {print; exit}' "$DATA/tiers.tsv")
  if [ -z "$_row" ]; then
    echo "未知设备类型「$d」（可用 真解锁 / 假回锁 / 免解 / 自签），按真解锁输出"
    _row=$(awk -F'\t' '!/^#/ && $2=="真解锁" {print; exit}' "$DATA/tiers.tsv")
  fi
  echo "$_row" | awk -F'\t' '{printf "最小完美隐藏环境: %s\n密钥模块: %s\nKPM/侧信道: %s\n复测要求: %s\n",$3,$4,$5,$6}' 
  echo "APatch / FolkPatch 用户需额外加载 NoHello.kpm 防侧信道；新版管理器可能内置 SELinux hook（需手动开启），旧版可加载 SELinux_Hook.kpm。"
  echo
  hdr "一、模块正确配置"
  echo "  密钥模块: 目标应用写入包名列表(target.txt 或 WebUI)；正确配置安全补丁日期或直接删除 security_patch.txt；boot hash 通常自动"
  echo "  Zygisk 实现模块: 开启「使用 Zygisk 连接器」与「使用匿名内存」；「仅还原挂载」可能与管理器「内核卸载模块」冲突，二选一"
  echo "  应用隐藏模块: 黑名单模式=开启该模式的应用看不到黑名单模板内应用；白名单模式=只看得到白名单模板内应用"
  echo
  hdr "二、配置牵制项（不要同时开，按更优先一条取舍）"
  awk -F'\t' '!/^#/ && NF>=5 {printf "  %s <-> %s\n",$1,$2}' "$DATA/conflicts.tsv"
  echo
  hdr "三、通用排查方法"
  awk -F'\t' '!/^#/ && NF>=5 {printf "  %s %s\n",$1,$2}' "$DATA/route.tsv"
  echo "  原则: 每次只改一个变量 → 重启 → 复扫；密钥/TEE 类改完必须重启再复测"
  echo
  hdr "四、文档明确无自动解的条目（只作定位 / 忽略）"
  echo "  ROM detected (a) 无解决方案；异常进程0000 依赖安全漏洞（安全补丁 2026/01/01 仅降低检出，Android 17 才彻底修）"
  echo "  Looper fd图异常 修复方法未知；检测失败 不是命中；Superkey 检测 暂无应对模块"
  echo "  具有ROOT权限的进程 不提供解决方案；Mount Detector 多组与不一致的挂载 待补充"
  echo "  Tampered Attestation Key(16/31) 纯误报居多；设备为模拟器 / L1 不符 原厂机也会概率命中"
  echo
  hdr "五、附录"
  echo "  附录 A $(grep -c '^' "$DATA/appendix_a.txt") 行 · 附录 B $(grep -c '^' "$DATA/appendix_b.txt") 行 · 附录 C $(grep -c '^' "$DATA/appendix_c.txt") 行"
  echo "  用 appendix <a|b|c> 查看；附录 B/C 为只读比对，不要删 /proc /sys /dev /system"
  echo
  safety
}

check() {
  hdr "本机只读信号自查（不判定命中，仅供定位）"
  echo "时间: $(date)"
  echo "内核: $(cat /proc/sys/kernel/osrelease 2>/dev/null)"
  echo "版本: $(cat /proc/version 2>/dev/null | head -1)"
  echo "SELinux: $(getenforce 2>/dev/null || cat /proc/self/attr/current 2>/dev/null || echo 未知)"
  echo "cgroup: $(cat /proc/self/cgroup 2>/dev/null | head -1)"
  echo "mountinfo 行数: $(wc -l < /proc/self/mountinfo 2>/dev/null)"
  echo "overlay 挂载: $(grep -c overlay /proc/self/mountinfo 2>/dev/null)"
  echo "debug_ramdisk: $(grep -c debug_ramdisk /proc/self/mountinfo 2>/dev/null)"
  echo "maps 行数: $(wc -l < /proc/self/maps 2>/dev/null)"
  echo "tmp 元数据: $(stat -c '%U:%G %a %i' /data/local/tmp 2>/dev/null)"
  echo "adb_enabled(settings): $(settings get global adb_enabled 2>/dev/null || echo 未知)"
  echo "adb_enabled(getprop): $(getprop adb_enabled 2>/dev/null | grep -v '^$' || echo 未知)"
  echo "vold 隔离属性: $(getprop persist.sys.vold_app_data_isolation_enabled 2>/dev/null | grep -v '^$' || echo 未知)"
  echo "vbmeta 状态: $(getprop ro.boot.verifiedbootstate 2>/dev/null | grep -v '^$' || echo 未知) / $(getprop ro.boot.vbmeta.avb_version 2>/dev/null | grep -v '^$' || echo 未知)"
  echo "模块目录: $(ls /data/adb/modules 2>/dev/null | wc -l) 个"
  echo "Android/data 条目: $(ls /sdcard/Android/data 2>/dev/null | wc -l) 个"
  echo "密钥模块目录: $(ls -d /data/adb/tricky_store /data/adb/teesimulator 2>/dev/null | wc -l) 个"
  echo
  echo "提示: 自查结果与检测器实际结果不是同一判据；不稳定 / 侧信道项先排除偶发。"
}

safety() {
  hdr "用途约束与安全边界"
  echo "  仅面向 Android 技术爱好者，用于技术学习、环境研究与自查定位。"
  echo "  严禁用于绕过应用反作弊、规避风控机制、游戏作弊等违法违规场景。"
  echo "  本模块纯文本、零权限、零联网、零后台服务、零开机自启、零注入、零 hook。"
  echo "  不自动隐藏任何检测项：不写属性、不删目录、不改权限、不刷模块、不重启、不改系统分区。"
  echo "  文档方案受 ROM / 内核 / 管理器 / 模块组合影响，存在误报与偶发命中，不保证完全生效。"
  echo "  文档中大量词条标注「待补充 / 无解决方案 / 误报 / 不稳定」，不存在把全部词条一次性隐藏的可行方案。"
}

report() {
  hdr "春秋词条 · 环境自查报告"
  stats; echo; check; echo; hdr "牵制项与无解条目"; plan 真解锁
  echo
  echo "通道标记释义用 channels；6 项实测索引用 hits；逐项处置用 recipe <编号>。"
}

hits() {
  hdr "检测器 4.7.1 实测异常项 → 词条索引"
  awk -F'\t' '!/^#/ && NF>=7 {
    m=split($4,ids,","); idsTxt="";
    for(j=1;j<=m;j++) idsTxt=idsTxt " #" ids[j];
    printf "\n[%s] %s  (%s)\n  通道: %s\n  词条:%s\n  配方: recipe %d  (%s)\n  办法: %s\n",$6,$1,$2,$3,idsTxt,++n,$7,$5
  }' "$DATA/detector_hits.tsv"
  echo
  echo "提示: 通道标记来自检测器说明页；文档未给出缩写表，dir / pm 对应双通道，其余属包可见性 / Intent / 时序类。"
  echo "6 项均为异常；用 recipe <编号|名称> 看逐项处置配方，配方只重组文档办法、不含写操作。"
}

template() {
  hdr "HMA-OSS 黑名单模板（纯文本，只供手动复制）"
  cat "$DATA/hma_template.txt"
  echo
  echo "配置顺序: 对春秋检测开黑名单工作模式 → 套用模板 → 关「伪装安装来源」→ 不勾「输入法」预设"
  echo "牵制项: 若出现「Zygote 存在异常」需关掉「限制 zygote 权限」的 INET_GID；Vold 隔离与「Vold隔离已开启」互相牵制。"
}

top() {
  local group="${1:-P0}"
  case "$group" in
    P0|P1|all) ;;
    *) echo "未知分组: $group（可用 P0 / P1 / all）"; return 1 ;;
  esac
  hdr "优先处理词条（4.7.1 六项实测 · 分组 $group · 去重）"
  awk -F'\t' -v g="$group" '!/^#/ && NF>=7 {
    if (g != "all" && $6 != g) next;
    n=split($4,a,",");
    for(i=1;i<=n;i++) if(a[i] ~ /^[0-9]+$/ && !seen[a[i]]++) print $6, a[i]
  }' "$DATA/detector_hits.tsv" |
  sort -k1,1 -k2,2n | while read -r pri num; do
    show "$num" | head -9
  done
  echo
  echo "用法: top [P0|P1|all]，默认 P0；全部词条用 list / show <编号>。"
}

recipe() {
  [ -z "$1" ] && { echo "用法: recipe <编号|名称>，如 recipe 1 / recipe 风险应用"; return 1; }
  local target="$1" file=""
  case "$target" in
    1|异常进程) file=abnormal_process.md ;;
    2|风险应用) file=risk_apps.md ;;
    3|"Miscellaneous Check(a)"|misc_a) file=misc_a.md ;;
    4|zygote数值过大) file=zygote_count.md ;;
    5|"TEE 环境不可信") file=tee_untrusted.md ;;
    6|"Tricky Store Hook") file=tricky_hook.md ;;
    *) echo "无此配方，用 recipes 查看"; return 1 ;;
  esac
  hdr "处置配方 · $target"
  cat "$DATA/recipes/$file"
}

recipes() {
  hdr "逐项处置配方（6 项）"
  awk -F'\t' '!/^#/ && NF>=7 {printf "  recipe %d  [%s] %-24s → %s\n",++n,$6,$1,$7}' "$DATA/detector_hits.tsv"
  echo
  echo "用法: recipe <编号|名称>；配方为文档办法重组，不含任何写操作。"
}

conflicts() {
  hdr "互相牵制 / 二选一关系（9 组）"
  awk -F'\t' '!/^#/ && NF>=5 {printf "\n[%d] %s  ↔  %s\n  关系: %s\n  取舍: %s\n  词条: #%s\n",++n,$1,$2,$3,$4,$5}' "$DATA/conflicts.tsv"
  echo
  echo "原则: 每次只改一个变量 → 重启 → 复扫；方向相反的条目按更优先一条取舍。"
}

route() {
  hdr "4.7.1 六项异常排查路线（只读引导）"
  awk -F'\t' '!/^#/ && NF>=5 {printf "\n步骤 %s · %s\n  复测: %s\n  关联: %s\n  依据: %s\n",$1,$2,$3,$4,$5}' "$DATA/route.tsv"
  echo
  echo "全程只读引导：不含任何写操作；密钥/TEE 类改完必须重启再复测，侧信道先排除偶发。"
}

channels() {
  hdr "通道标记释义（4.7.1 实测说明页）"
  awk -F'\t' '!/^#/ && NF>=3 { printf "  %-18s %-8s %s\n",$1,$2,$3 }' "$DATA/channels.tsv"
  echo
  echo "来源: 检测器异常说明页的 [dir] [pm] [gpi] [intent] 等标记。"
  echo "文档明确未给出缩写表，dir / pm 对应「pm list packages」与 /sdcard/Android/data 双通道，"
  echo "其余为包可见性 / Intent / 时序侧信道类；释义由社区实测与行为观察整理，仅供定位参考。"
  echo
  echo "汇总: 用 hits 看 6 项实测各自的通道组合；用 recipe <编号> 看逐项处置配方。"
}


system() {
  hdr "模块结构自检（只读）"
  echo "版本: $(grep '^version=' "$MODDIR/module.prop" 2>/dev/null | cut -d= -f2)"
  echo "词条: $(awk '!/^#/ && NF' "$ENTRIES" | wc -l) 条 · 状态 4 类"
  echo "附录: A $(grep -c '^' "$DATA/appendix_a.txt") 行 / B $(grep -c '^' "$DATA/appendix_b.txt") 行 / C $(grep -c '^' "$DATA/appendix_c.txt") 行"
  echo "通道释义: $(awk '!/^#/ && NF>=3' "$DATA/channels.tsv" | wc -l) 条"
  echo "实测映射: $(awk '!/^#/ && NF>=7' "$DATA/detector_hits.tsv" | wc -l) 项"
  echo "处置配方: $(ls "$DATA/recipes" 2>/dev/null | wc -l) 份"
  echo "牵制关系: $(awk '!/^#/ && NF>=5' "$DATA/conflicts.tsv" | wc -l) 组"
  echo "排查路线: $(awk '!/^#/ && NF>=5' "$DATA/route.tsv" | wc -l) 步"
  _defs=$(grep -cE '^[a-z]+\(\) \{' "$0"); _branches=$(awk '/^case "\$1" in/{f=1;next} f&&/^  [a-z]+\) /{n++} END{print n+0}' "$0")
  echo "函数定义: $_defs 个（$_branches 个子命令 + $((_defs-_branches)) 个内部函数） · 分发分支 $_branches 个"
  echo "结构: 纯文本 / 零联网 / 零后台 / 零写操作；门禁校验 usage 与分发集合一致"
}


arch() {
  hdr "模块架构自检（只读 · 四层）"
  echo "纯文本层: entries.tsv $(awk '!/^#/ && NF' "$ENTRIES" | wc -l) 词条 · document.md 文档原文"
  echo "数据层: 附录 A/B/C · channels.tsv $(awk '!/^#/ && NF>=3' "$DATA/channels.tsv" | wc -l) 通道 · detector_hits.tsv $(awk '!/^#/ && NF>=7' "$DATA/detector_hits.tsv" | wc -l) 实测"
  echo "引导层: conflicts.tsv $(awk '!/^#/ && NF>=5' "$DATA/conflicts.tsv" | wc -l) 牵制 · route.tsv $(awk '!/^#/ && NF>=5' "$DATA/route.tsv" | wc -l) 步 · recipes/ $(ls "$DATA/recipes" | wc -l) 配方"
  echo "分发层: usage 声明与 case 分支严格一致；plan / conflicts / route 共用同一份 tsv"
  echo "门禁层: 纯文本 / 零联网 / 零后台 / 零写操作 / zip 内无 ELF 与嵌套 ZIP / 全 STORED"
  echo "约束: 仅技术学习与自查定位，不自动隐藏任何检测项"
}


tiers() {
  hdr "四型设备 × 最小完美隐藏环境（文档序章 · 数据单源）"
  awk -F'\t' '!/^#/ && NF>=6 {
    printf "  %s %s\n    最小栈: %s\n    密钥模块: %s\n    KPM/侧信道: %s\n    复测: %s\n",$1,$2,$3,$4,$5,$6
  }' "$DATA/tiers.tsv"
  echo "  说明: 四型设备定义为社区圈内首次规范化整理，不具法律层面权威性；"
  echo "        模块推荐为编者主观技术推荐，无商业利益关联；结果受 ROM/内核/模块组合影响"
}


case "$1" in
  stats) stats ;;
  cats) cats ;;
  list) list "$2" ;;
  search) search "$2" ;;
  show) show "$2" ;;
  appendix) appendix "$2" ;;
  document) document "$2" ;;
  plan) plan "$2" ;;
  check) check ;;
  report) report ;;
  channels) channels ;;
  conflicts) conflicts ;;
  route) route ;;
  recipe) recipe "$2" ;;
  recipes) recipes ;;
  hits) hits ;;
  template) template ;;
  top) top "$2" ;;
  safety) safety ;;
  system) system ;;
  arch) arch ;;
  tiers) tiers ;;
  *) usage ;;
esac
