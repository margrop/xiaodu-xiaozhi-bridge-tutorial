# 05 部署 XiaoZhiServer

## 1. 作用

XiaoZhiServer 提供：

- WebSocket 语音会话接口：`/xiaozhi/v1/`
- ASR：语音转文字
- LLM：对话生成
- TTS：文字转语音（Opus 帧）

本项目通过 `scripts/xiaozhi_bridge.py` 以 **manual 模式**发送语音：

```text
listen start (mode=manual) → Opus packets → listen stop
```

## 2. 部署方式

可使用上游项目 [xiaozhi-esp32-server](https://github.com/xinnan-tech/xiaozhi-esp32-server) 的 Docker 部署或源码部署。确保：

- 服务监听 `8000`
- WebSocket 路径为 `/xiaozhi/v1/`
- ASR、LLM、TTS 已配置并可正常工作

## 3. 验证端口

在网关主机上：

```sh
nc -vz 192.0.2.10 8000
```

## 4. 配置网关连接

网关默认连接 `127.0.0.1:8000`。如果 XiaoZhiServer 在其他主机：

```sh
export XIAOZHI_HOST=192.0.2.10
export XIAOZHI_PORT=8000
export XIAOZHI_DEVICE_ID=xiaodu-speaker
```

`XIAOZHI_DEVICE_ID` 只是传给 XiaoZhiServer 的会话标识，可使用任意字符串。

## 5. 音频链路说明

- 网关把设备 20ms Opus 包转为 16kHz/60ms Opus。
- XiaoZhiServer 返回 TTS Opus 包。
- 网关把 TTS Opus 转为 16kHz/64kbps MP3，并加入 `volume=2.5` 增益。

## 6. 独立测试 XiaoZhiServer（可选）

如果网关已启动，可先用日志确认连接；也可以使用项目中的 `xiaozhi_bridge.py` 写一个简单测试脚本：

```python
import asyncio
from scripts.xiaozhi_bridge import XiaoZhiClient

async def main():
    client = XiaoZhiClient("xiaodu-speaker", host="192.0.2.10", port=8000)
    result = await client.query_text("你好", timeout=30)
    print(result["stt"], result["text"], len(result["packets"]))

asyncio.run(main())
```

## 本章检查点

- [ ] XiaoZhiServer `:8000` 可连通
- [ ] `/xiaozhi/v1/` WebSocket 可建立
- [ ] ASR/LLM/TTS 在 XiaoZhiServer 侧配置完成

下一章：[06 部署本地 DCS 网关](06-gateway-deploy.md)
