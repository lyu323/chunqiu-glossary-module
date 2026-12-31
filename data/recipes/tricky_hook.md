# Tricky Store Hook
对应「TrickyStore Hook/2」：对比 Keystore 返回的证书链 / 密钥属性与真机 TEE 特征差异（含侧信道，不稳定）。
处置：
1. **重新打开或许消失**（文档原文，属侧信道不稳定）。
2. 更换密钥模块：TEESimulator-RS / OhMyKeymint；序章明确**不推荐原版 TrickyStore**（最后更新 2025-11-30，部分功能严重落后）。
3. 配置 target.txt 放入目标包名、删 `security_patch.txt`、boot hash 通常自动，**配置后重启复测**。
4. 仍报可搭配 OhMyKeymint 或等待模块更新（「Tee伪造3」「Tee伪造(2-c)」同源）。
⚠️ 换 keybox / RKP 密钥会改变认证状态且不一定可逆，先备份。
关联：#129 TrickyStore Hook/2、#126 Tee伪造3、#127 Tee伪造(2-c)、#128 找到了 TEESimulator、#133 发现TrickyStore/类似模块。
