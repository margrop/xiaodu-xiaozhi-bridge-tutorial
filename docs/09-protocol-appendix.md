# 09 协议附录

本章是 RTOS DCS 协议速查，完整实现见 [xiaodu-xiaozhi-bridge](https://github.com/margrop/xiaodu-xiaozhi-bridge)。

## 1. DCS 自定义帧

```text
magic(1B) | sid(4B) | seq(2B BE) | type(1B) | length(2B BE) | payload(length)
```

- 设备 → 服务器：`magic = 0xae`
- 服务器 → 设备：`magic = 0xea`

## 2. 设备请求类型

| type | 含义 |
|---|---|
| `0x00` | ping/keepalive，回 `0xff` |
| `0x02` | 日志/遥测，回 `0xfd` |
| `0x80` | 日志/遥测，回 `0x81` |
| `0x8a` | HTTP 风格 DCS 请求（SynchronizeState），回 `0x7f` + `0x7c` |
| `0x03` | 语音查询请求 JSON（ListenStarted），末片 seq=0xfffa |
| `0x10` | 语音查询附属数据（可忽略） |
| `0x04` | 音频帧：8B 头 `00 00 00 a0 00 00 00 a0` + 160B Opus packet |
| `0x12` | 空控制帧 |

## 3. 服务器响应类型

| type | 含义 |
|---|---|
| `0x7f` | HTTP 响应文本 |
| `0x7c` | HTTP 响应结束 |
| `0xf4` | 查询响应开始 |
| `0xf3` | VAD/gather 配置 |
| `0xfa` | DCS 响应消息（Speak 等） |
| `0xfb` | ASR 结果 JSON |
| `0xf9` | 结束 |
| `0xcf` | 会话关闭 |
| `0xff` | ping 应答 |
| `0xfd` | `0x02` 应答 |
| `0x81` | `0x80` 应答 |

## 4. `0xfa` 消息

```text
[4B LE declared_len][8B "dcs\0\0\0\0\0"][content]
```

- `declared_len = len(content) + 8`
- 单帧 seq=65535；分片 seq=1..N，末片 65533/65534。

## 5. Speak 响应

metadata part：

```json
{"directive":{"header":{"name":"Speak","namespace":"ai.dueros.device_interface.voice_output","messageId":"...","dialogRequestId":"..."},"payload":{"format":"AUDIO_MPEG","url":"cid:<cid>","token":"..."}}}
```

音频 part：

```text
name="audio"
Content-Type: application/octet-stream
Progress: charOffset=<n>&msOffset=0
Content-ID: <cid>
tts-version: v2

<MP3 frames>
```

结束 part：`audio_end`、`empty`，最终 boundary。

## 6. 音频格式

- 设备上传：Opus，48kHz mono，20ms，160B 包，TOC `0xbc`
- XiaoZhi 输入：16kHz，60ms Opus
- 下行 TTS：16kHz，64kbps MP3，`volume=2.5`

## 7. 本地音量意图

`speaker_controller` directive：

- `SetVolume`：`{"volume": 70}`
- `AdjustVolume`：`{"volume": 10}` 或 `-10`
- `SetMute`：`{"mute": true/false}`

发送后附带 0.25s 静音 Speak 音频。

下一章：[10 FAQ 与安全](10-faq.md)
