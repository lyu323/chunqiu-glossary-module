# 风险应用（4.7.1 实测，P0）
双通道：`pm list packages` + `/sdcard/Android/data/<包名>`（Unicode 零宽字符绕过读取、目录名会被归一化）。只 `pm hide` 或只删目录都压不掉。
处置顺序：
1. 刷 [FuseFixer](https://github.com/5ec1cff/FuseFixer) 修目录读取（部分机型开作用域可能卡开机，安全模式关掉即可）。
2. HMA-OSS 更新到最新版 → 对春秋检测开**黑名单工作模式** → 套用 `template` 输出的黑名单模板（截图 8 个包名 + 附录 A 全量）。
3. 对春秋开「限制 zygote 权限」**除 INET_GID 外全开**。
4. 关掉对春秋的「伪装安装来源」（对应「隐藏应用列表生效2」）；**不要勾「输入法」预设**（触发实验性环境一致性判定）；Vold appdata 隔离与「Vold隔离已开启」互相牵制，慎开。
5. 若出现「Zygote 存在异常」(GID 3009 缺失)，则要**关掉**限制 zygote 权限里的 INET_GID —— 与第 3 步方向相反，按更优先一条取舍。
6. 每次只改一个变量 → 重启 → 复扫（二分定位）。
教程：https://www.coolapk1s.com/feed/74811869
关联：#136 风险应用、#141 隐藏应用列表生效2、#147 找到了Fgetpriority、#135 发现 ROOT 管理器、#139 SU binary detected。
