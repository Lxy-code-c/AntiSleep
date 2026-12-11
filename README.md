# AntiSleep · 防息屏助手

一个极简的防息屏小工具：让屏幕不熄、系统不睡，同时在后台帮你盯住指定的应用——**即使屏幕已锁定，这些应用的后台任务也能继续跑完**。

- 🖥 macOS：菜单栏常驻（SwiftUI，通用二进制）
- 🪟 Windows：无边框深色悬浮窗 + 系统托盘（Go + 纯 Win32，单文件 exe，无第三方依赖）
- 🔒 零依赖、不改系统设置、不写多余注册表（仅"开机自启"一项）

---

## ✨ 这次的重点：后台守护应用

以前的版本只能"整机防息屏一段时间"。这次加了**白名单守护**：

把下载器、视频渲染、代码编译、备份、模型训练这类"跑得久"的应用加进守护清单。只要清单里的任何一个应用还在运行，AntiSleep 就会持续向系统声明"别睡"，于是：

- 你合上盖子、锁屏去吃饭，任务照跑；
- 屏幕可以正常关闭/锁定（省电），但系统不会进入睡眠、不会挂起进程；
- 应用退出后，守护自动解除，不残留。

| 状态 | 行为 |
|---|---|
| 手动防息屏 | 屏幕不关 + 系统不睡 + 阻止屏保（最强） |
| 后台守护（白名单） | 屏幕可关、可锁，但**系统不睡**（任务继续） |
| 合盖也不休眠 | 合上笔记本盖子照样不休眠（需管理员授权） |

两种状态可以叠加：先"开始防息屏"，同时也盯着守护清单。

### 🔥 合盖也不休眠（需要管理员授权）

笔记本合盖时是硬件触发的强制睡眠，任何"防息屏 API"都拦不住，只能改系统策略：

- **macOS**：执行 `pmset -a disablesleep 1`（首次会弹系统密码框，关闭开关时恢复为 `0`）
- **Windows**：把电源计划里"关闭盖子"的动作改成"不采取任何操作"（`powercfg ... LIDACTION 0`，会弹一次 UAC）

勾上后，合上盖子、塞进包里，后台任务继续跑。**代价是机器不会自动降温**——务必放在通风处、接着电源，否则容易发烫。只想锁屏（不关盖）时，用上面的"后台守护"就够，不必开这个。

> ⚠️ 这是一条**会留在系统里**的设置：它不跟着 AntiSleep 退出而失效。直接点"退出"会先弹框问你要不要恢复成默认（合盖睡眠），选"保持设置并退出"的话，系统就一直保持合盖不睡。手动恢复命令：
>
> - macOS：`sudo pmset -a disablesleep 0`
> - Windows（管理员）：`powercfg /setacvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 1 && powercfg /setdcvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 1 && powercfg /setactive SCHEME_CURRENT`

---

## ⬇️ 下载

到 [Releases](../../releases/latest) 页面下载（只保留最新版本，旧版本已清理）：

- `AntiSleep-macOS.zip` —— 解压得到 `AntiSleep.app`（macOS 13+，Apple 芯片 / Intel 通用）
- `AntiSleep.exe` —— Windows 10/11 64 位，双击即用，无需安装

### macOS 首次打开

应用是 ad-hoc 签名的本地构建，第一次打开会被 Gatekeeper 拦一下：

1. 解压后把 `AntiSleep.app` 拖进"应用程序"文件夹；
2. **右键 → 打开**（或到"系统设置 → 隐私与安全性"点"仍要打开"）；
3. 打开后图标出现在菜单栏右上角，点一下就是控制面板。

> 只想看源码/自己编译：`cd macOS && ./build.sh`

### Windows 首次运行

自签名程序的通病是 SmartScreen 会提示"未知发布者"，点"更多信息 → 仍要运行"即可。

**请不要**为了消掉这个提示，去把仓库里的 `AntiSleep.cer` 装进"受信任的根证书颁发机构"。根证书一旦进信任链，这把钥匙签的任何程序（包括别人伪造的）都会被 Windows 当成 Lxy-code-c 发布；而早先版本的仓库里连私钥都是公开的，等于谁都能签。

> 现在仓库只保留公钥证书 `windows/signing/AntiSleep.cer`，私钥（`.key` / `.pem` / `.pfx`）已移除并被 `.gitignore` 阻止再次提交。CI 签名改为从仓库 secret 读取 pfx；没配置 secret 时产出未签名 exe。

自己要签一份（或者换了新机器要重建证书）：

```powershell
cd windows\signing
.\New-SigningCert.ps1          # 生成 AntiSleep.pfx + AntiSleep.cer，pfx 不要提交
signtool sign /f AntiSleep.pfx /p <你设的密码> /fd sha256 ..\AntiSleep.exe
```

要在 CI 里自动签名，把 pfx 转 base64 存成仓库 secret `ANTISLEEP_PFX_BASE64`，密码存 `ANTISLEEP_PFX_PASSWORD`。

