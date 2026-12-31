# Miscellaneous Check(a)
判据：检查 dex2oat 相关标志（如 `dalvik.vm.dex2oat-flags`）；LSP / Xposed 类模块往往会修改它们。
处置：
1. `getprop | grep -i dex2oat` 看是否被写入。
2. 更换或更新 LSP / LSPosed 类模块（文档原文：通常是 LSP 的问题）。
3. 用最小集复测 + 二分定位，每次只启用一个模块 → 重启 → 复扫。
关联：#21 Miscellaneous Check（a）、#108 Found LSPHook Framework、#104 LSPosed Detected。
