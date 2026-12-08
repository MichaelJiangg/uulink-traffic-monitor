---
name: uu-nlbwmon-theme
description: 给 OpenWrt 25.x 的 luci-app-nlbwmon 换科技感配色并适配手机端排版。当用户要求美化带宽监控页面、改饼图配色、修复手机端 nlbwmon 排版时使用。
metadata:
  requires:
    bins: ["ssh", "wget"]
---

# UU NLBW Theme Pack（DSH Skill 形态）

把本目录的 `install.sh` 和 `files/` 用于目标设备。

## 前置

- 目标是 OpenWrt 25.x（apk），已装或允许安装 `luci-app-nlbwmon`
- 能 root SSH 登录

## 步骤

1. 确认设备版本：`ssh root@<ip> 'cat /etc/openwrt_release'`
2. 上传 `install.sh` 与 `files/` 到设备，或用仓库 raw URL 直接运行
3. 执行 `sh install.sh`
4. 验证：
   - `ls /www/luci-static/resources/view/nlbw/display.js` 大小约 22660
   - `grep -c "325AB4" /www/luci-static/resources/view/nlbw/display.js` 为 1
   - LuCI 页面 `/cgi-bin/luci/admin/services/nlbw/display` 返回 200
5. 让用户硬刷新浏览器

## 回滚

`sh uninstall.sh`，或还原最新的 `*.uu.bak-*` 文件。
