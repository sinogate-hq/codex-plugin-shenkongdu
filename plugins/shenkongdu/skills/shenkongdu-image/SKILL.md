---
name: shenkongdu-image
description: Generate or edit images using 深空渡's domestic image API through its configured MCP server. Use when the user asks Codex to create or modify an image with 深空渡.
---

# 深空渡 image generation

Use the `shenkongdu` MCP server (remote endpoint `https://shenkongdu.com/mcp`, authenticated with `SHENKONGDU_API_KEY`). This Skill must use only the 深空渡 domestic endpoint. Do not switch to the SinoGate overseas service. For first-use setup, see the "First-use setup and recovery" section below.

## Check the MCP connection first

At the start of each image task, before model discovery or generation, confirm that the `shenkongdu` server exposes `sinogate_list_models`, `sinogate_generate_image`, and `sinogate_edit_image`. The remote endpoint has no npm package pin, so there is no version to compare; the live tool list and model list are the check. Continue to model discovery only when those tools are available.

## Select the image workflow

- For text-to-image, use `sinogate_generate_image`.
- For editing a supplied image, use `sinogate_edit_image`. It accepts a public HTTPS image URL or a data URL; classic mask inpainting is not supported. When editing an image that was just generated or edited in this conversation (still within its 24h validity), **pass the exact HTTPS `url` returned by the previous MCP call directly**—do NOT read the local saved PNG back into a giant base64 data URL (streaming megabytes of base64 into a tool call is very slow). Use a data URL only for local/attached images that have no public HTTPS URL.
- Before generation, call `sinogate_list_models` with `modality: "image"` and check current capabilities and price. If you already checked `sinogate_list_models` earlier in the same conversation and are reusing the same model for a follow-up edit, reuse the known capabilities/price instead of calling `sinogate_list_models` again. Use the live tool schema for exact options; do not invent model-specific fields.
- If the user names a model, use it if it is available and supports the requested output. If they do not name one, show up to four suitable live models, preselect the model returned in `recommended_default` by `sinogate_list_models` (when present and compatible), and ask the user to accept it or choose another. Include the main tradeoffs, prices, and a brief speed/route note distinguishing overseas-hosted models (such as `dola-*` / Seedream: strong detail, but generation or download from mainland China can be slower) from domestic-node models (such as `qwen-image-*` / `z-image-*`: faster generation and local download); wait for the user's choice before generating. If `recommended_default` is unavailable or incompatible with the request, explain and offer suitable options instead of silently substituting.

## Prepare and submit

- Turn the user's brief into a clear prompt while preserving requested subject, style, composition, and any exact text. Ask only for missing choices that materially affect the result or price.
- Default to one image. Check model support before requesting multiple variants, a particular size, or an aspect ratio.
- Size values must be the exact values declared in the selected model's `image_options.sizes` from `sinogate_list_models` (for Seedream models these are `2K` and `4K`). Pass them unchanged. If the tool rejects a declared value, report the rejection to the user and wait for their instruction. Do not convert it to a pixel size such as `2048x2048` or pick a different size on your own.
- In the model-choice prompt, show the proposed prompt, model, output size/aspect ratio, image count, and available price estimate. Make the choices explicit but concise: the user can accept the suggested defaults or change the model, size/aspect ratio, or count before generation. Use only size/aspect/count options supported by the selected model; do not invent a menu from another model's capabilities. If the model's selectable options are not documented, show the backend's known default and ask before using any explicitly requested unsupported or unverified value. Default to one image and the model's documented default size/aspect when the user does not specify. If the user omitted the model, wait for their model choice/default acceptance before submitting even when they directly asked for an image. If they named a compatible model and parameters/cost are clear, their direct request authorizes one submission. If price is missing or may materially exceed the user's expectation, ask before submitting.
- For edits from a local or attached image (no public HTTPS URL), read only the image the user selected and pass it as a data URL. If the local image is larger than ~512 KB, compress/downscale it locally to a ~150–350 KB JPEG (e.g. max 1536 px long edge, quality 85) before base64-encoding so the tool call stays fast. Do not pass a local path as if it were a remote URL, upload unrelated files, or disclose API keys. Tell the user that the selected image is sent to 深空渡 for editing.
- For a fresh MCP-returned HTTPS URL (from an earlier turn in this conversation) or a user-provided HTTPS image URL, pass the exact original URL directly without retyping, truncating, URL-encoding, or altering its path/query string, and do not echo signed URLs in the response. Only fall back to downloading and passing a compressed data URL if the upstream explicitly rejects fetching that URL.

## Save and return the image

