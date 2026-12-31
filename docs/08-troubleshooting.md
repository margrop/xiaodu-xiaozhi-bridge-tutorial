# 08 故障排查

## 1. 快速诊断命令

```sh
# 网关是否监听
lsof -nP -iTCP:8544 -sTCP:LISTEN

# 路由器规则
ssh root@192.0.2.1 'nft list chain inet fw4 dstnat | grep xiaodu'
ssh root@192.0.2.1 'nft list chain inet fw4 srcnat | grep xiaodu'

# 设备连接
ssh root@192.0.2.1 'conntrack -L | grep 192.0.2.76 | head'

# 网关日志
tail -f captures/gateway/du_gateway.log
```

## 2. 常见问题

### 2.1 网关没有收到设备连接

**现象**：日志没有 `[DCS] TLS established`。

**排查**：

1. 确认路由器 DNAT/SNAT 规则存在。
2. 确认 flow offload 已关闭。
3. 清理 conntrack 强制设备重连。
4. 确认网关主机防火墙放行 8544。

### 2.2 TLS 握手失败

**现象**：`[TLS-ERR]` 或设备握手后立即断开。

**原因**：

- 证书不是 Let's Encrypt 或证书链不完整。
- 服务端 SSLContext 兼容性不足。

**处理**：

- 确认 `certs/fullchain.pem` 是完整链。
- 代码已设置 `set_ciphers('DEFAULT:@SECLEVEL=0')`，不要移除。

### 2.3 设备不播放回答

**现象**：日志有 `[XIAOZHI] stt=` 和 `[TTS]`，但音箱无声。

**排查**：

1. 检查 `[TTS]` 日志是否显示 MP3 已生成。
2. 确认 `type 0xfa` 长度字段为 `content_len + 8`。
3. 确认已发送 `0xfb` ASR 结果、`0xf9`、`0xcf` 结束帧。
4. 检查 `captures/gateway/tts_last.mp3` 是否可播放。

### 2.4 XiaoZhi 返回空响应

**现象**：`[XIAOZHI] empty response`。

**处理**：

- 检查 XiaoZhiServer 的 ASR/LLM/TTS 配置。
- 检查 `XIAOZHI_HOST` / `XIAOZHI_PORT`。
- 网关会自动重试一次。

### 2.5 音量指令后设备卡住

**现象**：音量改变后，下一次语音查询没有播报。

**原因**：意图响应只有 directive，没有结束会话。

**处理**：确认代码在音量意图响应中附带 0.25s 静音 Speak 音频和结束帧。

### 2.6 延迟高

**原因**：

- VAD 等待语音结束过长
- 等待完整 LLM/TTS 后才下发音频

**处理**：

- 确认 VAD 检查间隔 0.15s、静音阈值 0.4s。
- 确认按句流式 TTS 生效（日志有 `[TTS] first sentence`）。

### 2.7 播放卡顿

**原因**：分片过细导致每片独立 MP3 编码产生间隙。

**处理**：使用按句流式，不要按固定 Opus 包数分片。

### 2.8 ffmpeg 转码失败

**现象**：日志 `ffmpeg transcode err` 或 `ffmpeg mp3 err`。

**处理**：

```sh
ffmpeg -encoders | grep -E "libopus|libmp3lame"
```

确保 ffmpeg 编译了 `libopus` 和 `libmp3lame`。

### 2.9 路由器重启后失效

重新应用规则：

```sh
PROXY_IP=192.0.2.10 \
ROUTER_IP=192.0.2.1 \
DEVICES="192.0.2.76 192.0.2.75" \
LAN_IF=br-lan \
ssh root@192.0.2.1 'sh -s' < scripts/router_rules.sh
```

下一章：[09 协议附录](09-protocol-appendix.md)
