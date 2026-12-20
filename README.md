# k-kv-memcached

K0626 · 分布式缓存 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Memcached 批量多键查询引擎，检查键合法性与 TTL 过期时间，返回命中计数、命中位掩码与聚合值。

## 架构与安装

根门面 [`kv_memcached.k`](kv_memcached.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import kv_memcached;`：

```sh
k add kense-labs/k-kv-memcached --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](kv_memcached.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：当前时刻 0..3、查询键数 0..3 与过期键分布共 48 组多键查询。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
