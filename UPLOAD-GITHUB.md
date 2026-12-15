# Gizlet SwitOS 前端：GitHub 手动上传与掌机升级

目标仓库：`https://github.com/yilol/Gizletos-front-end-Launcher`

## 一、准备文件

源码上传用：

- `Gizlet-SwitOS前端-v1.0.1-源码包.zip`
  解压后得到 `launcher/`、`install.sh`、`restore.sh`、`README.md`、`LICENSE`、`NOTICE`、`CHANGES.md`。

Release 安装包用：

- `gizlet-switos-r36s-v1.0.1.zip`
  这是已经编译好的 aarch64 前端，约 6.7 MB，内含 `gizlet-launcher`、`install.sh`、`restore.sh`、`SHA256SUMS`。

可选的补丁文件：

- `switos-frontend-v1.0.1.patch`
  给会用 `git apply` 的人使用，普通网页上传不需要它。

## 二、上传源码（建议在电脑上做）

手机浏览器不适合拖文件夹，下面步骤建议回家后用电脑浏览器操作。

1. 打开 `https://github.com/yilol/Gizletos-front-end-Launcher`。
2. 点左上角分支下拉框，当前是 `main`。
3. 点 `View all branches` → `New branch`，分支名填 `switos-frontend`，基于 `main` 创建。
4. 确认左上角分支已经切到 `switos-frontend`。
5. 点 `Add file` → `Upload files`。
6. 把解压出来的 `launcher` **整个文件夹**拖进上传区；再把 `install.sh`、`restore.sh`、`README.md`、`LICENSE`、`NOTICE`、`CHANGES.md` 一起拖进去。
7. 页面下方 `Commit changes`：
   - 提交说明填：`SwitOS 风格 Gizlet 前端 v1.0.1`
   - 如果页面出现 `Create a new branch for this commit`，填 `switos-frontend`
   - 点 `Commit changes`
8. 上传完成后打开 `launcher/src/switos.rs`、`launcher/src/ui/switos_home.rs`，确认文件存在，说明目录结构没有传错。

> 关键点：`launcher` 文件夹必须保持原目录结构。不要把所有 `.rs` 文件平铺到仓库根目录。

## 三、创建 Release 和安装包

1. 打开 `https://github.com/yilol/Gizletos-front-end-Launcher/releases/new`。
2. `Choose a tag` 填 `v1.0.1-switos`，点 `Create new tag`。
3. `Target` 选 `switos-frontend`。
4. `Release title` 填 `Gizlet SwitOS 前端 v1.0.1`。
5. 说明可复制 `CHANGES.md` 的内容。
6. 在 `Attach binaries` 上传 `gizlet-switos-r36s-v1.0.1.zip`。
7. 点 `Publish release`。

发布后固定下载地址是：

```text
https://github.com/yilol/Gizletos-front-end-Launcher/releases/latest/download/gizlet-switos-r36s-v1.0.1.zip
```

以后每个新版本都把 Release 资产命名成同一个 `gizlet-switos-r36s-v1.0.1.zip`，这个 `latest/download` 地址就不会变；版本号写在 tag 和 Release 标题里。

## 四、掌机升级

### 方法 A：用更新脚本（推荐）

把 `update-from-github.sh` 传到掌机：

```sh
scp update-from-github.sh root@192.168.1.110:/tmp/
ssh root@192.168.1.110
sh /tmp/update-from-github.sh
```

脚本会自动下载最新 Release、校验 `SHA256SUMS`、执行 `install.sh`。

### 方法 B：手动三条命令

```sh
cd /tmp
wget -O gz.zip https://github.com/yilol/Gizletos-front-end-Launcher/releases/latest/download/gizlet-switos-r36s-v1.0.1.zip
unzip -o gz.zip -d gz
cd gz/gizlet-switos-r36s-v1.0.1
sha256sum -c SHA256SUMS
sh install.sh
```

没有 `wget` 就用：

```sh
curl -fL -o gz.zip https://github.com/yilol/Gizletos-front-end-Launcher/releases/latest/download/gizlet-switos-r36s-v1.0.1.zip
```

## 五、注意事项

- GitHub Release 里的 zip 是 **root 手动安装包**，不是 Gizlet OS 的签名系统 OTA；系统“系统更新”不会接收它。
- 安装脚本会替换 `/run/gizlet-ota-launcher/bin/gizlet-launcher`，并备份旧文件为 `gizlet-launcher.bak-时间戳`。
- Gizlet OS 做系统 OTA 后会切到新的 OTA generation，自带官方 Launcher；系统更新后需要重新执行一次 `install.sh`。
- 只支持 aarch64 的 R36S；其他机型不要装。
- 如果 Release 下载 404，检查三件事：Release 是否已 `Publish`、资产名是否正好是 `gizlet-switos-r36s-v1.0.1.zip`、仓库是否公开。
