# 壁纸（本地素材，不入库）

`ricing/apply-modern-flat.sh` 只引用本机绝对路径，不复制图片进仓库：

- 桌面：`/home/ning/Pictures/ricing-shortlist/01-starry-blue.jpg`
- 终端：`/home/ning/Pictures/ricing-shortlist/04-megumin-gray.webp`
- 锁屏：`/home/ning/Pictures/Collections/凉宫春日/wallhaven-e43634.png`（`YUKI.N> READY?`）

换图时改 `apply-modern-flat.sh` 顶部的 `WP`、`TERM_WP`、`LOCK_WP` 三个变量；不要提交有版权的原图。终端 scheme 的 `Wallpaper=` 必须是绝对路径，不能写 `file://`。