- 点右上角 `×` 是收进托盘（防息屏继续生效）；
- 托盘图标右键可"显示窗口 / 开始 / 停止 / 开机自启 / 退出"；
- 关机或注销才能真正停止（这是系统行为，任何工具都拦不住）。

---

## 🕹 用法

### macOS

1. 菜单栏点盾牌图标；
2. 输入分钟数（1–1440），或点 `30 / 60 / 120 / ∞` 快捷值；
3. 点"开始防息屏"；`∞` 是一直开到手动停止；
4. "后台守护应用"区点 `＋ 添加`，从正在运行的 App 里选，或"选择 .app…"从磁盘挑；
5. 绿点 = 该应用正在运行、守护已生效；
6. 底部「合盖也不休眠」勾上后，合盖也继续跑（弹一次密码）。

### Windows

1. 双击 `AntiSleep.exe`；
2. 时长框填分钟，或点快捷芯片；点"开始防息屏"；
3. "后台守护应用"点 `＋ 添加`，从菜单里挑正在运行的程序，或"手动输入进程名…"（如 `chrome.exe`）；
4. 绿点 = 进程在跑，守护生效；
5. 勾"开机自启"会以 `--tray` 参数静默启动到托盘；
6. 勾「合盖也不休眠」会弹一次 UAC，把"关闭盖子"改成不采取任何操作。

---

## ⚙️ 实现原理

**macOS**：调用系统自带 `/usr/bin/caffeinate`。

- 主防息屏：`caffeinate -d -i -m -s -u -t <秒>`（显示器 / 空闲 / 磁盘 / 系统 / 用户活跃全部挡住）
- 守护单个应用：`caffeinate -i -w <pid>` —— 只挡系统睡眠，显示器该关就关，进程一退出就自动失效
- 用 `NSWorkspace` 监听运行中的 App，白名单按 bundle id 匹配
- 自身用 `ProcessInfo.beginActivity` 防 App Nap，保证倒计时不被节流

**Windows**：`SetThreadExecutionState`。

- 主防息屏：`ES_CONTINUOUS | ES_DISPLAY_REQUIRED | ES_SYSTEM_REQUIRED`
- 后台守护：只用 `ES_CONTINUOUS | ES_SYSTEM_REQUIRED`，交给系统关屏/锁屏，但阻止睡眠（含 Modern Standby）
- 用 `CreateToolhelp32Snapshot` 枚举进程匹配白名单，每秒重申一次状态
- 配置存于 `%APPDATA%\AntiSleep\config.ini`；开机自启只写 `HKCU\...\Run\AntiSleep` 一个值

---

## 📁 仓库结构

```
AntiSleep/
├── macOS/
│   ├── App.swift        # 全部逻辑与界面
│   ├── AppIcon.png      # 图标源图（build.sh 会转成 .icns）
│   ├── Info.plist
│   └── build.sh         # 一条命令出通用二进制 .app + zip
├── windows/
│   ├── main.go          # 窗口、消息循环
│   ├── ui.go            # 自绘界面、托盘、自启、输入小窗
│   ├── state.go         # 配置、进程枚举、防息屏执行状态
│   ├── lid.go           # 合盖不休眠（powercfg）
│   ├── api.go           # Win32 API 声明
│   └── go.mod
└── LICENSE
```

Windows 构建：

```bat
cd windows
set GOOS=windows&& set GOARCH=amd64&& go build -ldflags="-H windowsgui -s -w" -o AntiSleep.exe .
```

---

## ⚠️ 边界

- 不阻止关机、注销、手动睡眠（"开始 → 睡眠"）；这类操作系统优先级最高。
- 不能保证某个第三方 App 一定恢复后台任务——那取决于该 App 自己是否声明了后台任务；AntiSleep 能保证的是**系统不睡、不休眠、不挂起**。
- macOS 上 `-s`（阻止系统睡眠）在电池供电时可能被系统忽略，接电源更稳。
- 两者都不需要管理员权限。

## 发布链路加固（2026-12-11，v1.2.7）

构建工作流里有一步用 PowerShell 拼版本号，原来是把 tag 名直接塞进脚本：

```yaml
$ver = "${{ github.ref_name }}".TrimStart("v")
```

`${{ }}` 是 GitHub 在 runner 上做**文本替换**，不是安全传参。一个叫 `v1.0";calc` 的 tag，替换后就是一行可执行代码。现在改成走环境变量 `TAG_NAME`，并对取出的版本号加 `^[0-9]+\.[0-9]+` 校验，不符合就用 `0.0` 兜底——顺手也挡住了引号流进 `-ldflags`。

能推 tag 的人本来就有写权限，所以这一条是**低危**（防失误多于防外部攻击）；但 `${{ }}` 进 `run:` 属于 GitHub 官方明确点名的反模式，改了成本几乎为零。

## License

MIT © Lxy-code-c
