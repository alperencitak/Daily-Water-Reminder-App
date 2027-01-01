import Anthropic from "@anthropic-ai/sdk";
import { betaZodOutputFormat } from "@anthropic-ai/sdk/helpers/beta/zod";
import type { z } from "zod";
import { type Env, HttpError } from "./env";
import {
  ANALYSIS_INSTRUCTIONS,
  MEASURE_INSTRUCTIONS,
  PLAN_INSTRUCTIONS,
  SYSTEM_PROMPT,
} from "./prompts";
import {
  AnalysisReply,
  type AnalysisRequest,
  MeasureReply,
  type MeasureRequest,
  PlanReply,
  type PlanRequest,
  sanitizeAnalysis,
  sanitizeMeasure,
  sanitizePlan,
} from "./schemas";

type Output<S extends z.ZodType> = z.infer<S>;

function client(env: Env) {
  return new Anthropic({
    apiKey: env.ANTHROPIC_API_KEY,
    baseURL: env.ANTHROPIC_BASE_URL,
    timeout: 50_000,
    maxRetries: 1,
  });
}

async function ask<S extends z.ZodType>(
  env: Env,
  schema: S,
  options: {
    instructions: string;
    content: Anthropic.Beta.BetaContentBlockParam[];
    maxTokens: number;
    effort: "low" | "medium";
  },
): Promise<Output<S>> {
  let response;
  try {
    response = await client(env).beta.messages.parse(
      {
        model: env.MODEL,
        max_tokens: options.maxTokens,
        system: [
          { type: "text", text: SYSTEM_PROMPT },
          // Both parts are the same for every user, so they are cached together.
          { type: "text", text: options.instructions, cache_control: { type: "ephemeral" } },
        ],
        messages: [{ role: "user", content: options.content }],
        output_config: { effort: options.effort, format: betaZodOutputFormat(schema) },
        // If a safety classifier declines a harmless request, another model answers it.
        betas: ["server-side-fallback-2026-07-01"],
        fallbacks: "default",
      },
      // Retries included: the app gives up after 70 seconds and shows its own analysis.
      { signal: AbortSignal.timeout(60_000) },
    );
  } catch (e) {
    if (e instanceof Anthropic.RateLimitError) throw new HttpError(503, "busy");
    if (e instanceof Anthropic.APIConnectionError || e instanceof Anthropic.APIUserAbortError) {
      throw new HttpError(504, "ai_timeout");
    }
    if (e instanceof Anthropic.APIError && e.status !== undefined) {
      // Never forward the provider's message: it can describe our setup.
      console.error("anthropic", e.status, e.requestID);
      throw new HttpError(502, "ai_unavailable");
    }
    // Cut-short JSON surfaces here as a parse error.
    console.error("ai output", e instanceof Error ? e.name : "unknown");
    throw new HttpError(502, "ai_bad_output");
  }

  if (response.stop_reason === "refusal") throw new HttpError(422, "declined");
  if (response.stop_reason !== "end_turn" || response.parsed_output === null) {
    console.error("ai stop", response.stop_reason);
    throw new HttpError(502, "ai_bad_output");
  }
  return response.parsed_output as Output<S>;
}

const text = (value: string) => ({ type: "text" as const, text: value });
const tagged = (tag: string, value: unknown) => `<${tag}>\n${JSON.stringify(value)}\n</${tag}>`;

export async function analyse(
  env: Env,
  { data }: z.infer<typeof AnalysisRequest>,
): Promise<AnalysisReply> {
  const reply = await ask(env, AnalysisReply, {
    instructions: ANALYSIS_INSTRUCTIONS,
    content: [text(tagged("data", data))],
    maxTokens: 8000,
    effort: "medium",
  });
  return sanitizeAnalysis(reply, data);
}

export async function plan(
  env: Env,
  { data, wishes }: z.infer<typeof PlanRequest>,
): Promise<PlanReply> {
  const reply = await ask(env, PlanReply, {
    instructions: PLAN_INSTRUCTIONS,
    content: [text(`${tagged("data", data)}\n${tagged("wishes", wishes)}`)],
    maxTokens: 8000,
    effort: "medium",
  });
  const plan = sanitizePlan(reply, data);
  if (!plan) throw new HttpError(502, "ai_bad_output");
  return plan;
}

export async function measure(
  env: Env,
  request: z.infer<typeof MeasureRequest>,
): Promise<MeasureReply> {
  return sanitizeMeasure(
    await ask(env, MeasureReply, {
      instructions: MEASURE_INSTRUCTIONS,
      content: [
        {
          type: "image",
          source: { type: "base64", media_type: request.media_type, data: request.image },
        },
        text(tagged("data", { locale: request.locale })),
      ],
      maxTokens: 4000,
      effort: "low",
    }),
  );
}
