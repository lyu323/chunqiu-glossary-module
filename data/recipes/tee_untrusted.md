# TEE 环境不可信
判据：证书链 / 密钥属性显示 TEE 行为被模拟或 TEE 损坏，Keystore2 反射创建 SIGN + ATTEST_KEY 混合用途密钥等交叉判定。
处置：
1. 先判断是否误报：假回锁 / 免解 / 完全无 root 的机器也会概率命中「TEE 伪造」类条目。
2. 更新 / 更换密钥模块（TEESimulator-RS、OhMyKeymint），按「模块正确配置」设置 target 列表、安全补丁日期、boot hash。
3. 直接删 `/data/adb/tricky_store/security_patch.txt` 最省事。
4. **改完必须重启再复测**（密钥 / TEE 类条目文档强制要求）。
⚠️ 更换 keybox / RKP 密钥 / 改安全补丁同步会改变设备 attestation 状态、不一定可逆，先备份相关目录。
关联：#123 TEE环境不可信、#124 TEE 伪造、#122 TEE 损坏、#125 TEE 伪造(2)、#126 Tee伪造3、#127 Tee伪造(2-c)、#131 Tampered Attestation Key(X)。
