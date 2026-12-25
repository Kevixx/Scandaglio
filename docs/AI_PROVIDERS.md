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
| **Featherless.ai** | Trial tokens on signup (then flat monthly / PAYG) | `https://api.featherless.ai/v1` | `Qwen/Qwen2.5-32B-Instruct`, `meta-llama/Llama-3.3-70B-Instruct`, `mistralai/Mistral-Small-24B-Instruct-2501` | **Huge catalog (50k+ Hugging Face checkpoints)** and flat-rate chat plan |
| **Hugging Face Router** | **Yes (monthly free credits)** | `https://router.huggingface.co/v1` | `Qwen/Qwen2.5-72B-Instruct:fastest`, `meta-llama/Llama-3.3-70B-Instruct:fastest` | Trying open-weights HF models with `:fastest` / `:cheapest` routing |
| **Ollama (Local / Tailscale)** | **100% free & unlimited** | `http://127.0.0.1:11434/v1` | `qwen2.5:7b`, `qwen3:8b`, `gemma3:12b`, `llama3.1:8b` | **Zero API cost, 100% private, works offline** (and reachable from iPhone/Mac via Tailscale) |
| **Supabase Edge Endpoint** | Free tier (500k invocations/mo) | Built-in (`<project>/functions/v1/recipe-assistant`) | Whatever `AI_MODEL` secret you set on Supabase | **Shared key across iPhone, MacBook & Linux** without putting API keys on every device |

---

## Recommendations by use case

### 1. Fastest zero-cost start (cloud): **Google Gemini** or **Groq**
- **Google Gemini (`gemini-2.5-flash`)** gives the most reliable structured JSON and realistic Italian/European ingredient quantities & pricing on a permanent free tier (create a free key at [aistudio.google.com](https://aistudio.google.com/apikey)).
- **Groq (`llama-3.3-70b-versatile`)** is virtually instantaneous (~1 s) and also free to start at [console.groq.com](https://console.groq.com/keys).

### 2. Testing lots of open models with one key: **OpenRouter** or **Featherless.ai**
- **OpenRouter** lets you switch between `openrouter/free`, Llama, Gemma, Qwen, and Mistral models using a single key from [openrouter.ai/keys](https://openrouter.ai/keys). Append `:free` to keep cost at zero.
- **Featherless.ai** exposes tens of thousands of Hugging Face models over `https://api.featherless.ai/v1`. New accounts include a free token trial; if you already have a Featherless subscription, you can paste any Hugging Face model repo ID into the **Model ID** field in Settings.
  - Good recipe-costing picks on Featherless:
    - `Qwen/Qwen2.5-32B-Instruct` — very reliable JSON + strong metric unit math
    - `meta-llama/Llama-3.3-70B-Instruct` — natural culinary phrasing in English & Italian
    - `mistralai/Mistral-Small-24B-Instruct-2501` — crisp European/Italian culinary vocabulary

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

### 5. One shared cloud key for iPhone + Mac + Linux: **Supabase Edge Endpoint**
Scandaglio includes a ready-to-use Edge Function at [`supabase/functions/recipe-assistant/index.ts`](../supabase/functions/recipe-assistant/index.ts) that verifies your signed-in Supabase account JWT and relays requests to **any** OpenAI-compatible provider using server-side secrets (so your provider API key never lives inside the mobile/desktop app).

Set three Edge Function secrets in **Supabase Dashboard → Edge Functions → Secrets** (or via CLI):

| Secret name | Example value |
| --- | --- |
| `AI_BASE_URL` | `https://api.featherless.ai/v1` (or Gemini / Groq / OpenRouter / HF) |
| `AI_API_KEY` | your provider API key |
| `AI_MODEL` | `Qwen/Qwen2.5-32B-Instruct` (default if client doesn't specify one) |

Then in Scandaglio **Settings → AI recipe assistant**, pick **Supabase Edge Endpoint** (requires being signed in under **Account & cloud sync**). You can still type a different **Model ID** in Settings anytime to test another model on that same upstream provider without redeploying the function!

---

## Optional: Other OpenAI-compatible providers (`Custom`)

Select **Custom OpenAI-compatible** in Settings and paste the Base URL + Model ID:

- **Cerebras** (very fast free tier): `https://api.cerebras.ai/v1` · `llama-3.3-70b`
- **Mistral La Plateforme** (free Experiment tier): `https://api.mistral.ai/v1` · `mistral-small-latest`
- **LM Studio** (local desktop): `http://127.0.0.1:1234/v1` · your loaded model ID
- **DeepSeek**: `https://api.deepseek.com/v1` · `deepseek-chat`
