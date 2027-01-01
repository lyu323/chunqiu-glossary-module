# 春秋词条 · 环境自查与配置索引（chunqiu_glossary）

一个 **KernelSU / Magisk 兼容的纯文本模块**：把公开文档
《[春秋检测项解决方案（跟进最新版本）中文版](https://mingzun09.github.io/Chunqiu-Detector-Problem-solution/#/language/answer_zh)》
（核对版本 4.6.6 / 79）的 **158 个词条全部内置离线**，提供逐条状态、只读自查与配置引导。

## 先说清楚：不是"一键全隐藏"模块（不自动隐藏）

文档自身有 **93 条**标注「待补充 / 暂时未知 / 无解决方案 / 不提供解决方案」，
**18 条**属误报、侧信道或不稳定检测，另有多组配置互相牵制；文档声明里也写明
「解决办法不保证完全生效」「检测结果仅作调试参考」。因此**不存在一个能把全部词条
一次性隐藏的模块**，声称能做到的反而是不可信的。本模块交付的是可信的那部分：

- 全部 **158 词条**离线索引（`data/entries.tsv`）+ 文档全文（`data/DOCUMENT.md`）
- 每条标注状态：`AUTO`(38 有文档办法) / `NOFIX`(93 无解·待补充) / `FLAKY`(18 误报·不稳定) / `GUIDE`(9 序章·用语·附录)
- 附录 A **85** 个风险包名、附录 B **68** 条可疑路径、附录 C **34** 个被检查属性
- 按四型设备（真解锁 / 假回锁 / 免解 / 自签）输出「最小完美隐藏环境」与模块正确配置清单
- **7 组配置牵制项**（Vold 隔离、限制 zygote 权限、仅还原挂载、审计日志补丁、输入法预设、伪装安装来源等互相触发）
- 通用排查七步、文档明确无自动解的 10 类条目、合规与安全边界

## v1.13.0：四型设备数据单源与只读兜底

- 新增 `tiers.tsv` 与 `tiers` 子命令；plan 最小栈改读数据表
- 修 check 的 vold/vbmeta 空值；WebUI 补 3 个入口；门禁加 5 条断言

## v1.12.0：数据单源化与架构自检

- 修 `plan()` 硬编码牵制 7 组 / 路线 6 步与 tsv 9 组 / 7 步不一致
- 新增 `arch` 四层架构自检；门禁加 4 条断言；usage / case 扩到 21 个

## v1.11.0：只读自查兜底与结构标注

- `check()` 的 getprop 空值补「未知」；`system` 区分内部函数与子命令；门禁加 2 条断言

## v1.10.0：结构自检子命令

- 新增 `system` 一键汇总包内结构与登记数；修未定义 MODPROP 导致版本行为空
- 门禁加 2 条断言；usage / case 同步扩到 20 个

## v1.9.0：脚本结构修复与嵌套定义门禁

- 修 `appendix()` 内嵌的 `channels()` 定义与重复 case（表面无症状、结构极脆弱）
- 门禁加函数不重复 / 不嵌套 / channels 单定义断言；19 子命令全量回归通过

## v1.8.0：子命令登记一致性

- 修 `usage()` 漏声明 `safety` 子命令；门禁加 usage↔case 集合一致性断言防退化
- 清理门禁里一行死代码

## v1.7.0：安装脚本修复与打包内容门禁

- 修 `customize.sh`：多行变更块被并进单个 `ui_print` 引号内，改 12 条独立输出
- 修 `action.sh` / `uninstall.sh`：`${0%/*}` 相对路径调用失败，改 `dirname` 绝对定位
- 修 WebUI 回退分支的脆弱 `split`；门禁加 zip 内条目纯文本检查（此前是盲区）

## v1.6.0：通道释义与空结果修复

- 新增 `channels`：15 个通道标记释义（dir/pm 双通道、gpi/intent 包可见性、cgroup/ppid 进程聚类等）
- 修 `hits` 词条编号 `#69,113,...` → `#69 #113 ...`；补 `search` / `top` 空结果提示；
  `plan` 未知类型列出四种合法值；`report` 补命令引导
- 门禁加 9 条回归断言

## v1.5.0：统计定序与参数转义

- 修 `stats` 的 `| sort` 把标题/分隔符/总数打乱（v1.0 起存在的显示 bug），改 awk 内定序
- 修 `usage` 的 `top` 重复与 `hits` 过时描述；修 `check` 的 `adb_enabled` 拼接与 SELinux 兜底
- WebUI 改 `run(sub,arg)`，所有可变参数统一经 `shQuote`；门禁加 8 条回归断言

## v1.4.0：bug 修复

- `search` / `list` 改字面匹配，搜 `GMS[` 不再让 awk 正则编译崩溃；`document` 用 `grep -F`
- WebUI 搜索加 `shQuote`，支持空格与 `[ ( ' ` 等特殊字符，空结果有提示
- `hits` / `recipes` / `conflicts` 编号改独立计数，不再依赖注释行数
- `usage` 版本读 `module.prop`；门禁加 10 条回归断言

## v1.3.0：牵制项与排查路线

`conflicts` 输出 9 组互相牵制 / 二选一关系，`route` 输出 7 步排查路线；
`top` 改为由实测映射驱动并支持 `top [P0|P1|all]`（修掉旧版硬编码重复编号）。
WebUI 按基础 / 实测 / 配置折叠分组，加配方下拉与词条编号速查。

## v1.2.0：6 项实测异常 + 逐项配方

`data/detector_hits.tsv` 覆盖最新截图的 6 项异常，每项映射到词条编号、命中通道、
优先级与 `data/recipes/*.md` 配方；`hits` 看索引，`recipes` 列配方，
`recipe <编号|名称>`（如 `recipe 2` 或 `recipe 风险应用`）输出完整处置顺序。
配方只重组文档办法，**不含任何写操作**。

## v1.1.0 新增：4.7.1 实测映射

`data/detector_hits.tsv` 把截图里的 2 项异常（风险应用、Tricky Store Hook）与
已消失的 2 项（异常进程、zygote数值过大）映射到词条编号、命中通道与文档办法。
`hits` / `top` 看索引，`template` 输出 HMA-OSS 黑名单模板文本（8 个实测包名 +
附录 A 全量），**仅文本，模块不写入任何模块配置**。

## 用法

刷 `FLASH-THIS-chunqiu-glossary-v1.13.0.zip`（**不要解压**），在管理器：
- `<> 打开` → WebUI：按钮直接查统计 / 自查 / 清单 / 附录
- `▶ 执行` → 输出词条统计摘要

或终端（只读，无需 root 也能跑大部分）：
```
sh /data/adb/modules/chunqiu_glossary/bin/glossary.sh stats
sh /data/adb/modules/chunqiu_glossary/bin/glossary.sh search 风险应用
sh /data/adb/modules/chunqiu_glossary/bin/glossary.sh show 136
sh /data/adb/modules/chunqiu_glossary/bin/glossary.sh plan 真解锁
sh /data/adb/modules/chunqiu_glossary/bin/glossary.sh check
sh /data/adb/modules/chunqiu_glossary/bin/glossary.sh report
```

子命令：`stats` / `cats` / `list [关键字]` / `search <词>` / `show <编号>` / `plan [设备]` /
`check` / `report` / `hits` / `recipes` / `recipe` / `conflicts` / `route` / `top` / `template` / `appendix <a|b|c>` / `document [关键字]` / `safety`。

## 安全边界（CI 强制断言）

- 纯文本：无二进制、无 .so、无 .dex、无 apk、无 ELF
- 零联网：脚本无 `curl` / `wget` / `nc` / 网络调用，WebUI 无任何外链资源
- 零后台、零开机自启：无 `service.sh`、无 `post-fs-data.sh`、无静态广播 / 服务
- 全只读：脚本只用 `cat` / `ls` / `stat` / `id` / `getprop` / `settings get` / `grep` / `awk` / `sed` / `wc` / `date`
  **不写属性、不删目录、不改权限、不刷模块、不重启、不改系统分区、不注入、不 hook**
- 不内置 keybox、闭源模块、指纹、提权利用、绕过检测代码
- 用途约束同文档：仅面向 Android 技术爱好者做技术学习、环境研究与自查定位；
  **严禁用于绕过应用反作弊、规避风控机制、游戏作弊等违法违规场景**

## 构建

```bash
bash build.sh                 # 生成 FLASH-THIS-*.zip（全 ZIP_STORED）
python3 tools/check_safety.py # 安全与规范门禁
```

CI 在每次 push / tag 跑门禁与打包，tag 发布 Release 并生成 `SHA256SUMS.txt`。

## 致谢与许可

词条内容来自 [mingzun09/Chunqiu-Detector-Problem-solution](https://github.com/mingzun09/Chunqiu-Detector-Problem-solution)，
仅作离线索引与技术学习用途；原文档版权归原作者。模块脚本与 WebUI 为本项目自写，MIT。
