# 小度音箱接入本地 DCS 网关与 XiaoZhi 语音桥 — 完整教程

本教程带你从零开始，把局域网里的小度音箱接入本地 DCS 网关，并把语音交互桥接到 [XiaoZhiServer](https://github.com/xinnan-tech/xiaozhi-esp32-server)，实现本地 AI 对话和 XiaoZhi TTS 播报。

配套实现代码：[margrop/xiaodu-xiaozhi-bridge](https://github.com/margrop/xiaodu-xiaozhi-bridge)

## 最终效果

```mermaid
flowchart LR
    Speaker[小度音箱] -->|TLS 443, 无 SNI DCS| Router[路由器 DNAT/SNAT]
    Speaker -->|TLS 443, SNI=xiaodu.baidu.com| Router
    Router --> Gateway[本地 DCS 网关 :8544]
    Router -->|SNI 透传| Baidu[真实百度服务]
    Gateway -->|20ms Opus -> 60ms Opus| XiaoZhi[XiaoZhiServer :8000]
    XiaoZhi -->|TTS Opus| Gateway
    Gateway -->|Speak / 音量指令| Speaker
```

完成后，对小度音箱说：

- 「小度小度，今天天气怎么样」→ 本地 XiaoZhi 回答，音箱播报
- 「小度小度，音量调到 70」→ 本地音量控制生效

## 你需要准备

| 项目 | 要求 |
|---|---|
| 小度音箱 | 使用 RTOS DCS 协议的型号（无 LAN 监听端口，443 长连接） |
| 路由器 | ImmortalWrt / OpenWrt，支持 `nftables`，可 root SSH |
| 网关主机 | Linux/macOS，Python 3.10+，`ffmpeg`（含 `libopus`、`libmp3lame`） |
| XiaoZhiServer | 可访问的 `ws://<host>:8000/xiaozhi/v1/` 服务 |
| TLS 证书 | 可签发 Let's Encrypt 证书的域名（DNS-01 或 HTTP-01） |

## 教程目录

| 章节 | 内容 |
|---|---|
| [01 总览与原理](docs/01-overview.md) | 架构、数据流、核心概念 |
| [02 环境准备](docs/02-prerequisites.md) | 硬件、软件、依赖检查 |
| [03 网络与路由器接管](docs/03-network-and-router.md) | 识别音箱、关闭 offload、DNAT/SNAT |
| [04 TLS 证书](docs/04-tls-certificate.md) | 签发 Let's Encrypt 证书并部署 |
| [05 部署 XiaoZhiServer](docs/05-xiaozhi-server.md) | WebSocket 服务与语音链路准备 |
| [06 部署本地 DCS 网关](docs/06-gateway-deploy.md) | 克隆代码、配置环境变量、启动服务 |
| [07 测试与验证](docs/07-test-and-verify.md) | 语音测试、日志检查、验收清单 |
| [08 故障排查](docs/08-troubleshooting.md) | 常见问题与诊断命令 |
| [09 协议附录](docs/09-protocol-appendix.md) | RTOS DCS 帧格式与音频格式 |
| [10 FAQ 与安全](docs/10-faq.md) | 常见问题、安全与隐私说明 |

## 快速开始

```sh
# 1. 克隆配套实现
git clone https://github.com/margrop/xiaodu-xiaozhi-bridge.git
cd xiaodu-xiaozhi-bridge

# 2. 安装依赖
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt

# 3. 放置 Let's Encrypt 证书
#    certs/fullchain.pem 与 certs/privkey.pem

# 4. 配置 XiaoZhiServer 地址
export XIAOZHI_HOST=192.0.2.10
export XIAOZHI_PORT=8000

# 5. 启动本地网关
.venv/bin/python scripts/du_gateway.py

# 6. 另一终端：在路由器应用 DNAT/SNAT 规则
PROXY_IP=192.0.2.10 \
ROUTER_IP=192.0.2.1 \
DEVICES="192.0.2.76 192.0.2.75" \
LAN_IF=br-lan \
ssh root@192.0.2.1 'sh -s' < scripts/router_rules.sh
```

示例 IP 使用 RFC 5737 TEST-NET-1，请替换为你的实际地址。

## 仓库结构

```text
.
├── README.md
├── LICENSE
├── docs/
│   ├── 01-overview.md
│   ├── 02-prerequisites.md
│   ├── 03-network-and-router.md
│   ├── 04-tls-certificate.md
│   ├── 05-xiaozhi-server.md
│   ├── 06-gateway-deploy.md
│   ├── 07-test-and-verify.md
│   ├── 08-troubleshooting.md
│   ├── 09-protocol-appendix.md
│   └── 10-faq.md
└── examples/
    ├── .env.example
    ├── router_rules.sh
    └── xiaodu-gateway.service
```

## 相关项目

- 实现代码：[xiaodu-xiaozhi-bridge](https://github.com/margrop/xiaodu-xiaozhi-bridge)
- 语音服务：[xiaozhi-esp32-server](https://github.com/xinnan-tech/xiaozhi-esp32-server)

## 许可

MIT，见 [LICENSE](LICENSE)。
