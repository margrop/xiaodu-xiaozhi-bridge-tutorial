# 07 测试与验证

## 1. 语音问答

对小度音箱说：

```text
小度小度，今天天气怎么样
```

等待约 5 秒，观察：

- 音箱是否播报 XiaoZhi 回答
- 日志是否出现 `[QUERY]`、`[XIAOZHI] stt=...`、`[TTS] first sentence`

## 2. 音量控制

说：

```text
小度小度，音量调到 70
```

日志应出现：

```text
[INTENT] volume action=... -> SetVolume {'volume': 70}
```

## 3. 延迟观察

日志中会打印耗时：

```text
[XIAOZHI] stt='...' elapsed=...
[TTS] first sentence mp3=... elapsed=...
[TTS] streamed response done chunks=... elapsed=...
```

`elapsed` 从语音查询开始计算。按句流式 TTS 会在首句生成后立即下发。

## 4. 验收清单

- [ ] 音箱能重新连接本地网关（`[DCS] TLS established`）
- [ ] `SynchronizeState` 返回 204（`[DCS-REQ]`）
- [ ] 语音问答有 ASR 文本（`[XIAOZHI] stt=`）
- [ ] 音箱能播放 XiaoZhi 回答
- [ ] 音量指令生效
- [ ] 音量指令后再次语音问答仍正常
- [ ] 播放流畅，无明显卡顿

## 5. 常见日志含义

| 日志 | 含义 |
|---|---|
| `[SNI-PASS] ... sni=xiaodu.baidu.com` | 有 SNI，已透传百度 |
| `[DCS] TLS established` | 无 SNI DCS 连接已终止 TLS |
| `[QUERY] request complete, waiting audio` | 收到语音查询请求 |
| `[QUERY] speech end ...` | VAD 检测语音结束 |
| `[XIAOZHI] stt=...` | XiaoZhi ASR 结果 |
| `[TTS] first sentence ...` | 首句 TTS 开始下发 |
| `[TTS] streamed response done` | 流式响应完成 |
| `[INTENT] volume ...` | 本地音量意图生效 |

## 6. 回归测试

重启网关后，等待设备重连（约数秒），再次测试语音问答。确认：

- 设备自动重连
- `SynchronizeState` 正常
- 语音链路正常

下一章：[08 故障排查](08-troubleshooting.md)
