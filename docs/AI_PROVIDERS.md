# AI Providers & Models Guide for Scandaglio (`US-308`)

Scandaglio's **AI Recipe Assistant** speaks the standard **OpenAI Chat Completions API** (`POST <base_url>/chat/completions`), so you can test and swap providers or models in seconds from **Settings → AI recipe assistant** without changing code.

Every recipe drafted by the AI opens directly inside the normal **Recipe Editor** (`New recipe`), where you can adjust quantities, swap units, fix wholesale prices, and inspect live food cost before saving.

---

## Quick comparison

| Provider | Free tier? | Base URL | Good starter models for recipes | Best for |
| --- | --- | --- | --- | --- |
| **Google Gemini (AI Studio)** | **Yes (generous free tier)** | `https://generativelanguage.googleapis.com/v1beta/openai` | `gemini-2.5-flash` (fast), `gemini-2.5-pro` | **Best overall free cloud option** — strong Italian & English culinary knowledge and clean JSON |
| **Groq** | **Yes (free tier w/ rate limits)** | `https://api.groq.com/openai/v1` | `llama-3.3-70b-versatile`, `llama-3.1-8b-instant` | **Fastest responses** (sub-second drafts), great for rapid iteration |
| **OpenRouter** | **Yes (`:free` models)** | `https://openrouter.ai/api/v1` | `openrouter/free`, `meta-llama/llama-3.3-70b-instruct:free`, `google/gemma-3-27b-it:free` | **Testing many models with one API key** |
| **Featherless.ai** | Trial tokens on signup (then credits / flat monthly) | `https://api.featherless.ai/v1` | `google/gemma-4-31B-it` (**default**), `deepseek-ai/DeepSeek-V4.1-Flash`, `Qwen/Qwen4-35B-A3B` | **Scandaglio Cloud AI default** — fast (~8 s), ~\$0.0005/recipe (~47k recipes per \$25), strong Italian & English JSON |
| **Hugging Face Router** | **Yes (monthly free credits)** | `https://router.huggingface.co/v1` | `Qwen/Qwen2.5-72B-Instruct:fastest`, `meta-llama/Llama-3.3-70B-Instruct:fastest` | Trying open-weights HF models with `:fastest` / `:cheapest` routing |
| **Ollama (Local / Tailscale)** | **100% free & unlimited** | `http://127.0.0.1:11434/v1` | `qwen2.5:7b`, `qwen3:8b`, `gemma3:12b`, `llama3.1:8b` | **Zero API cost, 100% private, works offline** (and reachable from iPhone/Mac via Tailscale) |
| **Scandaglio Cloud AI (Supabase Edge)** | Built-in for signed-in users | Built-in (`<project>/functions/v1/recipe-assistant`) | Defaults to Featherless `google/gemma-4-31B-it` (overridable via Supabase `AI_BASE_URL` / `AI_MODEL` secrets) | **Zero setup for normal users** across iPhone, MacBook & Linux — no API key needed on devices |

---

## Recommendations by use case

