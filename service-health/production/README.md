# production 服务端口探针

首次安装前在当前环境目录执行 `install -m 0600 collector.env.example collector.env`，填写与运维平台一致的 `METRICS_PUSH_TOKEN`。已有配置请保留。

脚本每次运行通过 `ss -tlnH` **自动发现本机所有 TCP 监听端口**并探针（80 用 HTTP，其余含 443/8443 用 TCP）。无需手动列举端口。对 `127.0.0.1:443` 做 HTTPS 会因缺少域名 SNI 易误报，故自动发现默认不做 HTTPS；若要用域名做 HTTPS，请在 `PROBE_TARGETS` 或运维平台探针配置中指定。

```bash
cd service-health/production
chmod +x install.sh collector.sh
sudo ./install.sh
```

手动试推：

```bash
./collector.sh --dry-run
./collector.sh
```

日志：`sudo journalctl -u service-health-probe -f`

可选配置（`/opt/service-health-probe/collector.env`）：

- `PROBE_EXCLUDE_PORTS=22,111` — 排除指定端口
- `PROBE_TARGETS='[...]'` — 完全手动指定目标（设置后不再自动发现）

改完配置：`sudo systemctl restart service-health-probe`
