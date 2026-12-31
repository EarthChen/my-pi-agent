# my-pi-agent

个人 [Pi](https://github.com/earendil-works/pi) 配置，安装在 `~/.pi/agent`。仓库同步工作规则、扩展清单和依赖锁文件，不同步凭证、会话或本机扩展源码。

## 在新机器上恢复

先安装 Pi。当前配置使用 Pi 1.12.0 和 Node.js 26；`@k03mad/pi-ui-clean-copy` 要求 Node.js 26 或更高版本。以下命令假设目标目录不存在，已有配置请先备份并合并。

```bash
git clone git@github.com:EarthChen/my-pi-agent.git ~/.pi/agent
cd ~/.pi/agent
./scripts/setup-config.sh --install
./scripts/setup-config.sh --check
```

1. **准备本地待办扩展。** `settings.json` 中的 `../../ai-work/pi-cc-todo` 相对于 `~/.pi/agent` 解析，即 `~/ai-work/pi-cc-todo`。将该项目放到此处，或把路径改为实际位置。没有该项目时，从 `packages` 中移除这一项。
2. **配置模型。** 默认使用 `openai/gpt-6.3-astra`，推理强度为 `medium`。在 Pi 中通过 `/login` 登录，或配置对应提供商的凭证。若默认模型不可用，用 `/model` 切换。`enabledModels` 只控制模型轮换，不会安装 Magpie 提供商。
3. **按需添加提供商。** 将 `models.example.json` 复制为 `models.json`，替换示例提供商、地址和模型，优先用环境变量名引用密钥。需要参与轮换时，同步调整 `enabledModels`。
4. **检查扩展。** 锁文件包含多个 npm 镜像的下载地址，部分地址可能需要内网访问。若依赖下载失败，先检查镜像可达性。启动 `pi` 后，在另一个终端用 `pi list` 核对已配置的包。已有会话可执行 `/reload` 重新加载。自定义 Agent 和 Skill 需在新机器上单独准备。

## 配置索引

| 路径 | 用途 |
|---|---|
| `settings.json` | 模型、上下文压缩、工具、主题和扩展来源。使用 `pi-mcp-adapter`，禁用内置 MCP。 |
| `npm/package.json`、`npm/package-lock.json` | npm 扩展依赖及锁定版本，不包含本地路径扩展。 |
| `pi-codex-compact.json` | `npm:@narumitw/pi-codex-compact` 不固定安装版本。对兼容的 Responses 路由使用 Remote V2，提前在后台准备压缩结果，正式压缩仍由 Pi 触发。 |
| `subagents.json` | 子代理工具描述与工作流工具的可见性。 |
| `pi-starship.toml` | `@narumitw/pi-starship` 状态栏布局、颜色和扩展图标。`/starship status` 检查配置，`/fast` 切换加速。`pi-token-speed` 通过 `settings.json` 的 `tokenSpeed` 显示 TPS 和首 Token 延迟（TTFT）。不显示费用。 |
| `AGENTS.md`、`CLAUDE.md` | 工作规则、验证要求及子代理模型分层。`CLAUDE.md` 是指向 `AGENTS.md` 的符号链接。 |

## 管理外部插件配置

`scripts/setup-config.sh` 只管理下列三个文件。真实文件在仓库的 `config/` 下，插件仍从 `~/.config/` 下的同名软链接读取。设置了绝对路径 `XDG_CONFIG_HOME` 时，链接放在该目录。若设置了 `BILI_CONFIG_FILE`，脚本会停止，请先确认实际使用的配置，避免管理错文件。

| 相对路径 | 用途 |
|---|---|
| `billion-context/billion-context.json` | 保留的旧版配置，当前 Pi 不加载 billion-context。不要把密钥写入受 Git 跟踪的配置。 |
| `pi-cc-todo/config.json` | 控制每位负责人能否同时有多个进行中的任务。 |
| `rpiv-ask-user-question/config.json` | 结构化提问的说明和使用规则。 |

- `./scripts/setup-config.sh --install`：先检查所有源文件是否为 JSON 对象及目标是否冲突。已有同内容普通文件会先在原目录备份为 `*.bak.XXXXXXXX`。不同内容或外部链接会阻止安装；先在本机比较并合并，保留原文件备份后再试。
- `./scripts/setup-config.sh --check`：只检查文件和链接，不写入。日常修改请直接编辑仓库中的 JSON。**billion-context Web 界面保存时可能用普通文件替换软链接**；保存后运行检查，人工核对两份内容，确认不含凭证后再同步并重新安装。
- `./scripts/setup-config.sh --unlink`：将受管链接替换为当前内容的普通副本，不删除仓库文件。移动仓库或切换到不含配置的分支前先执行此命令。若需恢复迁移前的版本，另从原目录的备份恢复。
- `./scripts/test-setup-config.sh`：在临时目录测试安装、重复执行、冲突保护和解除链接，不修改实际插件配置。

## 在 TUI 中复制内容

在全屏模式下，用以下方式选择复制范围：

- **整个内容块**：`@saifymatteo/pi-cell-actions` 在悬停时显示 `⋯`。表格可复制为 Markdown、TSV 或 CSV；代码块可复制源码。Shell 块的 `Run` 会在确认后执行命令，不是复制操作。
- **表格中的一列**：用 `@k03mad/pi-ui-clean-copy` 从首个目标单元格拖到同列最后一个目标单元格，避开边框。跨列拖动可选择矩形区域，按 TSV 复制。适用于渲染后的 Markdown 表格，不适用于代码块中的字符画。
- **最近一条完整回复**：执行 `/copy`。默认选中文字后松开鼠标即复制；关闭 `fullscreenCopyOnSelect` 后用 `Ctrl+X` 复制选区。

## 维护

用 `pi install npm:<包名>` 和 `pi remove npm:<包名>` 管理 npm 扩展。提交前一起检查 `settings.json`、`npm/package.json` 和 `npm/package-lock.json`，不要手改锁文件。本地路径扩展只登记在 `settings.json` 中。

只提交可跨机器复用的配置。不要提交 `auth.json`、`mcp-auth.json`、`models.json`、含凭证的本地扩展、会话、诊断日志或备份。Pi 可能将 `deviceId`、`radiusIntroShown` 和扩展更新提示记录 `extensionChangelogVersions`写回 `settings.json`，暂存时排除这些本机状态。
