import { readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { Type } from "typebox";

const API_BASE = "https://context7.com/api/v2";

function readEnvValue(name: string) {
  if (process.env[name]) return process.env[name];

  try {
    const text = readFileSync(join(homedir(), ".pi", "agent", ".env"), "utf8");
    for (const line of text.split(/\r?\n/)) {
      const match = line.trim().match(/^(?:export\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$/);
      if (!match || match[1] !== name) continue;
      const value = match[2].trim().replace(/\s+#.*$/, "");
      return value.replace(/^(['"])(.*)\1$/, "$2");
    }
  } catch {
    // Report the missing key when the API is called.
  }
}

function apiKey() {
  const key = readEnvValue("CONTEXT7_API_KEY");
  if (!key) throw new Error("Missing CONTEXT7_API_KEY in the environment or ~/.pi/agent/.env");
  return key;
}

async function request(path: string, params: Record<string, string | boolean | undefined>, signal?: AbortSignal) {
  const url = new URL(`${API_BASE}${path}`);
  for (const [name, value] of Object.entries(params)) {
    if (value !== undefined) url.searchParams.set(name, String(value));
  }

  const response = await fetch(url, {
    headers: { Authorization: `Bearer ${apiKey()}` },
    signal,
  });
  const body = await response.text();
  if (!response.ok) throw new Error(`Context7 returned ${response.status}: ${body}`);

  const contentType = response.headers.get("content-type") ?? "";
  return contentType.includes("application/json") ? JSON.stringify(JSON.parse(body), null, 2) : body;
}

function errorMessage(error: unknown) {
  return error instanceof Error ? error.message : String(error);
}

export default function (pi: ExtensionAPI) {
  pi.registerTool({
    name: "context7_search",
    label: "Context7 Search",
    description: "Find the best Context7 library IDs for a package, framework, SDK, API, CLI, or service.",
    promptSnippet: "Resolve technology names to current Context7 library IDs.",
    promptGuidelines: [
      "Use context7_search first for documentation questions about libraries, frameworks, SDKs, APIs, CLI tools, and cloud services, including popular technologies such as Svelte, Next.js, React, and Cloudflare.",
      "Search the repository first when the answer depends on local code; use web search when Context7 has no useful match or broader/current information is needed.",
    ],
    parameters: Type.Object({
      libraryName: Type.String({ description: "Technology or package name, such as Svelte or Next.js." }),
      query: Type.String({ description: "The user's original question or task for relevance ranking." }),
      fast: Type.Optional(Type.Boolean({ description: "Skip reranking for lower latency. Defaults to false." })),
    }),
    async execute(_id, params, signal, onUpdate) {
      try {
        onUpdate?.({ content: [{ type: "text", text: `Searching Context7 for ${params.libraryName}…` }], details: undefined });
        const text = await request("/libs/search", params, signal);
        return { content: [{ type: "text", text }], details: { libraryName: params.libraryName } };
      } catch (error) {
        const message = errorMessage(error);
        return { content: [{ type: "text", text: message }], details: { error: message }, isError: true };
      }
    },
  });

  pi.registerTool({
    name: "context7_docs",
    label: "Context7 Documentation",
    description: "Retrieve current, query-focused documentation and code examples for a Context7 library ID.",
    promptSnippet: "Pull current documentation for a resolved Context7 library ID.",
    promptGuidelines: [
      "Call context7_search before context7_docs unless the exact Context7 library ID is already known.",
      "Prefer context7_docs over general web search for implementation, setup, configuration, and API questions about supported technologies; fall back to repository search or web search when its results are absent or insufficient.",
    ],
    parameters: Type.Object({
      libraryId: Type.String({ description: "Resolved Context7 ID, such as /sveltejs/svelte or /vercel/next.js." }),
      query: Type.String({ description: "Specific documentation question or implementation task." }),
      fast: Type.Optional(Type.Boolean({ description: "Skip reranking for lower latency. Defaults to false." })),
    }),
    async execute(_id, params, signal, onUpdate) {
      try {
        onUpdate?.({ content: [{ type: "text", text: `Pulling Context7 docs for ${params.libraryId}…` }], details: undefined });
        const text = await request("/context", { ...params, type: "txt" }, signal);
        return { content: [{ type: "text", text }], details: { libraryId: params.libraryId } };
      } catch (error) {
        const message = errorMessage(error);
        return { content: [{ type: "text", text: message }], details: { error: message }, isError: true };
      }
    },
  });

  pi.registerCommand("ctx7", {
    description: "Send a query directly to Context7 (usage: /ctx7 <library> | <question>)",
    handler: async (args, ctx) => {
      const input = args.trim();
      if (!input) {
        ctx.ui.notify("Usage: /ctx7 <library> | <question>", "warning");
        return;
      }

      const [libraryName, question = input] = input.split(/\s*\|\s*/, 2);
      try {
        ctx.ui.notify(`Searching Context7 for ${libraryName}…`, "info");
        const searchText = await request("/libs/search", { libraryName, query: question });
        const search = JSON.parse(searchText) as { results?: Array<{ id?: string }> };
        const libraryId = search.results?.[0]?.id;
        if (!libraryId) throw new Error(`No Context7 library found for “${libraryName}”`);

        const docs = await request("/context", { libraryId, query: question, type: "txt" });
        pi.sendMessage({ customType: "context7", content: docs, display: true, details: { libraryId, question } });
      } catch (error) {
        ctx.ui.notify(errorMessage(error), "error");
      }
    },
  });
}
