# BrowserSkill 中文安装指南

让 Codex、Claude Code、Cursor 等工具通过 `bsk` 操作你的浏览器。这个非官方安装仓库收录 [Tencent/BrowserSkill](https://github.com/Tencent/BrowserSkill) 的原版 CLI、Skill 和浏览器扩展。

**首次安装选 0.7.0**（2026-12-17 核对）。下载一个适合本机的 ZIP，解压后打开终端，进入能看到 `README.md` 的目录，依次安装 CLI、Skill 和扩展。以下步骤适用于 Agent 与浏览器在同一台电脑上的场景。

| 电脑 | 0.7.0 安装包 |
| --- | --- |
| macOS · Apple 芯片（M 系列） | [下载 Mac ARM64](https://github.com/candy-Tong/browser-skill-install/releases/download/v0.7.0/browser-skill-0.7.0-darwin-arm64.zip) |
| macOS · Intel | [下载 Mac x64](https://github.com/candy-Tong/browser-skill-install/releases/download/v0.7.0/browser-skill-0.7.0-darwin-x64.zip) |
| Windows · Intel / AMD 64 位 | [下载 Windows x64](https://github.com/candy-Tong/browser-skill-install/releases/download/v0.7.0/browser-skill-0.7.0-windows-x64.zip) |
| Linux · x86_64 | [下载 Linux x64](https://github.com/candy-Tong/browser-skill-install/releases/download/v0.7.0/browser-skill-0.7.0-linux-x64.zip) |
| Linux · aarch64 / arm64 | [下载 Linux ARM64](https://github.com/candy-Tong/browser-skill-install/releases/download/v0.7.0/browser-skill-0.7.0-linux-arm64.zip) |

每个包都含相应平台的 CLI、完整 Skill、Chrome / Edge 和 Firefox 扩展，可离线安装。浏览器和 AI 工具需自行准备，运行时仍可能联网检查更新或访问网页和模型服务。

需要多个平台或历史版本，可[下载完整仓库 ZIP](https://github.com/candy-Tong/browser-skill-install/archive/refs/heads/main.zip)，也可以克隆仓库。

```sh
git clone --depth 1 https://github.com/candy-Tong/browser-skill-install.git
cd browser-skill-install
```

## 1. 安装 bsk CLI

脚本只在本机解压 CLI，先校验 SHA-256，再写入用户目录。无需管理员权限。已有相同程序会跳过，已有不同文件会停止。已装好所需版本的用户可直接进入第 2 步。

### macOS / Linux

```sh
sh ./install.sh
export PATH="${BSK_INSTALL_DIR:-$HOME/.local/bin}:$PATH"
bsk --version
```

默认安装到 `~/.local/bin/bsk`。需要系统的 `tar`、`awk` 和 `sha256sum` 或 `shasum`。

### Windows x64 · PowerShell 5.1 及以上

```powershell
.\install.ps1
$bin = if ($env:BSK_INSTALL_DIR) { $env:BSK_INSTALL_DIR } else { "$HOME\.local\bin" }
$env:Path = "$bin;$env:Path"
bsk --version
```

如果系统限制本地脚本，可用 `Get-FileHash` 对照 [SHA256SUMS](SHA256SUMS) 核验 `cli\0.7.0\bsk-v0.7.0-x86_64-pc-windows-msvc.zip`，再把其中的 `bsk.exe` 解压到 `$HOME\.local\bin`，执行上面后三行。保留已有文件的备份。

**检查输出**　默认应显示 `bsk 0.7.0`。上面的 PATH 设置只对当前终端有效。请把实际安装目录加入用户 PATH，再重启终端及 AI 工具。macOS / Linux 可将上面的 `export` 行加入 `~/.zshrc` 或 `~/.bashrc`，Windows 可在「环境变量 → 用户变量 → Path」中新增目录。

## 2. 给 AI 工具安装 Skill

下面以 Codex 为例。第一条列出可用的工具 ID 和目标目录，第二条安装当前 CLI 内置的同版本 Skill。

```sh
bsk install-skill --list --json
bsk install-skill --harness codex
```

- Claude Code 将 `codex` 换成 `claude-code`，Cursor 换成 `cursor`。已有 Skill 时先查看提示和现有内容，避免覆盖自定义修改。
- 手动安装 0.7.0 时，将整个 [browser-skill/](browser-skill/) 复制到工具的 skills 目录。Codex 的入口是 `~/.agents/skills/browser-skill/SKILL.md`，同级的 `references/` 也要保留。
- 新开一次 AI 会话，确认能找到并调用 `browser-skill`。若只安装浏览器端，请参考[远程连接指南](https://github.com/Tencent/BrowserSkill/blob/cli-v0.7.0/docs/remote-extension-connection.md)。

## 3. 连接浏览器扩展

先运行 `bsk doctor`。在普通本机环境下，这会按需启动后台服务。首次安装时若只有 `extension connected` 失败，继续加载扩展。

### Chrome / Edge（Chromium 125+）

1. 把 [extensions/0.7.0/chrome/](extensions/0.7.0/chrome/) 整个目录放到准备长期保留的位置。里面应直接包含 `manifest.json`。
2. 在 Chrome 打开 `chrome://extensions/`，在 Edge 打开 `edge://extensions/`，启用「开发者模式」。
3. 点击「加载已解压的扩展程序」，选中上面的 `chrome` 文件夹。加载后不要移动或删除该目录。
4. 打开 BrowserSkill 扩展，选择「本机」，启用连接。已有商店版时避免同时启用两份扩展。

也可使用 [Chrome 应用商店](https://chromewebstore.google.com/detail/hhcmgoofomhgciiibhipgmgkgnoenaoi) 或 [Edge 加载项](https://microsoftedge.microsoft.com/addons/detail/browserskill/emacgiaaaiojkkpkddmmdfhmokgmnikg)，商店版本可能与本仓库不同。

### Firefox 153+

打开 `about:debugging#/runtime/this-firefox` →「临时载入附加组件」，直接选择 [Firefox 扩展 ZIP](extensions/0.7.0/browser-skill-extension-v0.7.0-firefox.zip)。按提示确认站点访问权限，启用本机连接。[临时安装](https://extensionworkshop.com/documentation/develop/temporary-installation-in-firefox/)在浏览器重启后失效，长期使用或需要重启的增强模式请查看[官方 Firefox 指南](https://github.com/Tencent/BrowserSkill/blob/cli-v0.7.0/docs/firefox.md)。

**权限与配对**　扩展可以操作已登录的网页，请只在可信环境授权，将网页内容视为数据。本机默认连接 `ws://127.0.0.1:52800`。「已连接 · 未配对」也可使用。如需验证连接身份，在本机执行 `bsk daemon pair`，将私密链接粘贴到「连接设置 → 配对链接」并保存。不要将链接发到聊天、截图或 Issue。

## 4. 验证

```sh
bsk doctor
bsk browsers
```

检查 `doctor` 没有 `fail`，并确认列表里有目标浏览器。只有一个浏览器时执行以下命令。若有多个，在 `open` 命令末尾加 `--browser 实例ID`，将「实例ID」替换成列表中的实际值。

```sh
bsk --scope install-check open https://example.com
bsk --scope install-check sync
bsk --scope install-check close
```

看到 `Example Domain` 并成功关闭会话，说明 CLI 已能操作浏览器。内网环境可换成已知可访问的网页。即使页面读取失败，也要关闭本次已创建的测试会话。

最后在新开的 AI 会话中试一句「使用 browser-skill 打开 https://example.com ，告诉我页面标题并关闭本次会话。」这一步可以确认 AI 工具也加载了 Skill。

## 旧版本与排错

[完整仓库](https://github.com/candy-Tong/browser-skill-install/tree/main/cli) 收录最近三个正式版，每版包含表中五个平台的 CLI。旧版仅供有兼容需求的环境使用，请搭配同版本的内置 Skill 和扩展。

| 版本 | CLI 原始包 | 浏览器扩展 |
| --- | --- | --- |
| 0.7.0 | [五个平台](https://github.com/candy-Tong/browser-skill-install/tree/main/cli/0.7.0) | [Chrome / Edge 与 Firefox](extensions/0.7.0/) |
| 0.6.0 | [五个平台](https://github.com/candy-Tong/browser-skill-install/tree/main/cli/0.6.0) | [Chrome / Edge](https://github.com/candy-Tong/browser-skill-install/tree/main/extensions/0.6.0) |
| 0.5.0 | [五个平台](https://github.com/candy-Tong/browser-skill-install/tree/main/cli/0.5.0) | [Chrome / Edge](https://github.com/candy-Tong/browser-skill-install/tree/main/extensions/0.5.0) |

在完整仓库中，可把旧版装到独立目录。以下示例不会切换当前 PATH，也不会重启正在使用的服务。

```sh
BSK_INSTALL_DIR="$HOME/.local/bsk-0.6.0" sh ./install.sh 0.6.0
"$HOME/.local/bsk-0.6.0/bsk" --version
```

```powershell
.\install.ps1 -Version 0.6.0 -InstallDir "$HOME\.local\bsk-0.6.0"
& "$HOME\.local\bsk-0.6.0\bsk.exe" --version
```

- **版本不一致**　用 `command -v bsk` 或 PowerShell 的 `Get-Command bsk` 检查路径。切换版本前先结束相关任务，确认没有其他用户依赖原服务，再按原启动方式切换后台服务。旧版 Chrome ZIP 需要先解压到独立目录。
- **浏览器未连接**　检查扩展开关、本机端口和当前浏览器配置。运行 `bsk status` 和 `bsk doctor`，按失败项提示处理。在会回收子进程的宿主中参照[官方后台服务指南](https://github.com/Tencent/BrowserSkill/blob/cli-v0.7.0/docs/sandboxed-agents.md)。
- **校验失败或缺包**　确认下载包与操作系统和 CPU 架构相符，完整解压后重试。仍然失败请重新下载，勿跳过校验。

## 来源与校验

[上游 CLI](https://github.com/Tencent/BrowserSkill/releases/tag/cli-v0.7.0) · [上游扩展](https://github.com/Tencent/BrowserSkill/releases/tag/ext-v0.7.0) · [Skill 原文](https://github.com/Tencent/BrowserSkill/tree/cli-v0.7.0/crates/bsk-cli/skill) · [官方安装指南](https://github.com/Tencent/BrowserSkill/blob/cli-v0.7.0/AGENT_INSTALL.md) · [MIT 许可](LICENSE)

[sources.json](sources.json) 记录完整仓库的上游地址和 SHA-256。各平台 ZIP 的外层校验值见 [Release](https://github.com/candy-Tong/browser-skill-install/releases/tag/v0.7.0)。解压后可在根目录核验本包的 [SHA256SUMS](SHA256SUMS)。

```sh
# macOS
shasum -a 256 -c SHA256SUMS
# Linux
sha256sum -c SHA256SUMS
```

```powershell
Get-Content .\SHA256SUMS | ForEach-Object {
    $hash, $path = $_ -split '  ', 2
    if ((Get-FileHash -LiteralPath $path -Algorithm SHA256 -ErrorAction Stop).Hash -ne $hash) {
        throw "SHA-256 mismatch: $path"
    }
}
```
