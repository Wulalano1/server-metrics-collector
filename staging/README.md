# staging 服务器指标采集

首次安装前在当前环境目录执行 `install -m 0600 collector.env.example collector.env`，填写与运维平台一致的 `METRICS_PUSH_TOKEN`。已有配置请保留。

```bash
cd server-metrics-collector-staging
chmod +x install.sh collector.sh
sudo ./install.sh
```

手动试推：

```bash
./collector.sh --dry-run
./collector.sh
```

日志：`sudo journalctl -u server-metrics-collector -f`
