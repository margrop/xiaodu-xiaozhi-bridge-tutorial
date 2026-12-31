# 04 TLS 证书

## 1. 为什么需要 Let's Encrypt 证书

小度音箱会校验 DCS 主连接的 TLS 证书。实测设备信任 ISRG Root X1（Let's Encrypt），但不信任自签证书和部分商业 DV 中间证书链。

DCS 主连接没有 SNI，因此证书域名不需要与设备请求的 SNI 匹配；只需要是一张设备信任链上的有效证书。

## 2. 使用 acme.sh 签发

安装 acme.sh：

```sh
curl https://get.acme.sh | sh -s email=you@example.com
```

### 方式 A：Cloudflare DNS-01

```sh
export CF_Token="<your-cloudflare-api-token>"
~/.acme.sh/acme.sh --issue --dns dns_cf -d example.com
```

### 方式 B：HTTP-01

如果域名已解析到你的公网地址且 80 端口可访问：

```sh
~/.acme.sh/acme.sh --issue -d example.com --webroot /path/to/webroot
```

## 3. 部署证书到网关

```sh
cd xiaodu-xiaozhi-bridge
mkdir -p certs

~/.acme.sh/acme.sh --install-cert -d example.com \
  --fullchain-file "$PWD/certs/fullchain.pem" \
  --key-file "$PWD/certs/privkey.pem"
```

网关默认读取：

```text
certs/fullchain.pem
certs/privkey.pem
```

也可以用环境变量指定：

```sh
export TLS_CERT=/path/to/fullchain.pem
export TLS_KEY=/path/to/privkey.pem
```

## 4. 验证证书

```sh
openssl x509 -in certs/fullchain.pem -noout -subject -issuer -dates
openssl rsa -in certs/privkey.pem -check -noout
```

确认：

- 证书未过期
- 签发者是 Let's Encrypt
- 私钥与证书匹配

## 5. 自动续期

acme.sh 默认会自动续期并重新安装到 `--install-cert` 指定的路径。续期后重启网关即可：

```sh
# 若用 systemd
sudo systemctl restart xiaodu-gateway
```

## 常见问题

| 现象 | 原因 | 处理 |
|---|---|---|
| 设备握手后立即断开 | 证书不被设备信任 | 确认使用 Let's Encrypt 证书 |
| 网关启动报证书文件不存在 | 路径不对 | 检查 `TLS_CERT` / `TLS_KEY` 或 `certs/` |
| 证书过期 | 未续期 | 检查 acme.sh cron 与续期日志 |

下一章：[05 部署 XiaoZhiServer](05-xiaozhi-server.md)
