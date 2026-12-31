#!/system/bin/sh
# 安装期只输出说明，不写系统分区、不改属性、不删目录、不启动服务。
ui_print "- 春秋词条 · 环境自查与配置索引 v1.6.0"
ui_print "- 内置文档全部 158 词条（含附录 A/B/C）"
ui_print "- 纯只读诊断 + 配置引导，不自动隐藏任何检测项"
ui_print "- 用途：技术学习 / 环境研究与自查定位"
ui_print "- 新增 channels：4.7.1 说明页 15 个通道标记释义（文档未给缩写表，社区实测整理）
- 修复：hits 词条编号格式、search/top 空结果提示、plan 未知类型列出合法值、report 命令引导
- 修复：stats 统计排序错乱、usage 重复/过时文案、check 的 adb_enabled 拼接与 SELinux 兜底
- 加固：WebUI 所有可变参数统一经 shQuote 转义（run(sub,arg) 形式）
- 修复：字面搜索（特殊字符不再崩溃）、WebUI 空格截断、编号计数依赖注释行数
- 新增 conflicts / route：9 组牵制关系 + 7 步排查路线
- 新增 recipe / recipes：6 项实测异常逐项处置配方
- hits / top / template：4.7.1 实测异常项 → 词条索引 + 黑名单模板
- 请在管理器 WebUI 或终端用 bin/glossary.sh 查询"
