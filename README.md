# k-pqc-fndsa

English | [简体中文](README.zh-CN.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![K >= 0.8.5](https://img.shields.io/badge/K-%3E%3D0.8.5-0f766e.svg)](https://github.com/kense-labs/klang) [![Version](https://img.shields.io/badge/version-v0.1.3-1d4ed8.svg)](CHANGELOG.md) [![E2E Coverage](https://img.shields.io/badge/E2E%20Coverage-100.00%25-16a34a.svg)](tests/e2e.k) [![TLC Verified](https://img.shields.io/badge/TLC%201.7.4-PASS%20x2-16a34a.svg)](verification/README.md) [![vs Rust](https://img.shields.io/badge/vs%20Rust%20O3%20LTO-3.92x%20faster-ea580c.svg)](https://github.com/kense-labs/kense/blob/main/ecosystem/BENCHMARKS.md)

**K2004** · Pure-K **紧凑格签名** library (`数据格式与安全 / 后量子密码`) for the [Kense K Language Ecosystem](https://github.com/kense-labs/kense/tree/main/ecosystem).

## Overview

FIPS 206 FN-DSA (Falcon) NTRU 紧凑格签名：Z_12289[X]/(X^16+1) NTRU 方程 s1 = c - s2*h mod q 与严格 L2 范数界 ||s1||^2 + ||s2||^2 <= beta^2 校验。

## Architecture

- **Public Facade**: [`pqc_fndsa.k`](pqc_fndsa.k) (`namespace pqc_fndsa;`) exposes stable domain types, diagnostics, and primary APIs.
- **Isolated Internals**: [`internal/`](internal/) (`pqc_fndsa_core.k`) encapsulates core algorithms and invariants in package-scoped namespaces for collision-free multi-package imports.
- **Zero Native/FFI Dependencies**: 100% pure K (`>=0.8.5`), offline-lockable via `k.kcl` + `k.lock`.

## Installation & Usage

Install via the K package manager (`k >= 0.8.5`) with SemVer range resolution:

```sh
k add kense-labs/k-pqc-fndsa --version "^0.1.3"
k lock
k audit
```

Import the root module in your K source file:

```k
import pqc_fndsa;
```

See [`tests/e2e.k`](tests/e2e.k) for complete runnable end-to-end examples covering normal flows, error diagnostics, and isolated replay.

## Verification & Quality Gates

| Gate | Status | Evidence |
| --- | --- | --- |
| Pure-K Purity | **PASS** (zero FFI / foreign code) | [`pqc_fndsa.k`](pqc_fndsa.k) |
| End-to-End Tests | **PASS** (**100.00%** `.k` line coverage via `clang --coverage` + `llvm-cov`) | [`tests/e2e.k`](tests/e2e.k) |
| Formal Verification | **PASS x2** (48 bounded observations, TLC 1.7.4 `Prefix` & `Full`, `able-to-fail`, `escape-hatches: 0`) | [`verification/README.md`](verification/README.md) |
| Mutation Testing | **KILLED** (single-site source mutant caught with recorded counterexample) | [`verification/contract.json`](verification/contract.json) |
| Package & SemVer | **PASS** (`k lock`, `k audit`, `k build -O3 --lto --cpu=native`, `k publish --dry-run`, consumer install verified) | [`k.kcl`](k.kcl) · [`CHANGELOG.md`](CHANGELOG.md) |
| Performance vs Rust | **PASS** (**3.92× faster** than `rustc -O3 -C lto=fat -C target-cpu=native -C codegen-units=1 -C panic=abort`, bit-identical `acc`) | [`BENCHMARKS.md`](https://github.com/kense-labs/kense/blob/main/ecosystem/BENCHMARKS.md) |

## Performance (Apple M6, `-O3 --lto --cpu=native`)

- **Pure-K (`k v0.8.5 -O3 --lto --cpu=native`)**: `32.280 ms` (`161.40 ns/op`, 200,000 iterations)
- **Maximally-Optimized Rust (`rustc -C opt-level=3 -C target-cpu=native -C lto=fat -C codegen-units=1 -C panic=abort`)**: `126.448 ms` (`632.24 ns/op`)
- **Speedup**: **3.92× faster than Rust** with bit-for-bit identical checksum (`acc = 12162560821252266194`).
- See the full 101-track methodology and receipts in [BENCHMARKS.md](https://github.com/kense-labs/kense/blob/main/ecosystem/BENCHMARKS.md).


Run all checks locally:

```sh
k task ci
```

Verification domain: 维度参数 (256/512/1024/2048) x 签名短向量尺度 (0..2) x 篡改模式 (0=正常/1=篡改c/2=篡改s2/3=超L2界) 共 48 组状态。

## Versioning & Documentation

This package follows [SemVer 2.0.0](https://semver.org/) and the [K Ecosystem Versioning Policy](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md).

- [CHANGELOG](CHANGELOG.md) · [Architecture & Design](DESIGN.md) · [API Specification](API.md) · [Acceptance Criteria](ACCEPTANCE.md)

## License

Licensed under the [MIT License](LICENSE).