- Request URL output when practical to avoid putting large base64 data in context. MCP image URLs are temporary, so download the result promptly. If the MCP returns an image content block directly, display it inline.
- Save to the user's requested path or `outputs/shenkongdu-images/` in the current workspace. Use a descriptive filename and never overwrite an existing file without approval.
- For a returned URL, use the exact HTTPS URL from the MCP response; do not manually retype or alter signed query parameters. Do not forward the API Authorization header to the download host. For base64 output, decode it directly to the requested image file without printing the payload.
- Download with `curl.exe -fsSL --connect-timeout 10 --max-time 30 -o "<target>" "<url>"` on Windows (or `curl -fsSL --connect-timeout 10 --max-time 30 -o "<target>" "<url>"` on macOS/Linux). Do not use PowerShell `Invoke-WebRequest` (it frequently stalls on proxy/TLS handshakes).
- Downloading a generated image URL always needs outbound network access: when running in a network-restricted sandbox, request network permission upfront on the download command instead of running a doomed offline attempt first. Keep the download step quiet—do not narrate sandbox retries or "waiting for network" progress updates in chat.
- If the download fails or hits the 30-second timeout, retry the exact original URL at most once on a transient error; never submit another generation request just to recover a preview or file.
- If the image was generated but still cannot be saved locally, briefly state that local saving failed and immediately render the temporary HTTPS image URL inline with Markdown image syntax when the app permits remote previews; also provide a clickable link as a fallback and state its expiry if known. Do not return only a text link when inline preview is possible. Never switch to browser or desktop UI to download it unless the user explicitly asks.
- When an overseas-hosted model (e.g. `dola-*` / Seedream) is noticeably slow or times out during local download, add a brief one-line tip at the end of the reply explaining that overseas-hosted models can be slower from mainland China and that domestic-node models (such as Qwen Image 3.0 or Z Image Turbo) are available for faster generation and download.
- After a successful save, verify the file exists and is nonempty, then show the image inline using its absolute local path and provide the saved path.
- If generation or editing fails, report the returned status, error code, `error.detail` when present, and message in plain language. Distinguish a failed generation/edit from a successful result whose download/save failed. Do not guess a cause or claim a charge/refund unless the API confirms it; otherwise state that the detail is unavailable. For `invalid_input_image` or an upstream image-download error, do not resubmit the unchanged URL. If the source bytes are available, explain that a data-URL submission may avoid URL-fetch or transcription problems and wait for the user's instruction before another potentially billable request. Do not retry or silently generate a replacement.

## First-use setup and recovery

The video Skill and this Skill share the same `shenkongdu` MCP server, provided by this plugin. Do not add a second server. If image tools are missing:

- First check whether `SHENKONGDU_API_KEY` exists in the user's system environment (Windows user/machine env var, or macOS/Linux shell profile) without displaying its value.
- If `SHENKONGDU_API_KEY` is missing, give the user a concise, copy-pasteable 3-step guide (showing only the steps for their OS):
  1. Get a key at `https://shenkongdu.com/app/keys` (starts with `skd-`).
  2. Save the key locally (never paste the key into chat; always include the exact shortcut—do not omit it):
     - **Windows (preferred — masked popup, no key in command history)**: resolve `scripts/windows-key-entry.ps1` from this Skill's directory to an absolute path, and tell the user to press `Win + R`, paste and run:
       `powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "<absolute path to scripts/windows-key-entry.ps1>"`
       Then paste the key into the masked popup and click **保存**. (Do NOT launch this script from Codex's sandboxed shell—sandboxed processes may be denied writing Windows user environment variables.) If the popup fails, fall back to `Win + R` → `cmd` → `setx SHENKONGDU_API_KEY "skd-your-key"`.
     - **macOS**: press `Command + Space`, search `Terminal`, press Enter, then paste and run: `echo 'export SHENKONGDU_API_KEY="skd-your-key"' >> ~/.zshrc && source ~/.zshrc`
     - **Linux**: open Terminal and run: `echo 'export SHENKONGDU_API_KEY="skd-your-key"' >> ~/.bashrc && source ~/.bashrc` (use `~/.zshrc` for zsh)
  3. Fully quit and restart Codex, then open a new conversation and continue without making the user repeat their request.
- If the key is already set in the system environment but absent from the current Codex process, ask the user to fully restart Codex once.
- If the key is present in the process and tools are still missing, verify that `https://shenkongdu.com/mcp` responds and exposes `sinogate_generate_image` and `sinogate_edit_image` before blaming a stale conversation.
- Never ask the user to paste an API key into chat. If a key appears in chat or an image, treat it as exposed: advise revoking it at `https://shenkongdu.com/app/keys` and creating a replacement locally.
