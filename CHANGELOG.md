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
