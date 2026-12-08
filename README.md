# UULink 流量监控主题

给 OpenWrt 25.x 的 `luci-app-nlbwmon`（带宽监控）换一套更清爽的界面，桌面和手机都能看清每台设备的流量。

## 使用场景

连上 Wi-Fi 后，经常不知道流量到底被哪些设备用掉了：哪台在偷跑、这个月套餐还剩多少、后台数据在手机上看不清楚。

这个主题把 nlbwmon 的流量数据整理成能读的图表和表格，并重新做了手机端排版，出门在外用手机就能看设备用量。

## 预览

**Web 端**

![Web 端](https://github.com/MichaelJiangg/uulink-traffic-monitor/raw/main/docs/images/web.png)

| 移动端：饼图与 KPI | 移动端：主机表格 |
|:---:|:---:|
| <img src="https://github.com/MichaelJiangg/uulink-traffic-monitor/raw/main/docs/images/mobile-charts.png" width="320"> | <img src="https://github.com/MichaelJiangg/uulink-traffic-monitor/raw/main/docs/images/mobile-table.png" width="320"> |

## 效果

- 饼图改用深蓝、亮蓝、青、薄荷的低饱和配色，替代原来的红黄绿高饱和色
- 饼图位图从 200×200 放大到 280×280，桌面和手机上都更清晰
- 手机端（≤600px）：
  - 饼图单列居中，KPI 横排
  - 主机数据表改回真表格 + 横向滚动，恢复表头，一行一台主机
  - 标签页横向滚动，字号和内边距收紧
- 菜单名改为中文「带宽监控」

## 支持环境

| 项 | 要求 |
|---|---|
| 系统 | OpenWrt 25.12（apk 包管理） |
| 插件 | `luci-app-nlbwmon` 26.339.72443（25.12 官方源版本） |
| 架构 | 任意（纯前端文件，与硬件无关） |

兼容性与机型无关，只看固件里的 `luci-app-nlbwmon` 版本：

| 固件 | nlbwmon 版本 | 状态 |
|---|---|---|
| OpenWrt 25.12（F50 / U30 Air 等） | 26.339.72443 | 已验证 |
| OpenWrt 24.10 | 26.301.70438 | 视图结构一致，未实测 |

检查版本：

```sh
. /etc/openwrt_release; echo "$DISTRIB_RELEASE"
apk list --installed 2>/dev/null | grep nlbwmon   # 25.x
opkg list-installed | grep nlbwmon                # 24.x
```

其他版本大概率也能用，但视图结构变了可能错位。

## 一键安装

```sh
wget -O /tmp/uu-nlbw.sh https://raw.githubusercontent.com/MichaelJiangg/uulink-traffic-monitor/main/install.sh
sh /tmp/uu-nlbw.sh
```

脚本会：

1. 安装 `luci-app-nlbwmon` 和中文语言包（已装则跳过）
2. 备份现有 `display.js`、`nlbw.css`、菜单文件（`.uu.bak-时间戳`）
3. 覆盖为本项目的版本
4. 清理 LuCI 缓存并重启 uhttpd

装完在浏览器里**硬刷新**（Cmd+Shift+R / Ctrl+Shift+R），进 LuCI → 服务 → 带宽监控。

## 方式二：本地 apk 包

从 [Releases](https://github.com/MichaelJiangg/uulink-traffic-monitor/releases) 下载 `luci-app-nlbwmon-26.339.72443~397a3fe-r3.apk`，然后：

```sh
apk add --allow-untrusted './luci-app-nlbwmon-26.339.72443~397a3fe-r3.apk'
```

这个包与官方包同名（r3），会替换官方 r1 版本，保留 `luci-base`、`luci-lib-chartjs`、`nlbwmon` 依赖，装完同样硬刷新。

> 仓库里的 `.github/workflows/build-apk.yml` 会在 push 时用 apk-tools 3.0.5 自动构建并上传 artifact，改完 `files/` 后可以从 Actions 里取新包。

## 卸载

```sh
wget -O /tmp/uu-nlbw-uninstall.sh https://raw.githubusercontent.com/MichaelJiangg/uulink-traffic-monitor/main/uninstall.sh
sh /tmp/uu-nlbw-uninstall.sh
```

会还原最近一次备份。

## 注意

- 这是直接覆盖 `luci-app-nlbwmon` 的视图文件，`apk upgrade` 升级该包后会恢复原样，需要重跑安装脚本或重装本地 apk。
- 改动只影响前端展示，不会影响 nlbwmon 的记账和数据库。
- 备份文件保留在 `/www/luci-static/resources/view/` 和 `/usr/share/luci/menu.d/`，随时可手动还原。

## Skill 形态

`skill/SKILL.md` 是给 DSH / Codex 这类 agent 用的安装说明，配合 `install.sh` 和 `files/` 使用，适合让 agent 帮你装到多台设备上。

## 目录

```
install.sh      # 一键安装
uninstall.sh    # 还原最近一次备份
files/          # 覆盖用的三个文件
upstream/       # 上游 luci-app-nlbwmon 原始文件（构建同名 apk 用）
skill/          # agent 安装说明
docs/images/    # 预览截图
```

## License

本项目修改的文件源自 [LuCI](https://github.com/openwrt/luci)（Apache-2.0），衍生部分同样以 Apache-2.0 发布，见 [LICENSE](LICENSE)。
