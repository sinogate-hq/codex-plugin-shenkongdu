---
name: shenkongdu-video
description: Generate, edit, track, and download videos through 深空渡's domestic API. Use when the user asks Codex to create, edit, or retrieve a video with 深空渡; uses the server-recommended default model unless the user chooses another.
---

# Shenkongdu Video

Use the `shenkongdu` MCP server (remote endpoint `https://shenkongdu.com/mcp`, authenticated with `SHENKONGDU_API_KEY`) to create and retrieve videos through 深空渡's domestic API. The Skill coordinates the workflow; the MCP server provides API access. For one-time setup, see the "First-use setup" section below.

## Check the MCP connection first

At the start of each video task, before listing models or preparing a submission, confirm that the `shenkongdu` server exposes the `sinogate_*` video tools. The remote endpoint has no npm package pin, so there is no version to compare; the live tool list is the check.

- For model options, check whether `sinogate_list_models` returns `video_options`. A reachable server does not by itself prove the metadata is present.
- If `video_options` is missing, follow the rule in "Before submitting" below.

## First-use setup

If the `sinogate_*` tools are missing when the user asks for a 深空渡 video:

- Check whether `SHENKONGDU_API_KEY` exists in the user's system environment (Windows user/machine environment variable, or macOS/Linux shell profile), without displaying its value. If it is missing, give the user a concise, copy-pasteable 3-step guide (showing only the steps for their OS):
  1. Get a key at `https://shenkongdu.com/app/keys` (starts with `skd-`).
  2. Save the key locally (never paste the key into chat; always include the exact shortcut—do not omit it):
     - **Windows (preferred — masked popup, no key in command history)**: resolve `scripts/windows-key-entry.ps1` from this Skill's directory to an absolute path, and tell the user to press `Win + R`, paste and run:
       `powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "<absolute path to scripts/windows-key-entry.ps1>"`
       Then paste the key into the masked popup and click **保存**. (Do NOT launch this script from Codex's sandboxed shell—sandboxed processes may be denied writing Windows user environment variables.) If the popup fails, fall back to `Win + R` → `cmd` → `setx SHENKONGDU_API_KEY "skd-your-key"`.
     - **macOS**: press `Command + Space`, search `Terminal`, press Enter, then paste and run: `echo 'export SHENKONGDU_API_KEY="skd-your-key"' >> ~/.zshrc && source ~/.zshrc`
     - **Linux**: open Terminal and run: `echo 'export SHENKONGDU_API_KEY="skd-your-key"' >> ~/.bashrc && source ~/.bashrc` (use `~/.zshrc` for zsh)
  3. Fully quit and restart Codex, then open a new conversation and continue without making the user repeat their request.
  If a key appears in chat or an image, treat it as exposed: advise revoking it at `https://shenkongdu.com/app/keys` and creating a replacement locally.
- If the key is set in the system environment but absent from the current Codex process, ask the user to fully restart Codex once. Do not claim the MCP is ready until `sinogate_*` tools are available; then continue the user's request without making them repeat it.
- If the key is present and the tools are still absent, do not immediately ask for a new conversation. First verify that the MCP server actually responds and completes a tools handshake against `https://shenkongdu.com/mcp`. Inspect the error before blaming a stale conversation tool catalog.
- Only after the MCP server responds and exposes the expected tools should a missing tool catalog be treated as a stale conversation; then ask the user to open a new Codex conversation and continue without making them repeat the request.
- Never store the key in the project or Skill.

## Before submitting

- Use `sinogate_list_models` to find available video models and current public pricing. Choose a model only after checking its live capabilities against the requested duration, aspect ratio, resolution, and input type.
- Read the selected model's `video_options` from `sinogate_list_models`. Validate `duration` against `video_options.durations`, `ratio` against `video_options.ratios`, and `resolution` against `video_options.resolutions`. Use only values declared for that model; never borrow options from another model. In particular, use `21:9` only when that model explicitly declares it.
- `pricing.billing_expr` describes price bands only; do not infer generation support from it. If an option list or field is absent, do not guess or transfer another model's values.
- If `video_options` exists but a specific list (`durations`, `ratios`, or `resolutions`) is missing, do not infer that list or borrow it from another model. For a parameter the user left unspecified, omit it only when the backend has a documented default. If the user explicitly requested a value whose support cannot be verified, explain the gap and ask before submitting.
- When the user has not chosen a resolution, omit `resolution` and let the backend select the model's highest available tier. If the user selects one, pass it only when it appears in that model's `video_options.resolutions`.
- If `video_options` is absent, tell the user it is missing. Proceed once using only the user's explicit parameter choices and backend defaults for omitted fields; do not borrow values from another model. If the API rejects a parameter, use the allowed values returned in `error.detail` to prepare corrected parameters and ask before a new submission.
- If the user names a model, honor it when available and compatible. If they do not name one, show up to four live models compatible with the requested video, preselect the model returned in `recommended_default` by `sinogate_list_models` (when present and compatible), and ask the user to accept it or choose another. Include the important tradeoffs, prices, and a brief speed/route note distinguishing overseas-hosted models (such as `dreamina-*` / Seedance: strong quality, but generation or download from mainland China can be slower) from domestic-node models (such as `wan*`: faster generation and download); do not submit until the user accepts or selects a model. If `recommended_default` is unavailable or incompatible, explain and offer the closest options rather than silently substituting.
- In the same choice prompt, show the proposed duration, aspect ratio, resolution behavior (explicit option or backend-selected highest tier), audio setting, and estimate. When `video_options` exists, include the selected model's supported duration, ratio, and resolution options. Let the user adjust these before submission. Do not make the choice prompt long or list models that cannot handle the request.
- Turn the user's brief into a concise video prompt. Ask only for missing choices that materially change the output or cost. For image-to-video, `image_url` accepts either a base64 data URL (up to 20 MB, preferred for local/attached images) or a publicly reachable HTTPS URL; do not assume a local path is reachable remotely.
- For **video editing / follow-up modifications** (such as changing clothing, colors, background, or style of a video just generated in this conversation, or editing a public HTTPS MP4 URL): use `reference_videos` on a multimodal video model (e.g., Seedance 2.0 or Wan 3.0) and refer to the input clip as `视频1` / `Video 1` in the prompt (for example, `保持视频1的人物动作和运镜不变，把她的衣服换成红色`). Reuse the fresh temporary HTTPS `url` returned by `sinogate_get_video_status` / `sinogate_download_video` directly in `reference_videos`—do not extract a still frame to fake an edit unless the chosen model rejects `reference_videos`. Do not combine `reference_videos` with `image_url` (first/last frame); you may combine `reference_videos` with `extra.reference_images` when the user also supplies a reference image.
- For models that support audio generation, default to audio on unless the user explicitly asks for a silent video. For models with audio enabled by default (such as Seedance), leave audio enabled unless the user asks for no sound, and pass `extra: { "audio": false }` only when they explicitly request a silent video. For other models, check their current audio defaults and supported controls.
- Audio on means the model may generate scene-matched sound. Do not add a separate music, soundtrack, lyrics, artist, or sound-effects instruction unless the user asks for it. State that audio is enabled in the pre-submission summary when the model supports it.
- State the model, duration, resolution, aspect ratio, audio setting, prompt, and available price estimate before submission. If the user omitted the model, wait for their model choice/default acceptance before submitting even when they directly asked for a video. If they named a compatible model and the parameters and cost are clear, their direct request authorizes one submission. If price is unavailable or could materially exceed their expectation, ask before submitting.
- Save to the requested path, or use `outputs/seedance/` in the current workspace. Never overwrite an existing file without the user's approval.

## Submit and retrieve

1. Call `sinogate_submit_video` once with the selected model and confirmed parameters. Use the tool's supported fields; do not invent model-specific fields. Preserve the returned job ID and report it.
2. Poll the same job with `sinogate_get_video_status` at a measured interval until it succeeds or reaches a terminal state. Stop after 10 minutes and give the user the job ID so they can resume later. Do not silently submit a replacement.
3. If a submission times out before returning a job ID, call `sinogate_list_videos` to look for the recent job before considering any retry. Never resubmit an ambiguous request without the user's approval; use an idempotency key if the tool supports it.
4. On success, call `sinogate_download_video`, then save the returned video to the destination. If the tool returns a temporary `content_url` or `url`, use the exact HTTPS URL and do not forward the API Authorization header to that URL. If the MCP returns a video content block directly, display it inline.
5. Report the final file path and job ID. For `failed`, `expired`, or `cancelled`, report `error.detail` first when present, then the error code/message, terminal status, and upstream request/trace ID; state whether the error came from the gateway or upstream when known. Translate returned evidence without guessing. If no cause was returned, say the provider did not give a detailed reason. Report charge/refund status only when the API confirms it; otherwise mark it unknown. For `OutputAudioSensitiveContentDetected.PolicyViolation`, explain that generated audio was rejected; do not characterize it as a prompt violation without evidence. If `error.retryable` is `false`, do not automatically resubmit: correct invalid parameters from the returned allowed values, show the correction, and ask before submitting again. If it is `true`, ask before any resubmission to avoid duplicate work or charges. Never retry blindly. Cancel only when the user asks.
6. Download the generated video with `curl.exe -fsSL --connect-timeout 15 --max-time 90 -o "<target>" "<url>"` on Windows (or `curl -fsSL --connect-timeout 15 --max-time 90 -o "<target>" "<url>"` on macOS/Linux); do not use PowerShell `Invoke-WebRequest`. When running in a network-restricted sandbox, request network permission upfront on the download command instead of running a doomed offline attempt first, and keep the download step quiet (do not narrate sandbox retries or "waiting for network" status updates in chat). For transient download failures, retry the exact original URL at most once. Never submit another generation job just to recover a preview or local file. If the video was generated but still cannot be saved locally, briefly state that local saving failed and render the temporary HTTPS video URL inline with Markdown image syntax when the app permits remote previews; also provide a clickable link as a fallback and state its expiry if known. Do not return only a text link when inline preview is possible. Do not use the user's browser or desktop UI to download or open it unless they explicitly ask. When an overseas-hosted model (e.g. `dreamina-*` / Seedance) is noticeably slow or times out during download, add a brief one-line tip at the end noting that overseas-hosted models can be slower from mainland China and domestic-node models (such as Wan 3.0) are faster.

## Available 深空渡 tools

Use the connected tool descriptions for exact input schemas. The shared adapter currently names its tools `sinogate_list_models`, `sinogate_submit_video`, `sinogate_get_video_status`, `sinogate_list_videos`, `sinogate_cancel_video`, and `sinogate_download_video`; for this Skill, connect them only to 深空渡 through the `shenkongdu` server at `https://shenkongdu.com/mcp`.

If those tools are unavailable, do not pretend the service is connected and do not ask the user to paste an API key into chat. Point them to the one-time setup instructions above, then continue when the server is available.
