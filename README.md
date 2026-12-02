# 深空渡 Codex 插件（`shenkongdu`）

通过深空渡国内站远程 Streamable HTTP MCP（`https://shenkongdu.com/mcp`），在 Codex 中一键调用**图片生成 / 编辑**与**视频生成 / 编辑**能力（官方直连多模型，人民币计费，模型目录与默认推荐由服务端实时同步）。无需本地安装 Node.js 或 `npx`。

## 包含内容

- **远程 MCP 配置**：`plugins/shenkongdu/.mcp.json`（连接 `https://shenkongdu.com/mcp`，通过本机环境变量 `SHENKONGDU_API_KEY` 鉴权）
- **生图 / 修图 Skill**：`plugins/shenkongdu/skills/shenkongdu-image/SKILL.md`
  - 实时拉取可用图像模型、规格、线路与人民币报价；支持文生图与参考图编辑（自动复用对话内 HTTPS URL 或压缩本地大图），自动落盘并内联预览
- **视频生成 / 编辑 Skill**：`plugins/shenkongdu/skills/shenkongdu-video/SKILL.md`
  - 实时拉取可用视频模型、时长/分辨率/比例、音频与参考视频能力；支持文生视频、图生视频、基于原视频的二次编辑（`reference_videos`），自动轮询与下载保存
- **Windows 弹窗录 Key 脚本**：`scripts/windows-key-entry.ps1`（密码遮罩输入，避免密钥留在聊天或命令历史里）

## 快速开始（3 步）

### 1. 在 Codex 中添加插件市场并安装插件

**添加插件市场**：在 Codex 插件页添加本仓库为 Marketplace，或通过 Codex CLI 执行：

```bash
codex plugin marketplace add sinogate-hq/codex-plugin-shenkongdu
```

**这一步只是把市场添加进来，还没有安装插件。**

**安装并启用 `shenkongdu`**：在插件目录里找到 **`shenkongdu`**，点击安装并启用。

### 2. 获取 API Key

前往深空渡控制台 [API Keys](https://shenkongdu.com/app/keys) 创建密钥（以 `skd-` 开头）。

### 3. 配置本机环境变量 `SHENKONGDU_API_KEY`

- **Windows（推荐弹窗录入）**：直接对 Codex 说「用深空渡画一张图」，若未检测到密钥，Codex 会给出一条不含密钥的命令。请先按 `Win + R` 打开「运行」窗口，粘贴 Codex 给出的命令并回车，才会弹出密码框，粘贴 Key 保存即可。**只按 `Win + R` 本身不会出现密码框。**
  手动方式：按 `Win + R` → 输入 `cmd` 回车 → 在打开的窗口里运行：
  ```bat
  setx SHENKONGDU_API_KEY "skd-your-key"
  ```
- **macOS**：按 `Command + 空格`，搜索 `Terminal` 回车，粘贴运行：
  ```bash
  echo 'export SHENKONGDU_API_KEY="skd-your-key"' >> ~/.zshrc && source ~/.zshrc
  ```
- **Linux**：打开终端粘贴运行（zsh 用户改为 `~/.zshrc`）：
  ```bash
  echo 'export SHENKONGDU_API_KEY="skd-your-key"' >> ~/.bashrc && source ~/.bashrc
  ```

配置完成后**完全退出并重启 Codex**，开一个新对话即可开始使用（切勿把密钥粘贴到聊天框或提交进代码仓库）。

## 使用示例

- **文生图**：`用深空渡帮我画一条腾云驾雾的中国龙`
- **改图**：紧接着说 `把龙头换成中国红`（或附上本地图片要求修改）
- **文生视频**：`用深空渡生成一段 5 秒竖屏赛博朋克雨夜视频`
- **改视频**：紧接着说 `保持动作和运镜不变，把衣服换成红色`
