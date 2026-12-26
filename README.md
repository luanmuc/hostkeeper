# HostKeeper

系统级 `/system/etc/hosts` 广告拦截模块，适用于 KernelSU / Magisk / APatch。自用维护版。

## 特点

- **静态 hosts**：不开 VPN、不 hook；仅启用自动更新时运行轻量调度器，空闲功耗接近 0
- **WebUI 管理**：全中文界面；状态、防护主开关、列表切换、增删自定义域名、日志、健康检查；首次安装提供三步向导
- **列表体系**：7 个主列表 + 14 个附加列表 + 最多 8 个自定义 HTTPS 列表；GitHub 主源失败时自动尝试 jsDelivr 镜像；hBlock 只有主源，不伪造镜像
- **域名规则**：Allow 支持 `*.example.com` 通配，Block 为精确域名
- **内置定向拦截清单**：随包 `block-default.list` 预置顺丰同城骑士开屏广告已知聚合入口与腾讯 GDT 漏项 16 条精确域名，`block-default-adn.list` 预置 Pangle/Gromore、Sigmob、AdScope、Octopus、泛为 ADN 层 16 条，`block-default-coolapk.list` 预置酷安 TopOn/Anythink 13 条 + 穿山甲素材/日志 4 条（米盟 2 条因属小米系联盟广告域、会误伤小米应用商店/浏览器，已按用户要求移除），合计 49 条；首次安装写入 `block.list`；只补缺失，不覆盖你手写的规则；三段分别写 `seed-v1` / `seed-v2` / `seed-v3` marker，手动删除不会被反复补回
- **版本单一源**：`module.prop` 为唯一版本源，`sh scripts/sync-version.sh` 自动派生其余版本兜底字段；`node scripts/check-webui-contract.js` 校验 WebUI 命令与 shell `dispatch()` 路由一致（v1.2.4）。
- **内置放行清单**：随包 `allow-default.list` 预置 36 条自用音源域名族（酷我 / 酷狗 / 咪咕 / QQ 音乐 / 网易云音乐及第三方中转源），含星海后端官方新域 `*.kxwa.top`、旧 `*.zddyr.top`、念心 MCP 直链域 `mcp.nianxinxz.com`，v9.14 三条网易补源域 `api.cxzja.cn` / `api.bileizhen.top` / `metingapi.nanorocky.top`，v10.0.0 派生补齐的 `api.audius.co` / `api.vkeys.cn` / `api.xunhuisi.store`，，v10.1.0 汽水原始 WAV 端点 `beta-luna.douyin.com` / `api-vehicle.volcengine.com`，v1.2.2 补齐的 `api.yunmge.com`（酷我补源）/ `music.nxinxz.com`（念心 kw 旧直链），以及 v1.2.3 补齐的 `molan.guoyue2010.cn`（汽水 molan 网关）；首次安装写入 `allow.list`；只放行音乐业务子域，不整域放行 QQ/网易，避免把腾讯优量汇等广告域一起放行；此后只补新增项，绝不覆盖你手写的规则
- **安全机制**：备份、校验、回滚；自定义列表拒绝本地/私网域名与不合规跳转；设备支持时免重启生效
- **Private DNS 保护**：会保护正在使用的 DoT 提供方不被误拦；Private DNS 本身会绕过 hosts，需要拦截时请关闭它或改用本地 DNS

## 安装

仓库根目录本身就是模块包（`module.prop` 位于根），打包成 zip 后按管理器方式安装，重启即可。维护、检查与打包见 `MAINTAINING.md`。

- **Magisk**：可在 Magisk App 内安装，也可用 TWRP 刷入；App 内安装时 Magisk 会使用自己的 `module_installer.sh`。
- **KernelSU / SukiSU / APatch**：只在管理器内安装，不支持自定义 Recovery。
- **KernelSU 系**：`system/` 目录需要 metamodule（如 meta-overlayfs）才会自动挂载；没有 metamodule 时 HostKeeper 会尝试直接 bind，是否生效以 Diagnostics 的 mount 状态为准。

## 使用

1. 打开模块 WebUI（模块卡片的 WebUI / Action 按钮）
2. 首次安装按页面向导：**下载主列表** → **检查挂载** → **重启确认**；向导不会自动重启
3. **列表** 选主列表，**附加列表** 叠加额外列表，**域名规则** 里加放行 / 拦截
4. 每次修改会重建 hosts 并校验，状态页可确认是否已生效；健康检查报告与日志可复制或导出 `.txt`

## 检测与边界

HostKeeper 不做反检测/隐藏。`hosts` 是全局文件，部分 App 可以读取文件或探测被拦截域名来判断广告拦截；root 管理器本身也可能被检测。需要隐藏 root/模块时请使用独立方案，本项目不承诺绕过。

## 注意

- GitHub 列表源（StevenBlack / HaGeZi）在部分网络会被 TLS 重置；HostKeeper 会保留原源并自动尝试 jsDelivr 镜像，镜像失败后仍会提示网络错误
- 自定义列表只接受 HTTPS 公网地址；域名解析到 localhost、私有网段或保留地址时会被拒绝；自定义列表不允许跳转，且需要 curl 才能下载
- hosts 只能按精确域名拦截，不支持子域通配（Allow 规则除外）
- 与 AdAway 等其它 hosts 模块冲突，同一时间只能保留一个
- 开启「私人 DNS」（DoT）时系统会绕过 hosts，需要关闭后再用
