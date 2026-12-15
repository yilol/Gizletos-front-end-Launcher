# Gizlet SwitOS 风格前端（R36S）一键安装包

版本：v1.0.1 / 2026-12-15
适用：Gizlet OS、R36S（aarch64）、已经能通过 SSH 取得 root 的机器
内容：`gizlet-launcher`、`install.sh`、`restore.sh`、`SHA256SUMS`

## 更新内容

### v1.0.1（2026-12-15）

- 修复 SwitOS 主页底栏“电源”按钮第一次按 A 没有反应、要按一下“设置”才弹出电源菜单的问题。
- 电源菜单现在直接绘制在 SwitOS 主页上层，并优先接收方向键、A、B。

### v1.0（2026-12-14）

- 首个可分发包：3 列大卡片主页、6 个 78px 底栏按钮、大号电池表、主题/壁纸/头像/锁屏/充电效果。

## 这个包是什么

把 Gizlet OS 原生 Launcher 替换为 SwitOS 风格前端：3 列大卡片主页、6 个 78px 底栏按钮、大号电池表（≥50% 绿 / 20–49% 黄 / <20% 红，充电时流动高光 + 呼吸闪电），并保留原 Gizlet 的主题、壁纸、头像、锁屏、充电效果等页面。

它不是 `.gzl` 应用。Gizlet Store 的应用以非 root 运行，无法替换开机 Launcher；接管前端必须写入系统启动目录并重启 `gizlet-session.service`，所以需要 root。

## 分发给别人：三种方式

### 方式 A：整卡镜像（最适合普通用户，推荐）

把新前端直接烘进 Gizlet OS 镜像，别人下载后刷到 TF 卡即可，开机就是 SwitOS 前端，不需要 SSH、不需要 root。

- 适合发到 E 盘、GitHub Release、网盘。
- 用户只需用 balenaEtcher / Rufus 刷 `.img.gz`。
- 缺点：每次改前端都要重新出整卡镜像，包体大。

### 方式 B：root 一键脚本包（适合已有 Gizlet OS 的玩家）

就是本目录的 zip。别人解压后执行 `install.sh`，脚本自动备份、替换、重启前端；不满意可执行 `restore.sh` 回滚。

- 优点：包小、升级快、可回滚。
- 缺点：用户必须能 SSH 登录 root，并在系统更新后重新安装（官方 OTA 会覆盖 Launcher）。

### 方式 C：签名 OTA 升级包（只适合你自己的设备群）

Gizlet OS 的系统更新要求包由设备 `/usr/lib/gizlet/launcher/allowed_signers` 中已信任的密钥签名。除非别人的机器预先写入了你的公钥，否则官方系统会拒绝安装。公开分发不推荐这条路。

## 别人怎么装（方式 B）

### 1. 打开 SSH

Gizlet OS：设置 → 远程连接（Remote Connection）→ 打开 SSH。记下机器 IP，例如 `192.168.1.110`，root 密码用该机器自己的密码。

### 2. 把包传到机器

电脑上执行（把 IP 和目录换成实际值）：

```sh
scp -r Gizlet-SwitOS前端-v1.0.1-20261215-0030 root@192.168.1.110:/tmp/
ssh root@192.168.1.110
```

也可以把解压后的目录拷到 TF 卡，再从机器上的文件管理器或恢复终端放到 `/tmp`。

### 3. 执行安装

```sh
cd /tmp/Gizlet-SwitOS前端-v1.0.1-20261215-0030
sh install.sh
```

脚本会：

1. 停止 `gizlet-session.service` 和音量键服务；
2. 把当前 `bin/gizlet-launcher` 备份为 `gizlet-launcher.bak-年月日-时分秒`；
3. 原子替换为新前端并 `sync`；
4. 重启前端服务，失败时自动回滚。

安装成功后屏幕会回到主页，底部 6 个按钮、3 列大卡片、右上大号电池表。

### 4. 回滚

```sh
cd /tmp/Gizlet-SwitOS前端-v1.0.1-20261215-0030
sh restore.sh
```

脚本会找最新的 `gizlet-launcher.bak-*` 并恢复。

## 注意事项

- 只支持 aarch64 的 R36S；其他机型不要刷。
- 前端替换的是当前 OTA 目录里的 `bin/gizlet-launcher`。Gizlet OS 做系统 OTA 后会生成新目录，旧目录里的修改不会自动带过去；更新系统后需要重新执行 `install.sh`。
- 如果机器启用了只读根分区或签名校验，写入会失败；这种机器只能用整卡镜像方式。
- 安装脚本不会改 `bin/cli`，原生 `gizlet` 命令、应用安装、服务管理保持原样。
- 分发时建议连同 `SHA256SUMS` 一起发，安装前可核对：

```sh
sha256sum -c SHA256SUMS
```
