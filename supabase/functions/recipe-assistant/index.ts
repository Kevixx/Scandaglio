import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { withSupabase } from "@supabase/server";

interface ChatMessage {
  role: "system" | "user" | "assistant";
  content: string;
}

interface RequestPayload {
  messages?: ChatMessage[];
  model?: string;
  temperature?: number;
  max_tokens?: number;
}

const DEFAULT_AI_BASE_URL = "https://api.featherless.ai/v1";
const DEFAULT_AI_MODEL = "google/gemma-4-31B-it";

function resolveChatCompletionsUrl(rawBaseUrl: string): string {
  const trimmed = rawBaseUrl.trim().replace(/\/+$/, "");
  if (trimmed.endsWith("/chat/completions")) {
    return trimmed;
  }
  return `${trimmed}/chat/completions`;
}

function isLoopbackUrl(url: string): boolean {
  return (
    url.startsWith("http://127.0.0.1") ||
    url.startsWith("http://localhost") ||
    url.startsWith("http://[::1]")
  );
}

export default {
  fetch: withSupabase({ auth: "user" }, async (req) => {
    if (req.method !== "POST") {
      return Response.json(
        { error: "Method not allowed. Use POST." },
        { status: 405 },
      );
    }

    const baseUrl = Deno.env.get("AI_BASE_URL")?.trim() || DEFAULT_AI_BASE_URL;
    const apiKey = Deno.env.get("AI_API_KEY")?.trim() ?? "";
    const defaultModel = Deno.env.get("AI_MODEL")?.trim() || DEFAULT_AI_MODEL;

    const upstreamUrl = resolveChatCompletionsUrl(baseUrl);
    if (!apiKey && !isLoopbackUrl(upstreamUrl)) {
      return Response.json(
        {
          error:
            "AI_API_KEY secret is not configured in Supabase Edge Functions.",
        },
        { status: 503 },
      );
    }

    let payload: RequestPayload;
    try {
      payload = (await req.json()) as RequestPayload;
    } catch {
      return Response.json(
        { error: "Invalid JSON request body." },
        { status: 400 },
      );
    }

    if (!Array.isArray(payload.messages) || payload.messages.length === 0) {
      return Response.json(
        { error: "messages array is required." },
        { status: 400 },
      );
    }

    const model = payload.model?.trim() || defaultModel;
    const headers: Record<string, string> = {
      "Content-Type": "application/json",
      Accept: "application/json",
    };
    if (apiKey) {
      headers.Authorization = `Bearer ${apiKey}`;
    }
    if (upstreamUrl.includes("openrouter.ai")) {
      headers["HTTP-Referer"] = "https://github.com/Kevixx/Scandaglio";
      headers["X-Title"] = "Scandaglio";
    }

    const upstreamBody: Record<string, unknown> = {
      model,
      messages: payload.messages,
      temperature:
        typeof payload.temperature === "number" ? payload.temperature : 0.3,
    };
    if (typeof payload.max_tokens === "number") {
      upstreamBody.max_tokens = payload.max_tokens;
    }

    try {
      const upstream = await fetch(upstreamUrl, {
        method: "POST",
        headers,
        body: JSON.stringify(upstreamBody),
      });
      const text = await upstream.text();
      return new Response(text, {
        status: upstream.status,
        headers: {
          "Content-Type":
            upstream.headers.get("content-type") ?? "application/json",
        },
      });
    } catch (error) {
      const detail = error instanceof Error ? error.message : String(error);
      return Response.json(
        { error: `Failed to reach upstream AI provider: ${detail}` },
        { status: 502 },
      );
    }
  }),
};
