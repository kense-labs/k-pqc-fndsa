# 有限域契约验证

- 实现提交 `aa5f2f11fa4b76f8c0753480755371d71e944b76`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为FIPS 206 FN-DSA (Falcon) NTRU 紧凑格签名：Z_12289[X]/(X^16+1) NTRU 方程 s1 = c - s2*h mod q 与严格 L2 范数界 ||s1||^2 + ||s2||^2 <= beta^2 校验。
- [独立判据及枚举](model.k) 生成 48 个观察值，期望为真的有 6 个，为假的有 42 个。
- 输入边界为维度参数 (256/512/1024/2048) x 签名短向量尺度 (0..2) x 篡改模式 (0=正常/1=篡改c/2=篡改s2/3=超L2界) 共 48 组状态。
- 契约文件 SHA-256 为 `ca540cf7e8f389c2f839bb9bd456254af9ee75b3822c37c2a0bad7ea69a89aac`。

## 结果

```text
states: 95 generated, 48 distinct, 0 left on queue, depth 2
actions (times enabled): Done=47 Evaluate=47
VERDICT: PASS
states: 97 generated, 49 distinct, 0 left on queue, depth 2
actions (times enabled): Done=48 Evaluate=48
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if norm_sq > max_norm_sq {` 改为 `    if norm_sq < max_norm_sq {` 后，第 12 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
