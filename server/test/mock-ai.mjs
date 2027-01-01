// A stand-in for the Anthropic API, for trying the app without spending money:
//   npm run local
import { createServer } from "node:http";

const between = (text, tag) => {
  const found = new RegExp(`<${tag}>\\n(.*)\\n</${tag}>`).exec(text);
  return found ? JSON.parse(found[1]) : undefined;
};

/** Rough numbers from the data, so the screens look the way they would with a real answer. */
function analysis(data, t) {
  const days = data.days ?? [];
  const drunk = days.filter((d) => d.drinks > 0);
  const average = Math.round(drunk.reduce((s, d) => s + d.ml, 0) / Math.max(1, drunk.length) / 10) * 10;
  const met = drunk.filter((d) => d.ml >= d.goal_ml).length;
  const gap = Math.round(
    drunk.reduce((s, d) => s + (d.longest_gap_min ?? 0), 0) / Math.max(1, drunk.length) / 60,
  );
  const hours = data.average_ml_by_hour ?? [];
  const sum = (a, b) => hours.slice(a, b).reduce((s, v) => s + v, 0);
  const [morning, afternoon] = [Math.round(sum(6, 12)), Math.round(sum(12, 18))];
  return {
    headline: t("Afternoons decide the day", "Günü öğleden sonra belirliyor"),
    summary: t(
      `You logged ${average} ml a day on average and reached your goal on ${met} of ${drunk.length} days. (Sample text from the mock server.)`,
      `Günde ortalama ${average} ml kaydettin ve ${drunk.length} günün ${met} gününde hedefine ulaştın. (Deneme sunucusundan örnek metin.)`,
    ),
    findings: [
      {
        kind: "strength",
        title: t("Mornings are steady", "Sabahların düzenli"),
        detail: t(`About ${morning} ml before noon.`, `Öğleden önce yaklaşık ${morning} ml içiyorsun.`),
      },
      {
        kind: "risk",
        title: t("The long gap", "Uzun ara"),
        detail: t(
          `The longest break lasts about ${gap} hours. Between 12:00 and 18:00 you drink ${afternoon} ml.`,
          `En uzun ara yaklaşık ${gap} saat sürüyor. 12:00 ile 18:00 arasında ${afternoon} ml içiyorsun.`,
        ),
      },
    ],
    outlook: t("One more goal day next time is realistic.", "Bir sonraki dönem bir hedef günü daha gerçekçi."),
    actions: [{ type: "make_plan" }, { type: "set_quiet", minutes: 90 }],
  };
}

function plan(data, wishes, t) {
  const at = (time) => Number(time.slice(0, 2)) * 60 + Number(time.slice(3));
  const { goal_ml: goal, wake, sleep } = data.settings;
  const span = ((at(sleep) - at(wake) + 1440) % 1440) - 105;
  const count = Math.max(5, Math.min(9, Math.round(goal / 280)));
  const ml = Math.round(goal / count / 10) * 10;
  return {
    summary: t(
      `Sample plan from the mock server${wishes ? `, made for: ${wishes}` : ""}.`,
      `Deneme sunucusundan örnek plan${wishes ? `, isteğin: ${wishes}` : ""}.`,
    ),
    slots: Array.from({ length: count }, (_, i) => {
      const m = (at(wake) + 15 + Math.round((span * i) / (count - 1) / 5) * 5) % 1440;
      return {
        time: `${String(Math.floor(m / 60)).padStart(2, "0")}:${String(m % 60).padStart(2, "0")}`,
        ml,
        note: i === 0 ? t("Right after waking up", "Uyanır uyanmaz") : t("Fills a gap", "Boşluğu dolduruyor"),
      };
    }),
  };
}

function answer(body) {
  const system = body.system.map((s) => s.text).join("\n");
  const text = body.messages.at(-1).content.map((c) => c.text ?? "").join("\n");
  const data = between(text, "data");
  const t = (en, tr) => (data.locale === "tr" ? tr : en);
  if (system.includes("daily drinking plan")) return plan(data, between(text, "wishes"), t);
  if (system.includes("The photo shows")) {
    return {
      found: true,
      container: t("Tall water glass", "Uzun su bardağı"),
      ml: 280,
      confidence: "medium",
      note: t("Sample answer from the mock server.", "Deneme sunucusundan örnek yanıt."),
    };
  }
  return analysis(data, t);
}

createServer((req, res) => {
  let text = "";
  req.on("data", (d) => (text += d));
  req.on("end", () => {
    // Only the Worker's own calls carry a system prompt.
    const body = text ? JSON.parse(text) : {};
    if (!body.system) {
      res.writeHead(400).end();
      return;
    }
    setTimeout(() => {
      res.writeHead(200, { "content-type": "application/json" });
      res.end(
        JSON.stringify({
          id: "msg_mock",
          type: "message",
          role: "assistant",
          model: body.model,
          content: [{ type: "text", text: JSON.stringify(answer(body)) }],
          stop_reason: "end_turn",
          stop_sequence: null,
          usage: { input_tokens: 0, output_tokens: 0 },
        }),
      );
    }, 1200);
  });
}).listen(9797, "127.0.0.1", () => console.log("Mock AI on http://127.0.0.1:9797"));
