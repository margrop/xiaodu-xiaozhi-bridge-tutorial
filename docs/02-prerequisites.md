# 02 环境准备

## 1. 硬件与网络

准备以下设备：

- 小度音箱（RTOS DCS 型号）
- ImmortalWrt / OpenWrt 路由器
- 运行本地网关的主机（Linux 或 macOS）
- 运行 XiaoZhiServer 的主机（可与网关同机）

示例拓扑：

```text
音箱 192.0.2.76 ──┐
音箱 192.0.2.75 ──┼── 路由器 192.0.2.1 ── 网关/XiaoZhi 主机 192.0.2.10
                   │
```

示例 IP 使用 RFC 5737 TEST-NET-1，请替换为实际地址。

## 2. 检查网关主机

```sh
python3 --version        # 需要 3.10+
ffmpeg -version          # 需要 ffmpeg
ffmpeg -encoders | grep -E "libopus|libmp3lame"
```

应能看到 `libopus` 与 `libmp3lame`。

## 3. 克隆实现代码

```sh
git clone https://github.com/margrop/xiaodu-xiaozhi-bridge.git
cd xiaodu-xiaozhi-bridge

python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
```

## 4. 检查路由器

```sh
ssh root@192.0.2.1 'uname -a; which nft; nft list chains | head'
```

需要：

- root SSH 可登录
- `nft` 可用
- 防火墙使用 `inet fw4` 链

## 5. 检查 XiaoZhiServer

确认 XiaoZhiServer 可访问：

```sh
# 在网关主机上
nc -vz 192.0.2.10 8000
```

XiaoZhiServer WebSocket 地址形如：

```text
ws://192.0.2.10:8000/xiaozhi/v1/
```

## 6. 准备 TLS 证书域名

准备一个你可以管理 DNS 的域名，例如 `example.com`。第 04 章会签发 Let's Encrypt 证书。

## 7. 检查音箱在线

```sh
ping -c 3 192.0.2.76
arp -n 192.0.2.76
```

## 本章检查点

- [ ] 网关主机有 Python 3.10+ 与 `ffmpeg`
- [ ] 已克隆 `xiaodu-xiaozhi-bridge` 并安装 `websockets`
- [ ] 路由器可 root SSH，`nft` 可用
- [ ] XiaoZhiServer 端口可连通
- [ ] 音箱在线，IP 已确认

下一章：[03 网络与路由器接管](03-network-and-router.md)
