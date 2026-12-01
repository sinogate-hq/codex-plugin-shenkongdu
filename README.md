# 深空渡 Codex 插件（`shenkongdu`）

通过深空渡国内站远程 Streamable HTTP MCP（`https://shenkongdu.com/mcp`），在 Codex 中一键调用**图片生成 / 编辑**与**视频生成**能力（支持字节 Seedream / Seedance、通义万相 Wan 等官方直连模型）。无需本地安装 Node.js 或 `npx`。

## 包含内容

- **远程 MCP 配置**：`plugins/shenkongdu/.mcp.json`（连接 `https://shenkongdu.com/mcp`，通过环境变量 `SHENKONGDU_API_KEY` 进行 Bearer 鉴权）
- **生图 / 修图 Skill**：`plugins/shenkongdu/skills/shenkongdu-image/SKILL.md`
  - 默认推荐 Seedream 5.5，支持按模型目录声明的 `2K` / `4K` 规格生成、参考图编辑（base64 data URL 或公网 HTTPS URL）与自动落盘预览
- **视频生成 Skill**：`plugins/shenkongdu/skills/shenkongdu-video/SKILL.md`
  - 默认推荐 Seedance 2.0（默认开启同步音频），支持文生视频 / 图生视频（base64 data URL ≤ 20 MB 或公网 HTTPS URL）、自动轮询与下载保存

## 安装与配置

### 1. 获取 API Key
在深空渡控制台 [API Keys](https://shenkongdu.com/app/keys) 创建密钥（`skd-...`）。

### 2. 配置本机环境变量 `SHENKONGDU_API_KEY`

- **Windows**：按 `Win + R`，输入 `cmd` 回车，在打开的窗口里粘贴运行：
  ```bat
  setx SHENKONGDU_API_KEY "skd-your-key"
  ```
- **macOS**：按 `Command + 空格`，搜索 `终端`（Terminal）回车，粘贴运行：
  ```bash
  echo 'export SHENKONGDU_API_KEY="skd-your-key"' >> ~/.zshrc && source ~/.zshrc
  ```
- **Linux**：打开终端粘贴运行（zsh 用户改为 `~/.zshrc`）：
  ```bash
  echo 'export SHENKONGDU_API_KEY="skd-your-key"' >> ~/.bashrc && source ~/.bashrc
  ```

设置完成后**重启 Codex**，使新环境变量生效（切勿把密钥粘贴到聊天框或提交进代码仓库）。

### 3. 在 Codex 中启用插件
将本仓库作为本地插件市场（`.agents/plugins/marketplace.json`）加载，安装 `shenkongdu` 插件即可使用。

## 使用示例

- 生图：`用深空渡帮我生成一张 2K 的国风山水画`
- 修图：附上本地图片并说 `用深空渡把这张图的背景换成夜景`
- 视频：`用深空渡生成一段 5 秒的赛博朋克雨夜航拍视频`
