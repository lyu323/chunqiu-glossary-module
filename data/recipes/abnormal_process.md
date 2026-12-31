# 异常进程（4.7.1 实测）
判据：审计日志泄露 + cgroup 内进程组扫描 / PPID 聚类，按 PPid 聚成父子组，组里 uid / 父进程 / cgroup 层级不符时对每个异常 tgid 逐条报。
处置顺序：
1. `su -c ps -ef | grep <pid>` 反查，通常是 lspd / Tricky-Store 这类有 root 权限的守护进程。
2. **完整重启一次**先消 KSU 热重启残留（文档「具有ROOT权限的进程」明确该项）。
3. 不要同时叠加审计日志补丁类内核方案与 PathMask 的 procguard —— 前者会触发「环境伪造」。
4. 能升就升安全补丁到 2026/01/01，仅显著降低检出，无法完全解决（Android 17 正式发布才彻底修）；不想升系统可忽略且文档注明有误报。
5. 只改进程名 / 只隐藏单个 cgroup 目录消不掉整组；复验同时看 Tgid / PPid / cgroup 归属是否自洽。
关联：#69 异常进程0000、#113 具有ROOT权限的进程、#75 环境伪造、#115 Current-app-root-domain-trace。
