# my-pi-agent

个人 [Pi](https://github.com/earendil-works/pi) 配置，安装在 `~/.pi/agent`。仓库同步工作规则、扩展清单和依赖锁文件，不同步凭证、会话或本机扩展源码。

## 在新机器上恢复

先安装 Pi。当前配置使用 Pi 1.12.0 和 Node.js 26；`@k03mad/pi-ui-clean-copy` 要求 Node.js 26 或更高版本。以下命令假设目标目录不存在，已有配置请先备份并合并。

```bash
git clone git@github.com:EarthChen/my-pi-agent.git ~/.pi/agent
cd ~/.pi/agent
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
| `subagents.json` | 子代理工具描述与工作流工具的可见性。 |
| `pi-statusline.json` | `@narumitw/pi-statusline` 状态栏设置。 |
| `AGENTS.md`、`CLAUDE.md` | 工作规则、验证要求及子代理模型分层。`CLAUDE.md` 是指向 `AGENTS.md` 的符号链接。 |

## 在 TUI 中复制内容

在全屏模式下，用以下方式选择复制范围：

- **整个内容块**：`@saifymatteo/pi-cell-actions` 在悬停时显示 `⋯`。表格可复制为 Markdown、TSV 或 CSV；代码块可复制源码。Shell 块的 `Run` 会在确认后执行命令，不是复制操作。
- **表格中的一列**：用 `@k03mad/pi-ui-clean-copy` 从首个目标单元格拖到同列最后一个目标单元格，避开边框。跨列拖动可选择矩形区域，按 TSV 复制。适用于渲染后的 Markdown 表格，不适用于代码块中的字符画。
- **最近一条完整回复**：执行 `/copy`。默认选中文字后松开鼠标即复制；关闭 `fullscreenCopyOnSelect` 后用 `Ctrl+X` 复制选区。

## 维护

用 `pi install npm:<包名>` 和 `pi remove npm:<包名>` 管理 npm 扩展。提交前一起检查 `settings.json`、`npm/package.json` 和 `npm/package-lock.json`，不要手改锁文件。本地路径扩展只登记在 `settings.json` 中。

只提交可跨机器复用的配置。不要提交 `auth.json`、`mcp-auth.json`、`models.json`、含凭证的本地扩展、会话、诊断日志或备份。Pi 可能将 `deviceId` 和扩展更新提示记录写回 `settings.json`，暂存时排除这些本机状态。
