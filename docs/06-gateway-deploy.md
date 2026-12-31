# 06 部署本地 DCS 网关

## 1. 克隆并安装依赖

```sh
git clone https://github.com/margrop/xiaodu-xiaozhi-bridge.git
cd xiaodu-xiaozhi-bridge

python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
```

## 2. 放置证书

```text
certs/fullchain.pem
certs/privkey.pem
```

或设置 `TLS_CERT` / `TLS_KEY`。

## 3. 配置环境变量

```sh
export TLS_CERT="$PWD/certs/fullchain.pem"
export TLS_KEY="$PWD/certs/privkey.pem"
export XIAOZHI_HOST=192.0.2.10
export XIAOZHI_PORT=8000
export XIAOZHI_DEVICE_ID=xiaodu-speaker
```

示例文件见 [examples/.env.example](../examples/.env.example)。

## 4. 启动网关

```sh
.venv/bin/python scripts/du_gateway.py
```

应看到：

```text
du_gateway listening :8544
```

## 5. 放行防火墙端口

如果网关主机启用了防火墙，放行 `8544/tcp`：

```sh
# 示例：ufw
sudo ufw allow 8544/tcp
```

## 6. 可选：systemd 服务

参考 [examples/xiaodu-gateway.service](../examples/xiaodu-gateway.service)：

```sh
sudo cp examples/xiaodu-gateway.service /etc/systemd/system/
# 修改 WorkingDirectory、User、Environment 为你的实际值
sudo systemctl daemon-reload
sudo systemctl enable --now xiaodu-gateway
```

## 7. 观察日志

```sh
tail -f captures/gateway/du_gateway.log
```

设备重连后应看到：

```text
[DCS] TLS established ...
[DCS-REQ] sid=... bytes=... b'method: POST'
```

## 8. 应用路由器规则

```sh
PROXY_IP=192.0.2.10 \
ROUTER_IP=192.0.2.1 \
DEVICES="192.0.2.76 192.0.2.75" \
LAN_IF=br-lan \
ssh root@192.0.2.1 'sh -s' < scripts/router_rules.sh
```

## 本章检查点

- [ ] 网关启动并监听 `:8544`
- [ ] 路由器规则已应用
- [ ] 日志出现 `[DCS] TLS established`
- [ ] 日志出现 `[DCS-REQ]`（设备 SynchronizeState）

下一章：[07 测试与验证](07-test-and-verify.md)
