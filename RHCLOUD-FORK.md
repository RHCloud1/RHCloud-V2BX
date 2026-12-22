# RHCloud1 依赖说明

- 打包用的 `geoip.dat`、`geosite.dat` 从本仓库的 release `build-deps` 下载（原来是 Loyalsoldier/v2ray-rules-dat）。它们是固定的一份，不会自动更新；要更新就下载新文件、核对校验值后替换，并更新 `SHA256SUMS.txt`。
- `build-deps` 里还有 `geoip-cn.srs`、`geosite-cn.srs`（原来是 SagerNet/sing-geoip、sing-geosite），给 sing-box 订阅模板用。这个 release 必须保持公开，删掉或改名会影响打包和订阅。
- sing-box、xray-core 等 Go 依赖用官方版本，走 proxy.golang.org。源码另有私有备份。
- 管理脚本里的 BBR 菜单仍下载 ylx2016/Linux-NetSpeed。
