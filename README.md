# GCP Always Free + Google AI Pro 每月 $10 赠金：自建个人独享 VLESS-Reality 节点完整指南

> 基于 Google Cloud **Always Free（永久免费额度）** + **Google AI Pro 会员每月 $10 Google Cloud 开发者赠金**，从零搭建个人独享、长期实付 `$0` 的美国俄勒冈（`us-west1`）`VLESS-Reality` 节点，并附带 `Standard` 标准网络层 200 GiB/月免费额度避坑、新版 `3x-ui` 502 修复、本地 `FlClash` YAML 模板，以及美西 vs 东京实测对比。

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Platform: GCP](https://img.shields.io/badge/Cloud-Google%20Cloud%20Always%20Free-blue.svg)](#1-方案原理与成本账目)
[![Client: FlClash / Mihomo](https://img.shields.io/badge/Client-FlClash%20%2F%20Mihomo-orange.svg)](#7-本地-yaml-导入-flclash绝不用第三方订阅转换)

> **免责与合规声明**  
> 本仓库仅用于云计算网络配置、Linux 运维与自建私有代理学习研究，所有示例 IP、UUID、密钥均为虚构占位值（符合 RFC 5737）。请严格遵守所在地区法律法规及 Google Cloud 服务条款，**仅限个人合规自用**，切勿公开分享节点或用于 BT/PT 及任何滥用行为。

---

## 目录

- [1. 方案原理与成本账目](#1-方案原理与成本账目)
- [2. 开通 GCP 结算账号与领取每月 $10 赠金](#2-开通-gcp-结算账号与领取每月-10-赠金)
- [3. 创建 e2-micro 免费机（5 大核心避坑）](#3-创建-e2-micro-免费机5-大核心避坑)
- [4. 配置 VPC 防火墙规则 `allow-3xui`](#4-配置-vpc-防火墙规则-allow-3xui)
- [5. 网页 SSH 安装 3x-ui 与 502 排错](#5-网页-ssh-安装-3x-ui-与-502-排错)
- [6. 配置 VLESS-Reality 入站与 180 GB 安全限流](#6-配置-vless-reality-入站与-180-gb-安全限流)
- [7. 本地 YAML 导入 FlClash（绝不用第三方订阅转换）](#7-本地-yaml-导入-flclash绝不用第三方订阅转换)
- [8. 实测对比：美国俄勒冈 vs 日本东京](#8-实测对比美国俄勒冈-vs-日本东京)
- [9. 上线后安全加固与核账清单](#9-上线后安全加固与核账清单)

---

## 1. 方案原理与成本账目

| 费用项目 | GCP 官方免费额度 / 定价规则 | 长期月度实付 |
| --- | --- | --- |
| 虚拟机算力（`e2-micro`） | 美国免费 3 区（`us-west1` / `us-central1` / `us-east1`）永久免费 | **$0** |
| 系统硬盘 | `30 GB` 标准永久性磁盘（Standard persistent disk）永久免费 | **$0** |
| 出站网络流量 | 切换至 **`Standard`（标准）网络层**，按区域每月独立免费 **200 GiB**（入站免费） | **200 GiB 内 $0** |
| 外部 IPv4 地址 | 约 `$0.005/小时`（约 `$3.65/月`） | **由每月 `$10` 赠金全额抵扣** |
| 新户 90 天试用金 | 新开结算账号获赠 `$300`（90 天有效，到期不自动扣卡） | **前 90 天零扣卡风险** |

> 抵扣顺序为**先过期先扣**：前 90 天优先消耗 `$300` 试用金；确认留用并手动升级后，每月自动抵扣 `$10` 开发者赠金（每笔有效期 12 个月）。

---

## 2. 开通 GCP 结算账号与领取每月 $10 赠金

1. **开通结算账号与绑卡验证**
   - 使用已订阅 Google AI Pro 的 Google 账号进入 Google Cloud 结算控制台，绑定支持境外线上无卡支付的 Visa / Mastercard 借记卡或信用卡。
   - 绑卡时可能弹出小额临时预授权提示（例如日区账号显示 `¥3,800` 日元），这是临时验证而非实际扣款，通常数个工作日内自动退回。
   - **切勿点击蓝色的 `Upgrade（升级）` 按钮**，保持 90 天免费试用状态即可确保不会自动扣卡。
   - 若控制台提示限期开启两步验证（2FA），请立即绑定手机号或身份验证器。
2. **领取每月 $10 开发者赠金**
   - 打开 **Google Developer Program** 福利页，找到每月 `$10` 的生成式 AI / Cloud 开发者赠金。
   - 选择刚创建的结算账号，**务必勾选“始终使用此结算账号（Always use this billing account）”** 并应用。
   - 切回 **Billing → Credits**，确认试用金与每月 `$10` 赠金均显示 **100% 可用**。
3. **立即设置预算告警（防超额必做）**
   - 进入 **Billing → Budgets & caps（预算与上限）→ 创建预算**。
   - 选择 **仅发送提醒（适用于所有服务）**，勾选扣除赠金/抵扣后的净额统计，金额填入等值 `$1`（如 `1 USD` 或 `150 JPY`），保留 50% / 90% / 100% 邮件提醒。

---

## 3. 创建 e2-micro 免费机（5 大核心避坑）

进入 **Compute Engine → VM instances → 创建实例**，严格按以下 4 条铁律 + 第 5 个网络坑配置：

![美国免费机 4 个铁律](assets/card_us_4rules.png)

| 配置区块 | 必须选择的数值 | 避坑重点 |
| --- | --- | --- |
| 区域（Region） | **`us-west1`（俄勒冈）** | 免费 3 区中离亚洲最近；长期 0 元切勿选亚洲机房 |
| 机器配置 | 通用 → E2 → **`e2-micro`** | 默认是 `e2-medium`（收费）；改完右侧估算器不预扣免费额度属正常现象 |
| 启动磁盘 | Debian / Ubuntu LTS + **`30 GB` 标准永久性磁盘** | 切勿选 Windows，切勿留默认的“平衡永久性磁盘（Balanced）” |
| 数据保护与监控 | **不备份**；取消勾选 **Ops Agent** | 避免快照与日志监控产生额外费用 |
| 网络服务层级 | **`Standard`（标准层）** | **最关键避坑项**：默认 `Premium` 仅 1 GB 免费且回大陆极贵 |
| 防火墙 | 勾选允许 HTTP 与 HTTPS | 放行基础 80 / 443 端口 |

![网络服务层级避坑对比](assets/card_standard_tier.png)

---

## 4. 配置 VPC 防火墙规则 `allow-3xui`

进入 **VPC 网络 → 防火墙 → 创建防火墙规则**，按表填写（目标选“网络中的所有实例”，后续新开机器自动生效）：

![VPC 防火墙规则 allow-3xui](assets/card_firewall_rule.png)

---

## 5. 网页 SSH 安装 3x-ui 与 502 排错

在虚拟机列表右侧点击 **SSH** 进入网页终端。

> **避坑提醒**：请分两次粘贴执行，切勿合并粘贴，否则 `sudo -i` 切 `root` 时会吞掉第二行命令。

**第一步：切换 root**

```bash
sudo -i
```

**第二步：运行官方一键安装脚本（[MHSanaei/3x-ui](https://github.com/MHSanaei/3x-ui)）**

```bash
apt update && apt install -y curl && bash <(curl -Ls https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh)
```

安装交互依次选择：
1. 数据库选择：回车选默认 **`1) SQLite`**
2. 自定义面板端口：输入 `y`，填入 **`20530`**（或任意你喜欢的非标准高位端口）
3. SSL 证书设置：输入 **`4`** 跳过面板 SSL（不影响后续 VLESS-Reality 节点加密）
4. 是否仅绑定 `127.0.0.1`：输入 **`n`**

安装完成后立刻保存终端打印的面板地址、随机根路径与账密。

### 常见踩坑：打开面板报 `502` 或 `x-ui.service not found`

新版 `3x-ui` 在部分 Debian 版本上偶尔未自动注册 systemd 服务，直接运行本仓库脚本 [scripts/fix-3xui-systemd.sh](scripts/fix-3xui-systemd.sh) 或执行下面一行命令即可 5 秒拉起：

```bash
sudo cp -f /usr/local/x-ui/x-ui.service.debian /etc/systemd/system/x-ui.service \
  && sudo cp -f /usr/local/x-ui/x-ui.sh /usr/bin/x-ui \
  && sudo chmod +x /usr/bin/x-ui \
  && sudo systemctl daemon-reload \
  && sudo systemctl enable --now x-ui \
  && sleep 2 \
  && sudo systemctl is-active x-ui \
  && sudo ss -tulpn | grep 20530
```

如需重设面板账密：

```bash
sudo /usr/local/x-ui/x-ui setting -username <YOUR_NEW_USER> -password <YOUR_STRONG_PASS> && sudo systemctl restart x-ui
```

---

## 6. 配置 VLESS-Reality 入站与 180 GB 安全限流

1. 登录 `3x-ui` 面板，先在左侧 **面板设置** 中修改默认账密与自定义 8–12 位 URL 根路径。
2. 进入 **入站列表 → 添加入站**：
   - **基础配置**：备注 `GCP-US`、协议 `vless`、端口 `443`、**总流量 `180` GB**（留出 20 GB 缓冲当硬闸门）、流量重置选 **每月**。
   - **协议**：保持默认 `none`（不要点额外生成）。
   - **传输**：保持默认 `TCP` / `RAW`。
   - **安全**：选 **`Reality`**，`uTLS` 选 **`chrome`**；目标手输 `www.microsoft.com:443`，SNI 手输 `www.microsoft.com`；点 **获取新证书** 自动生成公钥/私钥后点击创建。

![3x-ui 添加入站基础配置](assets/fig7_inbound.png)

3. **新版 3x-ui 必做：绑定客户端**  
   进入左侧 **客户端管理** → 新建客户端并勾选关联 `GCP-US` 入站 → 回到入站列表导出 `vless://` 链接。

### 可选：测延迟与 IP 纯净度体检

在本地终端测试 443 端口连通性（Windows PowerShell）：

```powershell
ping <YOUR_SERVER_IP>
Test-NetConnection <YOUR_SERVER_IP> -Port 443
```

在服务器 SSH 终端运行开源 IP 质量体检脚本（[xykt/IPQuality](https://github.com/xykt/IPQuality)）：

```bash
bash <(curl -Ls https://IP.Check.Place) -4 -y
```

> 若抽到高风险 IP，可在 GCP 控制台对虚拟机执行一次停止再启动，即可免费更换临时外部 IP 重测；抽到优质低风控原生 IP 后切勿随意关机。

---

## 7. 本地 YAML 导入 FlClash（绝不用第三方订阅转换）

**最安全的方式**：直接使用本仓库提供的本地模板 [templates/flclash-vless-reality.yaml](templates/flclash-vless-reality.yaml)，填入你的服务器 IP 与导出的 3 个字段后，在 FlClash 中选择 **从文件导入**，全程不经过任何第三方订阅转换网站。

只需认准导出链接里的 `@` 和 `&` 两个符号即可提取 3 个字段：

![vless 链接拆解示意图](assets/card_vless_demo.png)

> **关键排坑字段**：新版 Xray-core / Reality 模板里务必保留 `support-x25519mlkem768: true`，且 `public-key` 建议直接从 3x-ui 面板 **入站编辑 → 安全 → 公钥** 框复制 43 位纯文本并用双引号包裹。

导入后在 FlClash 代理页测速，看到绿色延迟即大功告成：

![FlClash 测速连通示例](assets/fig9_flclash_216ms.png)

---

## 8. 实测对比：美国俄勒冈 vs 日本东京

利用 90 天 `$300` 试用金，我们在同一网络环境下对比了美国俄勒冈（`us-west1`）与日本东京（`asia-northeast1`，Standard 层，10 GB 标准盘）：

![美国俄勒冈 vs 日本东京实测对比](assets/card_jp_vs_us.png)

- **结论**：别盲信“地理位置近就一定快”。`Standard` 标准层的东京机在部分运营商宽带下会绕道美国，实际延迟反而高于俄勒冈；但东京 IP 纯净度与 AI 服务解锁极佳，适合在 90 天试用期内留作纯净备用节点，日常主力仍推荐美国俄勒冈长期 0 元使用。

---

## 9. 上线后安全加固与核账清单

![主力配置分工与最后 3 个关键检查点](assets/card_summary_3tips.png)

完整可勾选核对清单见：[SECURITY_AND_BILLING_CHECKLIST.md](SECURITY_AND_BILLING_CHECKLIST.md)。

1. **开机 48 小时后核账**：进入 **Billing → Reports**，核对扣除赠金后的净实付严格为 `0`。
2. **平时关闭 `20530` 管理端口**：节点稳定后从防火墙 `allow-3xui` 移除 `20530`，只保留 `TCP/UDP 443`，需要进面板时再临时放行。
3. **试用期第 85 天前决策**：确定长期留用再手动点 `Upgrade`；若未来退订 Google AI Pro，**务必同步删除虚拟机实例**，防止停止发放 `$10` 赠金后产生 IPv4 扣费。
