# Gizlet SwitOS 前端 v1.0.1 改动清单

基线：`gizlet/os` 官方 `main`（`fa2ac5c74a97177b61cd7339c98b5f8891edd14a`）

## 新增文件

- `launcher/src/switos.rs`：SwitOS 风格主页、底栏、电池表、电源菜单。
- `launcher/src/skin.rs`：主题 / 壁纸 / 头像 / 锁屏 / 充电效果的 v2 皮肤接口。
- `launcher/src/ui/switos_home.rs`：SwitOS 主页渲染与卡片横排。
- `launcher/assets/switos/`：24 帧开机动画。
- `launcher/assets/skins/`：主题、锁屏、充电效果示例配置。

## 修改文件

- `launcher/Cargo.toml`、`Cargo.lock`：加入图片解码、主题与皮肤依赖。
- `launcher/src/app.rs`：接入 SwitOS 主页、锁屏、壁纸、头像、电源菜单。
- `launcher/src/lib.rs`：导出新模块。
- `launcher/src/main.rs`：启动入口接入 SwitOS 前端。
- `launcher/src/machine.rs`：机型与分辨率适配。
- `launcher/src/settings.rs`：主题 / 壁纸 / 锁屏 / 头像设置项。
- `launcher/src/system/linux.rs`：电量、充电、锁屏与系统调用。
- `launcher/src/theme.rs`：主题 v2 解析与配色。
- `launcher/src/ui/chrome.rs`：状态栏大号电池表。
- `launcher/src/ui/mod.rs`：UI 模块注册。

## 功能

- 3 列大卡片主页，卡片横排显示。
- 6 个 78px 底栏按钮：主页、应用、文件、商店、设置、电源。
- 状态栏大号电池表：≥50% 绿色、20–49% 黄色、<20% 红色；充电时流动高光 + 呼吸闪电。
- 开机动画沿用 SwitOS 24 帧素材，型号图与系统名改为 Gizlet OS。
- 锁屏使用用户头像，充电效果环绕头像；支持自动锁屏时间、开关、一键锁屏热键。
- 主题 v2 引擎、公共壁纸源、本地头像上传、壁纸缩略图选择界面。
- 修复电源按钮第一次按 A 没反应、要先按设置才弹出的问题。

## 未包含

- 不包含 `launcher/target/` 构建产物（约 9.9 GB）。
- 不包含 Gizlet OS 系统镜像；本包只替换 Launcher。
