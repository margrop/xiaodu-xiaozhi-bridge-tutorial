# 01 总览与原理

## 1. 为什么要本地网关

小度音箱在局域网中没有监听端口，语音交互通过一条到百度云端的 TLS 长连接完成。要把它接入本地 XiaoZhiServer，需要：

1. 在路由器上把音箱的 TCP 443 流量重定向到本地网关主机。
2. 本地网关区分两类 TLS 连接：
   - **有 SNI** 的连接（如 `xiaodu.baidu.com`、`ota.baidu.com`）：原样透传到真实百度，保证云端 API/OTA 正常。
   - **无 SNI** 的连接：这是 DCS 主连接，使用本地 Let's Encrypt 证书终止 TLS。
3. 在 DCS 连接上解析 RTOS 自定义二进制帧，把语音查询转给 XiaoZhiServer。
4. 把 XiaoZhi 的 TTS 音频封装成 DCS `Speak` 响应下发，由音箱播放。

## 2. 组件

| 组件 | 作用 |
|---|---|
| 路由器 DNAT/SNAT | 把音箱 443 流量送到网关主机，并保证回程对称 |
| `scripts/du_gateway.py` | SNI 分流、TLS 终止、DCS 帧解析、语音转码、TTS 下发 |
| `scripts/xiaozhi_bridge.py` | 连接 XiaoZhiServer WebSocket，处理 Ogg/Opus/MP3 转码 |
| `scripts/du_intents.py` | 解析本地音量/静音意图 |
| `scripts/router_rules.sh` | 幂等应用 nftables DNAT/SNAT 规则 |
| XiaoZhiServer | ASR、LLM、TTS 语音服务 |

## 3. 数据流

### 3.1 语音输入

```mermaid
sequenceDiagram
    participant S as 小度音箱
    participant G as 本地 DCS 网关
    participant X as XiaoZhiServer
    S->>G: TLS 443 (无 SNI) DCS 长连接
    S->>G: type 0x03 语音查询请求
    S->>G: type 0x04 音频帧 (20ms Opus, 160B)
    G->>G: 能量 VAD 检测语音结束
    G->>G: 20ms Opus -> Ogg -> 60ms Opus
    G->>X: WebSocket listen start / Opus packets / stop
    X-->>G: STT 文本 + 句子级 TTS Opus
```

### 3.2 语音输出

```mermaid
sequenceDiagram
    participant G as 本地 DCS 网关
    participant X as XiaoZhiServer
    participant S as 小度音箱
    X-->>G: STT 文本
    G->>S: type 0xfb ASR 结果
    X-->>G: 句子级 TTS Opus
    G->>G: Opus -> MP3 (volume=2.5)
    G->>S: type 0xfa HTTP 200 + metadata (Speak)
    G->>S: type 0xfa audio multipart parts
    G->>S: audio_end / empty
    G->>S: type 0xf9 / 0xcf 结束会话
```

## 4. 关键概念

- **SNI**：TLS ClientHello 中的服务器名称。设备访问百度 API 时会带 SNI；DCS 主连接不带 SNI。
- **DCS**：DuerOS Conversational Service，设备与云端交互的协议。
- **RTOS DCS 帧**：本项目设备使用自定义二进制帧，不是标准 HTTP/2。
- **Opus 20ms/60ms**：设备上传 20ms 帧；XiaoZhiServer 需要 60ms 帧，需转码。
- **VAD**：语音活动检测。设备查询期间持续上传音频（含静音），网关用能量阈值判断语音结束。
- **DNAT/SNAT**：DNAT 把目的地址改为网关主机；SNAT 把源地址改为路由器，保证回程经过路由器。

## 5. 设计约束

- 设备信任 Let's Encrypt（ISRG Root X1），不信任自签证书。
- 设备 TLS ClientHello 较老，服务端需要 `SSLContext.set_ciphers('DEFAULT:@SECLEVEL=0')`。
- 语音查询结束帧、`0xfb` ASR 结果和 `0xf9/0xcf` 结束帧缺一不可。
- 本地音量/静音意图需要附带静音 Speak 音频，否则设备可能停留在查询状态。

下一章：[02 环境准备](02-prerequisites.md)
