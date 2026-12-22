# RHCloud1 依赖说明

原则：**上游还在更新就用上游，同时定期更新自己的备份；上游停更了，改用自己的仓库。**

| 依赖 | 上游状态（2026-12-22 查） | 打包时用 | 备份 |
|---|---|---|---|
| geoip.dat、geosite.dat | Loyalsoldier/v2ray-rules-dat，每天更新 | 上游，下载失败自动改用备份 | 本仓库 release `build-deps`，每周自动更新 |
| sing-box、xray-core、hysteria 等 Go 依赖 | 官方，持续更新 | 官方版本，走 proxy.golang.org | sing-box、Xray-core 另有私有备份，手动更新 |

- `rule-set` 分支存 `geoip-cn.srs`、`geosite-cn.srs`（上游 SagerNet/sing-geoip、sing-geosite），给 sing-box 订阅用，同样每周自动更新。
- 每周的更新由 `.github/workflows/update-rules.yml` 执行，只更新文件，不打包。校验值不对、文件突然变小或格式不对就报错停止，保留旧备份。**收到它的失败邮件，说明上游可能出事了。**
- `build-deps` 和 `rule-set` 必须保持公开，不能删除或改名。
- 打包工作流只对 `v` 开头的 release 生效。
- 管理脚本里的 BBR 菜单仍下载 ylx2016/Linux-NetSpeed（还在更新）。
