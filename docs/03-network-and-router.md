# 03 网络与路由器接管

## 1. 识别音箱 IP

在网关主机上：

```sh
ping -c 3 192.0.2.76
arp -n 192.0.2.76
```

也可以在路由器查看 DHCP 租约：

```sh
ssh root@192.0.2.1 'cat /tmp/dhcp.leases'
```

记录音箱 IP（示例 `192.0.2.76`、`192.0.2.75`）。

## 2. 关闭 flow offload

DNAT 到用户态网关前需要关闭 flow offload：

```sh
ssh root@192.0.2.1 '
  uci set firewall.@defaults[0].flow_offloading=0
  uci commit firewall
  /etc/init.d/firewall restart
'
```

## 3. 理解 DNAT/SNAT

- **DNAT**：把 `音箱:443` 的目的地址改为 `网关主机:8544`。
- **SNAT**：把 `音箱 → 网关主机` 的源地址改为路由器地址，保证网关回包经过路由器，避免非对称路由。

规则只匹配来自 LAN 接口的流量，避免影响其他网络。

## 4. 应用规则

在实现仓库目录执行：

```sh
PROXY_IP=192.0.2.10 \
ROUTER_IP=192.0.2.1 \
DEVICES="192.0.2.76 192.0.2.75" \
LAN_IF=br-lan \
ssh root@192.0.2.1 'sh -s' < scripts/router_rules.sh
```

脚本是幂等的：每次先删除注释以 `xiaodu-` 开头的旧规则，再插入新规则。

## 5. 验证规则

```sh
ssh root@192.0.2.1 'nft list chain inet fw4 dstnat | grep xiaodu'
ssh root@192.0.2.1 'nft list chain inet fw4 srcnat | grep xiaodu'
```

应看到类似：

```text
iifname "br-lan" ip saddr 192.0.2.76 tcp dport 443 dnat to 192.0.2.10:8544 comment "xiaodu-dcs-192.0.2.76"
ip saddr 192.0.2.76 ip daddr 192.0.2.10 tcp dport 8544 snat to 192.0.2.1 comment "xiaodu-dcs-snat-192.0.2.76"
```

## 6. 强制音箱重连（可选）

如果音箱已有旧连接，可清理 conntrack：

```sh
ssh root@192.0.2.1 'conntrack -D -s 192.0.2.76 >/dev/null 2>&1'
```

## 本章检查点

- [ ] flow offload 已关闭
- [ ] `dstnat` 与 `srcnat` 中都有 `xiaodu-` 规则
- [ ] 网关主机已准备监听 `:8544`（下一章部署）

下一章：[04 TLS 证书](04-tls-certificate.md)
