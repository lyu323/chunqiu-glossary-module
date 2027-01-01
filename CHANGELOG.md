# 变更记录

## v1.0.0
- 内置文档 158 个词条（含声明、用语、序章、十类正文、附录 A/B/C）与文档全文
- 每条标注 AUTO / NOFIX / FLAKY / GUIDE 状态，避免把"无解 / 误报"当成可执行项
- 附录 A 85 包名、附录 B 68 路径、附录 C 34 属性全量离线
- 按四型设备生成最小完美隐藏环境与模块正确配置清单、7 组牵制项、通用排查七步
- 纯只读 `check` 自查（16 项本机信号，不判定命中）
- WebUI（无外链）、`▶ 执行` 摘要、`updateJson`
- CI 安全门禁：纯文本 / 零联网 / 零后台 / 零写操作 / module.prop 规范 / 全 STORED / ≥150 词条

## v1.1.0
- 新增 `data/detector_hits.tsv`：4.7.1 实测异常项（风险应用 / Tricky Store Hook）
  与已消失项（异常进程 / zygote数值过大），逐条给出命中通道、词条编号、文档办法、优先级
- 新增 `data/hma_template.txt`：截图 8 个包名 + 附录 A 全量 85 + 扩充 3 的黑名单模板文本，
  附配置顺序与牵制项；纯文本，模块不写入任何 HMA 配置
- `glossary.sh` 新增 `hits` / `top` / `template` 三个子命令
- WebUI 新增「4.7.1 实测异常项（2）」卡与三个按钮
- 门禁加断言：命中项 ≥4 行、模板 8 包名齐全、三个子命令、WebUI 卡片
- `updateJson` / `module.prop` 升到 101，后续可覆盖更新

## v1.2.0
- `detector_hits.tsv` 扩为 4.7.1 最新截图 **6 项异常**：异常进程、风险应用、
  Miscellaneous Check(a)、zygote数值过大、TEE 环境不可信、Tricky Store Hook；
  每项含命中通道、词条编号、文档办法、优先级、配方文件
- 新增 `data/recipes/` 6 份逐项处置配方（判据、处置顺序、牵制项、关联词条、误报边界）
- `glossary.sh` 新增 `recipe <编号|名称>` / `recipes`；`hits` 输出补配方编号与路径
- WebUI 实测卡改为 6 项，新增「6 项配方」「风险应用配方」「TS Hook 配方」按钮
- 门禁加断言：命中项 ≥6 行、6 份配方且每份 >200 字节、recipe/recipes 子命令、WebUI 卡片
- `updateJson` / `module.prop` 升到 102

## v1.3.0
- 修 `top` 硬编码缺陷：原为固定 9 个编号且重复 #69、未覆盖 6 项实测；
  改为从 `detector_hits.tsv` 按优先级提取词条编号去重，支持 `top [P0|P1|all]`（默认 P0）
- 新增 `data/conflicts.tsv`：9 组互相牵制 / 二选一关系（Vold隔离↔Misc(3)、
  INET_GID↔Zygote 存在异常、仅还原挂载↔内核卸载模块、伪装安装来源↔隐藏应用列表生效2、
  PIF 全量覆盖↔Environment spoofing(148) 等），附取舍建议与词条编号
- 新增 `data/route.tsv`：7 步排查路线（记录现状 → 完整重启 → 最小集复测 →
  P0 风险应用 → P0 异常进程 → P1 三项 → 二分定位），每步含复测要求与文档依据
- `glossary.sh` 新增 `conflicts` / `route` 子命令，帮助文本同步
- WebUI：按钮按「基础查询 / 4.7.1 实测 / 配置清单」折叠分组（实测默认展开），
  新增 9 组牵制、排查路线、P0/P1 词条按钮、配方下拉速查、词条编号速查输入框，
  新增「牵制项与排查路线」卡
- 门禁加断言：9 组牵制、7 步路线、top 由实测驱动且无硬编码编号、WebUI v1.3.0 元素
- `updateJson` / `module.prop` 升到 103

## v1.4.0 — bug 修复回归

修复 4 处真实缺陷：

1. **`search` / `list` 正则注入**：原用 awk `~ q` 把用户输入当正则，
   搜 `GMS[` 会 `regular expression compile failed` 直接崩溃，搜 `Misc(a)` 静默漏检。
   改为 `index(tolower(...), tolower(q))` 字面匹配，任意 `[ ( * .` 字符都安全。
2. **`document` 正则注入**：`grep -n -i "$1"` → `grep -n -i -F -- "$1"` 固定串检索。
3. **WebUI 搜索空格截断 / shell 拼接**：原来 `q.replace(/'/g,"")` 后裸拼进命令，
   带空格会被截断成多参数、单引号被吞掉。新增 `shQuote()` 单引号包裹并转义内部单引号；
   `doShow` 同样走它；空结果给友好提示；placeholder 注明支持特殊字符。
