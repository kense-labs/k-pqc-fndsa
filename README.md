# k-pqc-fndsa

K2004 · 紧凑格签名 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

FIPS 206 FN-DSA (Falcon) NTRU 紧凑格签名：Z_12289[X]/(X^16+1) NTRU 方程 s1 = c - s2*h mod q 与严格 L2 范数界 ||s1||^2 + ||s2||^2 <= beta^2 校验。

## 架构与安装

根门面 [`pqc_fndsa.k`](pqc_fndsa.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import pqc_fndsa;`：

```sh
k add kense-labs/k-pqc-fndsa --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](pqc_fndsa.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：维度参数 (256/512/1024/2048) x 签名短向量尺度 (0..2) x 篡改模式 (0=正常/1=篡改c/2=篡改s2/3=超L2界) 共 48 组状态。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
