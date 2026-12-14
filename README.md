# dsh-whale-mascot

给 DeepSeek Harness（DSH）Web 界面加一只二次元「小鲸娘」：

- **完成弹窗**：任何会话跑完时在右下角弹卡片（前台会话、后台会话都会提醒），点「去查看」跳到那个会话；
- **她会演**：`happy` 欢呼 → `idle` 站好 → 随机眨眼 → 悬停挥手 → 点她提问（打字机台词 + 飘心）→ 停留 11 秒打哈欠；台词随早晚变化；
- **输入框下方徽章**：显示当前会话状态（待机 / 发力中 / 有事问你 / 睡着了），点她会回应你。

立绘由作者提供（7 张透明底差分），插件只做统一裁切与主题适配。

## 安装

三种方式，任选其一。

### 1. 本地目录（最简单，不需要账号）

1. 下载/解压本目录；
2. DSH 打开 **Plugins → Installed → Add plugin**，选择这个目录；
   或者在终端里执行：
   ```sh
   dsh plugin --profile web add /path/to/dsh-whale-mascot
   ```
3. 回到页面刷新一次。

### 2. 分发包（.tgz / .zip）

`npm pack` 生成的 `.tgz` 可以直接安装：

```sh
dsh plugin --profile web add /path/to/local-dsh-whale-mascot-1.0.0.tgz
```

`.zip` 解压后按方式 1 安装。

### 3. npm（需要自己的 npm 账号）

包名必须是你有权限的名字（`@local/` 不是可以发布的作用域）。先改名：

```sh
pwsh -File tools/rename.ps1 -Name dsh-whale-mascot      # 或 @your-name/dsh-whale-mascot
npm publish --access public                              # 登录后
```

其他人就能：

```sh
dsh plugin --profile web add dsh-whale-mascot
```

改名前请先在 Plugins 里移除旧包，否则新旧两个会同时装、出现两只鲸娘。

## 兼容性

- `engines.dsh` 声明为 `>=0.2.2-rc.5`；低于这个版本的 DSH 会在安装时直接拒绝，而不是装上去报错；
- 目前只在 **web** profile 上验证过（Desktop 未验证）；
- 没有运行时依赖、没有构建步骤、不联网：所有素材以 data URL 内联在 `client.js` 里。

## 数据

浏览器本地只写两个键，插件卸载后不再读写：

- `dsh.whale-mascot.pokes`：戳她的次数（用于彩蛋台词）；
- `dsh.whale-mascot.chip-label`：旧版本留下的折叠偏好，现已不再读取。

## 换素材

把同画布（1024²、透明底）的 PNG 放进 `assets/`（`idle` / `happy` / `working` / `ask` / `wave` / `blink` / `sleepy`），然后：

```sh
pwsh -File tools/embed-art.ps1
```

会把整批图重新裁切内联进 `client.js`，页面热更新即可见。

## 授权

代码 MIT（见 `LICENSE`）。立绘随包一起分发；如果你是替别人打包，请先确认立绘的授权。

## 目录

```
index.js           Host 侧空实现
client.js          客户端实现（含内联素材）
cordis.patch.yml   bundle 补丁（只插入一行）
assets/            7 张原始差分（1024²，透明底）
tools/             embed-art.ps1（内联素材）、rename.ps1（改名）
locale/            en / zh 的插件显示名与描述
docs/DETAIL.md     详细行为说明
```