4. **编号计数依赖注释行数**：`hits` / `recipes` / `conflicts` 用 `NR-2` 假定前面恰好
   2 行注释，增删注释会全体错位。改为 awk 内 `++n` 独立计数。

另修：`usage()` 的版本从写死 `v1.0.0` 改为读 `module.prop`；
`conflicts.tsv` 末行词条列由「七、Keystore」规范为 `123,124,126,131`。

门禁新增 10 条回归断言：字面匹配、固定串检索、无 `NR-2`、无旧版本硬编码、
WebUI shQuote 与空结果提示、update.json 与 module.prop / zipUrl 三者版本一致。

## v1.5.0 — stats 定序、文案去重、参数统一转义

修复 4 处缺陷 + 1 处加固：

1. **`stats()` 输出结构错乱**（v1.0 起一直存在）：awk 结果整体 `| sort`，
   把 `词条总数`、空行、`--- 类别 ---` 分隔符和类别行按字典序混排，
   「--- 类别 ---」跑到列表末尾、「词条总数: 158」夹在类别中间。
   改为 awk 内定序：状态按 AUTO/NOFIX/FLAKY/GUIDE，类别按 `entries.tsv` 首次出现顺序，
   去掉外层 sort；输出与文档目录顺序一致。
2. **`usage()` 文案重复/过时**：`top` 列了两次（其中一条还是旧版「按实测命中排序」描述），
   `hits` 仍写「含已消失项」（v1.2.0 起已是 6 项全异常）。均修正。
3. **`check()` 的 `adb_enabled` 拼接**：`getprop`(通常空) 与 `settings get global`
   无分隔直接相连，有值时会连成一串无法判读；且 `getprop adb_enabled` 本就不是该设置的来源。
   拆成两行并标明来源；`SELinux` 的 `getenforce` 失败时补 `未知` 兜底。
4. **WebUI 可变参数未统一转义**：`run(sub,arg)` 形式，所有下拉/编号参数一律经
   `shQuote`，子命令名保持页面内常量；`doShow` 去掉冗余的两次赋值。
5. 门禁新增 8 条回归断言（stats 无外层 sort、状态定序、usage 无重复 top 与过时描述、
   check 两行拆分与兜底、WebUI run(sub,arg)/shQuote(arg)、无裸拼 plan、doShow 简化）。

## v1.6.0 — 通道释义与空结果修复

修复 4 处 + 新增 1 项能力：

1. **`hits()` 词条编号格式**：`$4` 是逗号分隔的多个编号，原来直接 `#%s` 输出
   `#69,113,75,115`，前缀只作用于第一个。改为逐条拼成 `#69 #113 #75 #115`
   （与 v1.4.0 修 `conflicts.tsv` 末行同类问题）。
2. **`search` 终端侧空结果静默**：WebUI 已有友好提示，终端仍只输出一行标题。
   补 `END { if (!hit) ... }` 提示，与 v1.4.0 的字面匹配修复配套。
3. **`top XX` 静默空结果**：未知分组仍打标题后空转。加分组校验，明确列出
   `P0 / P1 / all` 并返回非零；`plan` 未知设备类型也列出四种合法值。
4. `report()` 末尾补命令引导（channels / hits / recipe）。
5. **新增 `channels` 子命令**：4.7.1 说明页出现的 15 个通道标记
   （dir / pm / gpi / intent / intent-profile / receiver / cgroup / ppid / avc /
   dex2oat-flags / keystore / tee / side-channel / soft-reboot 等）逐条释义，
   明确标注「文档未给出缩写表，释义由社区实测与行为观察整理」，不冒充官方判据。
   WebUI 加「通道释义」按钮与说明卡。

门禁新增 10 条回归断言（含 hits↔channels 覆盖一致性）（编号格式、search/top 空结果、plan 合法值、channels 命令与 16 条数据、
WebUI 入口、report 引导），并保留 `update.json` 三者版本一致性校验。

## v1.7.0 — 安装脚本修复与打包内容门禁

修复 3 处真实缺陷：

1. **`customize.sh` 的 `ui_print` 引号未闭合**：上一版把多行变更块插进了
   `ui_print "..."` 的引号内部，12 行说明被当成**一个带换行的超长参数**，
   安装界面只会打印一大坨、且各行不再是独立提示。现拆成 12 条独立 `ui_print`。
2. **`action.sh` / `uninstall.sh` 用 `MODDIR=${0%/*}`**：以相对路径调用
   （`sh action.sh`）时 `${0%/*}` 不含斜杠会退成 `action.sh` 本身，拼出
   `action.sh/bin/glossary.sh` 直接报错。实测复现后改为
   `MODDIR=$(cd "$(dirname "$0")" && pwd)`，与 `glossary.sh` 写法一致。
3. **WebUI 非 KSU 环境的回退分支**用 `cmd.split('glossary.sh ')[1]` 取子命令，
   若查询参数里恰好含 `glossary.sh ` 会取错片段；改为直接回显完整命令。