### 1. Fastest zero-cost start (cloud): **Google Gemini** or **Groq**
- **Google Gemini (`gemini-2.5-flash`)** gives the most reliable structured JSON and realistic Italian/European ingredient quantities & pricing on a permanent free tier (create a free key at [aistudio.google.com](https://aistudio.google.com/apikey)).
- **Groq (`llama-3.3-70b-versatile`)** is virtually instantaneous (~1 s) and also free to start at [console.groq.com](https://console.groq.com/keys).

### 2. Testing lots of open models with one key: **OpenRouter** or **Featherless.ai**
- **OpenRouter** lets you switch between `openrouter/free`, Llama, Gemma, Qwen, and Mistral models using a single key from [openrouter.ai/keys](https://openrouter.ai/keys). Append `:free` to keep cost at zero.
- **Featherless.ai** exposes tens of thousands of Hugging Face models over `https://api.featherless.ai/v1`. You can paste any live Featherless model ID into **Settings → Model ID** (or set `AI_MODEL` in Supabase Secrets to switch all users at once).
  - Live-benchmarked recipe-costing picks on Featherless:
    - **`google/gemma-4-31B-it`** (**default**) — ~8 s, ~\$0.0005/recipe (~47,000 recipes per \$25), crisp Italian & English pantry names and strict JSON compliance
    - **`deepseek-ai/DeepSeek-V4.1-Flash`** — ~6.6 s, ~\$0.0018/recipe, very strong Italian culinary detail
    - **`Qwen/Qwen4-35B-A3B`** — ~18 s, ~\$0.0006/recipe, rich multi-ingredient recipes

### 3. Multi-provider open weights: **Hugging Face Inference Providers**
- Endpoint: `https://router.huggingface.co/v1` with a Hugging Face User Access Token (`hf_...` with Inference permission).
- Append `:fastest` or `:cheapest` (or a specific provider like `:novita`, `:together`, `:groq`) to any supported Hub model ID, e.g. `Qwen/Qwen2.5-72B-Instruct:fastest`.

### 4. Completely free & private (Omarchy GPU / CPU): **Ollama**
No API key required. On Omarchy:

```bash
# Install & start Ollama (if not installed)
omarchy pkg add ollama
systemctl enable --now ollama

# Pull a fast, JSON-reliable model (~4.7 GB)
ollama pull qwen2.5:7b
# Or stronger (needs ~8–10 GB VRAM):
ollama pull gemma3:12b
```

Then in Scandaglio **Settings → AI recipe assistant**:
- **Provider:** `Ollama (Local / Tailscale)`
- **Endpoint URL:** `http://127.0.0.1:11434/v1`
- **Model ID:** `qwen2.5:7b`

> **Using Omarchy's Ollama from your iPhone or MacBook over Tailscale:**
> Bind Ollama to listen on your Tailscale interface (`OLLAMA_HOST=0.0.0.0:11434`), then set the **Endpoint URL** on your iPhone/MacBook to `http://<omarchy-tailscale-ip>:11434/v1` (for example `http://100.82.230.107:11434/v1`). No cloud keys, zero cost!

### 5. Built-in Cloud AI (default for all signed-in users): **Supabase Edge Endpoint**
Scandaglio includes a hosted Edge Function at [`supabase/functions/recipe-assistant/index.ts`](../supabase/functions/recipe-assistant/index.ts) that verifies your signed-in Supabase account JWT and relays requests to **Featherless.ai (`google/gemma-4-31B-it`)** by default using server-side secrets (so your provider API key never lives inside the mobile/desktop app and regular users never need an API key).

Configure Edge Function secrets in **Supabase Dashboard → Edge Functions → Secrets**:

| Secret name | Default / Example value |
| --- | --- |
| `AI_API_KEY` **(required)** | your Featherless (or other provider) API key |
| `AI_BASE_URL` *(optional override)* | defaults to `https://api.featherless.ai/v1` (change anytime to Gemini / Groq / OpenRouter / HF) |
| `AI_MODEL` *(optional override)* | defaults to `google/gemma-4-31B-it` (change anytime without rebuilding apps) |

Whenever Supabase is configured, **Scandaglio Cloud AI** is selected automatically — users just sign in and tap **AI draft**. Power users can still enter a different **Model override** or switch to another provider in **Settings → AI recipe assistant** anytime.

---

## Optional: Other OpenAI-compatible providers (`Custom`)

Select **Custom OpenAI-compatible** in Settings and paste the Base URL + Model ID:

- **Cerebras** (very fast free tier): `https://api.cerebras.ai/v1` · `llama-3.3-70b`
- **Mistral La Plateforme** (free Experiment tier): `https://api.mistral.ai/v1` · `mistral-small-latest`
- **LM Studio** (local desktop): `http://127.0.0.1:1234/v1` · your loaded model ID
- **DeepSeek**: `https://api.deepseek.com/v1` · `deepseek-chat`
