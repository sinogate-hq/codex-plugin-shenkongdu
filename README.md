# 深空渡 Codex 插件（`shenkongdu`）

通过深空渡国内站远程 Streamable HTTP MCP（`https://shenkongdu.com/mcp`），在 Codex 中一键调用**图片生成 / 编辑**与**视频生成 / 编辑**能力（官方直连多模型，人民币计费，模型目录与默认推荐由服务端实时同步）。无需本地安装 Node.js、`npx`，也无需手动配置 API Key 或环境变量。

## 包含内容

- **远程 MCP 配置**：`plugins/shenkongdu/.mcp.json`（连接 `https://shenkongdu.com/mcp`，通过 **OAuth 2.1 + PKCE** 自动发现并一键浏览器授权）
- **生图 / 修图 Skill**：`plugins/shenkongdu/skills/shenkongdu-image/SKILL.md`
  - 实时拉取可用图像模型、规格、线路与人民币报价；支持文生图与参考图编辑（自动复用对话内 HTTPS URL 或压缩本地大图），自动落盘并内联预览
- **视频生成 / 编辑 Skill**：`plugins/shenkongdu/skills/shenkongdu-video/SKILL.md`
  - 实时拉取可用视频模型、时长/分辨率/比例、音频与参考视频能力；支持文生视频、图生视频、基于原视频的二次编辑（`reference_videos`），自动轮询与下载保存

## 快速开始（2 步）

### 1. 在 Codex 中添加插件市场并安装插件

**添加插件市场**：在 Codex 插件页添加本仓库为 Marketplace，或通过 Codex CLI 执行：

```bash
codex plugin marketplace add sinogate-hq/codex-plugin-shenkongdu
```

**这一步只是把市场添加进来，还没有安装插件。**

**安装并启用 `shenkongdu`**：在插件目录里找到 **`shenkongdu`**，点击安装并启用。

### 2. 浏览器一键 OAuth 授权登录

启用插件（或在 Codex 中首次调用深空渡）时，Codex 会自动打开浏览器跳转到深空渡授权页：

1. 登录你的深空渡账号（若尚未注册，可直接在页面用邮箱验证码注册）；
2. 确认授权范围并点击 **「允许授权」**，浏览器提示完成后切回 Codex 即可直接使用。

> 授权完成后，深空渡控制台 [API Keys](https://shenkongdu.com/app/keys) 会自动生成一条名为 `MCP OAuth: Codex` 的记录，你可以随时查看调用记录、调整消费上限或一键撤销授权。切勿将任何令牌或密钥粘贴到聊天框中。

## 使用示例

- **文生图**：`用深空渡帮我画一条腾云驾雾的中国龙`
- **改图**：紧接着说 `把龙头换成中国红`（或附上本地图片要求修改）
- **文生视频**：`用深空渡生成一段 5 秒竖屏赛博朋克雨夜视频`
- **改视频**：紧接着说 `保持动作和运镜不变，把衣服换成红色`