门禁新增 7 条断言：`customize.sh` 每条 `ui_print` 引号配对且不少于 10 条、
两个脚本不用 `${0%/*}`、WebUI 无脆弱 split，以及**逐条读取 zip 内条目**确认
无 ELF / 无嵌套 ZIP（此前只查工作区文件，打包结果是盲区）。

## v1.8.0 — 子命令登记一致性

修复 1 处 + 防退化加固：

1. **`usage()` 漏声明 `safety`**：case 分支里有 `safety) safety ;;`，帮助里却没列，
   用户只能从 `plan` / `report` 附带看到安全边界，无法主动查询。补上声明。
2. 门禁新增 **usage 声明 ↔ case 分支严格集合一致**断言：以后新增/删除子命令，
   只要帮助与分发有一边漏登记就拦下；另保留 `safety` 显式断言。
   顺手清理 v1.7.0 遗留的一行死代码 `_ch=_g6  # placeholder`。

一致性检查同时确认：19 个子命令全部可执行、18 条帮助声明（补 safety 后 19 条），
词条 158 / 通道释义 15 / 配方 6 / 牵制 9 组不变。

## v1.9.0 — 脚本结构修复与嵌套定义门禁

**本轮最值钱的一处**：`appendix()` 函数体内竟然嵌着一份完整的 `channels()` 定义和
一个 `case "$1" in ... esac` 参数分发；文件末尾另有一份独立的 `channels()` 与全局分发。
来源是前几轮"在 case 前插入新函数"时定位到了 appendix 内部的 case，把整个函数块插进了
appendix 体内。POSIX sh 允许在函数被调用时再定义函数，且 appendix 的 `$1` 恰好是
`a`/`b`/`c`，所以 19 个子命令回归**全部正常**、表面上完全无症状——但这是极脆弱的
隐式结构，后续任何插入都可能再次插错位置。

修复：`appendix()` 只保留参数 case，`channels()` 仅存顶层一份（共 1 个定义）。
门禁新增 5 条断言：函数定义不重复、顶层函数体内无嵌套函数定义、
`channels()` 定义数恰为 1、`appendix()` 段内不含 `channels()`。

修复后重跑 19 个子命令全量回归：退出码全 0、输出行数与修复前一致。

## v1.10.0 — 结构自检子命令

- 新增 `system`：一键只读汇总版本、158 词条、附录 A/B/C、15 通道释义、
  6 项实测映射、6 份配方、9 组牵制、7 步路线与函数/分发登记数，便于刷前核对包内容
- 修新子命令初版引用未定义的 `$MODPROP`（版本行输出空），改用 `$MODDIR/module.prop`；
  门禁加「不得引用 MODPROP」与「system 声明/分发齐全」2 条断言
- usage 声明与 case 分发同步扩到 20 个，集合一致性断言继续生效

## v1.11.0 — 只读自查兜底与结构标注

- `check()` 的 `adb_enabled(getprop)` 在属性为空时输出空行（getprop 失败也返回 0，
  `|| echo 未知` 不会触发），现用 `grep -v '^$' || echo 未知` 明确标出未知
- `system` 把「函数定义 22 个 · 分发分支 20 个」改为明确标注
  「20 个子命令 + 2 个内部函数」，不再让人误以为登记不一致
- 门禁加 2 条断言防止两处回退；其余 158 词条 / 15 通道 / 6 配方 / 9 牵制 / 7 路线不变

## v1.12.0 — 数据单源化与模块架构自检

**真 bug**：`plan()` 的「二、配置牵制项」硬编码 7 组、「三、通用排查方法」硬编码 6 步，
而 `conflicts.tsv` 已有 9 组、`route.tsv` 已有 7 步（v1.3.0/v1.7.0 新增数据后没同步
plan 的文案）。查配置清单看到的是过期子集，与 `conflicts` / `route` 子命令自相矛盾。
现 plan 两段都直接读 tsv，单一数据源，与 WebUI/子命令口径一致。

- 新增 `arch` 子命令：纯文本层 / 数据层 / 引导层 / 分发层 / 门禁层 五段只读架构自检
- 门禁新增 4 条断言（arch 登记、plan 两处 tsv 引用、四层说明）
- usage 声明与 case 分发同步扩到 21 个，集合一致性断言继续生效

## v1.13.0 — 四型设备数据单源与只读兜底

- 新增 `data/tiers.tsv`：四型设备 × 最小完美隐藏环境 / 密钥模块 / KPM 侧信道 / 复测要求，
  全部按文档序章整理；`plan()` 的最小栈与新增 `tiers` 子命令共用同一份数据，
  不再有 case 硬编码与数据漂移
- `check()` 补两处真 bug：`vold 隔离属性`、`vbmeta 状态` 在 getprop 属性为空时输出空值
  （getprop 失败也返回 0，`|| echo 未知` 不触发），统一改用 `grep -v '^$' || echo 未知`
- WebUI 补 `tiers` / `arch` / `system` 三个入口；门禁加 5 条断言
- usage 声明与 case 分发同步扩到 22 个，集合一致性断言继续生效
