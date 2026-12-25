# server-metrics-collector

运维平台宿主机采集脚本，推送到 `ops-api.dev.iannil.net`。

## 安装前准备

在对应环境目录下执行以下步骤。已有 `collector.env` 时请直接编辑，避免覆盖。

```bash
install -m 0600 collector.env.example collector.env
# 在本机编辑 collector.env，填写与 ops-api 一致的 METRICS_PUSH_TOKEN
```

配置由 Bash 读取，只使用可信文件。配置和令牌不要提交。旧版曾把推送令牌写入仓库，升级时请同时轮换服务端和所有采集器的令牌。

服务需要 systemd 247 或以上版本，通过 `LoadCredential` 将仅 root 可读的配置交给动态用户。重新安装会重启对应服务，使用新配置。Docker 状态采集还要求宿主机的 Docker 套接字允许 `docker` 组访问，该组具备主机管理权限。其他采集服务无需加入此组。

## 仓库结构

```
staging/                  → 服务器指标（CPU / 内存 / 磁盘）
grey/                     → 服务器指标
docker/staging/           → Docker 容器状态
docker/grey/              → Docker 容器状态
service-health/staging/   → 服务端口探针（自动采集本机 TCP 监听端口）
service-health/grey/      → 服务端口探针
service-health/production/→ 服务端口探针
```

---

## 一、服务器指标

### 部署（staging）

```bash
git clone https://github.com/Wulalano1/server-metrics-collector.git /opt/server-metrics-collector-repo
cd /opt/server-metrics-collector-repo/staging
# 首次安装请先按「安装前准备」创建并编辑本目录的 collector.env
chmod +x install.sh collector.sh
sudo ./install.sh
```

### 部署（grey）

```bash
git clone https://github.com/Wulalano1/server-metrics-collector.git /opt/server-metrics-collector-repo
cd /opt/server-metrics-collector-repo/grey
# 首次安装请先按「安装前准备」创建并编辑本目录的 collector.env
chmod +x install.sh collector.sh
sudo ./install.sh
```

### 验证

```bash
./collector.sh
sudo journalctl -u server-metrics-collector -f
```

---

## 二、Docker 状态监控

与服务器指标相同流程：clone 同一仓库，进入 `docker/<环境>` 目录安装。

### 部署（staging）

```bash
git clone https://github.com/Wulalano1/server-metrics-collector.git /opt/server-metrics-collector-repo
cd /opt/server-metrics-collector-repo/docker/staging
# 首次安装请先按「安装前准备」创建并编辑本目录的 collector.env
chmod +x install.sh collector.sh
sudo ./install.sh
```

### 部署（grey）

```bash
git clone https://github.com/Wulalano1/server-metrics-collector.git /opt/server-metrics-collector-repo
cd /opt/server-metrics-collector-repo/docker/grey
# 首次安装请先按「安装前准备」创建并编辑本目录的 collector.env
chmod +x install.sh collector.sh
sudo ./install.sh
```

### 验证

```bash
./collector.sh --dry-run
./collector.sh
sudo journalctl -u docker-status-collector -f
```

---

## ops 后台配置

ops-api 容器 `.env` 需有：

```env
OPS_DB_HOST=...
OPS_DB_DATABASE=ops_platform
METRICS_PUSH_TOKEN=<从安全渠道配置的新令牌>
DOCKER_MONITOR_ENABLED=true
```

与各目录 `collector.env` 中 `METRICS_PUSH_TOKEN` 一致。

推送接口：

| 类型 | 路径 |
|------|------|
| 服务器指标 | `POST /api/v1/server/metrics/report` |
| Docker 状态 | `POST /api/v1/docker/report` |
| 服务端口探针 | `POST /api/v1/service-health/report` |

---

## 三、服务端口探针

与服务器指标、Docker 相同流程：clone 同一仓库，进入 `service-health/<环境>` 目录安装。

脚本通过 `ss -tlnH` **自动发现本机所有 TCP 监听端口**并探针，无需手动配置端口列表。可选 `PROBE_EXCLUDE_PORTS` 排除端口，或 `PROBE_TARGETS` 完全手动指定。

### 部署（staging）

```bash
git clone https://github.com/Wulalano1/server-metrics-collector.git /opt/server-metrics-collector-repo
cd /opt/server-metrics-collector-repo/service-health/staging
# 首次安装请先按「安装前准备」创建并编辑本目录的 collector.env
chmod +x install.sh collector.sh
sudo ./install.sh
```

### 部署（grey）

```bash
git clone https://github.com/Wulalano1/server-metrics-collector.git /opt/server-metrics-collector-repo
cd /opt/server-metrics-collector-repo/service-health/grey
# 首次安装请先按「安装前准备」创建并编辑本目录的 collector.env
chmod +x install.sh collector.sh
sudo ./install.sh
```

### 部署（production）

```bash
git clone https://github.com/Wulalano1/server-metrics-collector.git /opt/server-metrics-collector-repo
cd /opt/server-metrics-collector-repo/service-health/production
# 首次安装请先按「安装前准备」创建并编辑本目录的 collector.env
chmod +x install.sh collector.sh
sudo ./install.sh
```

### 验证

```bash
./collector.sh --dry-run
./collector.sh
sudo journalctl -u service-health-probe -f
```

可选：编辑 `/opt/service-health-probe/collector.env` 设置 `PROBE_EXCLUDE_PORTS` 或 `PROBE_TARGETS`，改完重启 `service-health-probe` 服务。
