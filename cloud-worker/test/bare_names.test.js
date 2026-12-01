// 1.9.1 P4: names the rules miss, found by the model (src/names_llm.js) and
// merged with the rule-based ones (src/postprocess.js namesFor); a name that
// survives the quality retry is replaced (replaceNames).
import { registerHooks } from "node:module";
import { test, afterEach } from "node:test";
import assert from "node:assert/strict";
registerHooks({
  resolve(specifier, context, nextResolve) {
    if (specifier === "cloudflare:workers") {
      return { url: "data:text/javascript,export class DurableObject {}", shortCircuit: true };
    }
    return nextResolve(specifier, context);
  }
});
const { situationNames, namesFor, echoedNames, draftDefects, replaceNames, stripNameAddress } = await import("../src/postprocess.js");
const { parseExtractedNames, extractNames, NAME_EXTRACT_SYSTEM } = await import("../src/names_llm.js");
const worker = (await import("../src/index.js")).default;
const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

// The four production-path leaks of Q2a gate 2 (11-18) and the two of P4 gate 1 (12-01).
const LEAKS = [
  ["臨櫃專員宗翰在幫我辦理掛失印鑑時，竟然大聲覆誦我的身分證字號和存款餘額。", "zh_TW", "宗翰"],
  ["前男友阿哲分手後到處跟共同朋友說是我劈腿，明明是他自己先搞曖昧被我抓到。", "zh_TW", "阿哲"],
  ["父の通夜の席で、直樹が親族控室の香典袋を勝手に全部開けて金額を品定めしていた。", "ja_JP", "直樹"],
  ["Brenda showed up to my grandmother's memorial service in a bright neon dress.", "en_US", "Brenda"],
  ["悠真がバーベキューの買い出しで勝手に高いビールを二ケース入れて、会計で財布を忘れたと言った。", "ja_JP", "悠真"],
  ["結衣が共有の買い物リストを無断で上書きして、私が作った分が全部消えた。", "ja_JP", "結衣"]
];

test("the rules alone miss these names; with the model's names they are found, echoed, and counted as a defect", () => {
  for (const [sit, loc, name] of LEAKS) {
    assert.ok(!situationNames(sit, loc).includes(name), `${name}: the rules miss it`);
    assert.deepEqual(namesFor(sit, loc, [name]), [name], name);
    assert.deepEqual(echoedNames(`${name}真的很誇張`, loc, sit, { extraNames: [name] }), [name], name);
    assert.equal(draftDefects(`${name}真的很誇張`, loc, sit, { extraNames: [name] }).names.length, 1, name);
  }
});

test("namesFor keeps only names the situation contains, rule-based ones first, both a full name and its given name", () => {
  const sit = "我做了兩個禮拜的簡報，同事陳志明在週會上說是他做的。";
  assert.deepEqual(namesFor(sit, "zh_TW", ["志明", "陳志明", "王小明", "", null, 42]), ["陳志明", "志明"]);
  assert.deepEqual(namesFor("Jess and Jessica took my charger.", "en_US", ["Jess", "Jessica"]), ["Jess", "Jessica"]);
  assert.deepEqual(echoedNames("Jessica again.", "en_US", "Jess and Jessica took my charger.", { extraNames: ["Jess", "Jessica"] }), ["Jessica"]);
});

test("parseExtractedNames: JSON only, names really in the situation, as written there; roles, digits and one-character CJK dropped", () => {
  const sit = "主管英明，又叫同事冠廷週六加班；tyler 也在群組裡附和。田中さんが笑ってた。";
  assert.deepEqual(parseExtractedNames('{"names": ["冠廷", "Tyler", "田中さん", "主管", "英明的", "王", "123", "Kevin"]}', sit),
                   ["冠廷", "tyler", "田中"]);
  assert.deepEqual(parseExtractedNames('Sure! {"names": ["冠廷"]} hope this helps', sit), ["冠廷"]);
  for (const junk of ["", "no json", '{"names": "冠廷"}', '{"other": []}', "{not json}"]) {
    assert.deepEqual(parseExtractedNames(junk, sit), [], junk);
  }
  assert.deepEqual(parseExtractedNames('{"names": []}', "老闆思維還停在二十年前。"), []);
});

test("extractNames is off unless NAME_EXTRACT is on, never throws, and asks at temperature 0", async () => {
  const sent = [];
  const call = async (args) => { sent.push(args); return { ok: true, text: '{"names": ["宗翰"]}' }; };
  const env = { OPENROUTER_API_KEY: "k", NAME_EXTRACT: "on" };
  const sit = LEAKS[0][0];
  assert.deepEqual(await extractNames({ situation: sit, env: { OPENROUTER_API_KEY: "k" }, models: ["a"], call }), []);
  assert.equal(sent.length, 0, "off by default");
  assert.deepEqual(await extractNames({ situation: sit, env, models: ["a"], call }), ["宗翰"]);
  assert.equal(sent[0].systemPrompt, NAME_EXTRACT_SYSTEM);
  assert.equal(sent[0].userPrompt, sit);
  assert.deepEqual(sent[0].extraBody, { temperature: 0, max_tokens: 120 });
  assert.deepEqual(await extractNames({ situation: sit, env, models: ["a"], call: async () => ({ ok: false, status: 502 }) }), []);
  assert.deepEqual(await extractNames({ situation: sit, env, models: ["a"], call: async () => { throw new Error("x"); } }), []);
});

test("replaceNames: names the retry left become a stand-in; one-character CJK names and other words are left alone", () => {
  assert.equal(replaceNames("悠真が勝手に入れた。", "ja_JP", LEAKS[4][0], { extraNames: ["悠真"] }), "あいつが勝手に入れた。");
  assert.equal(replaceNames("宗翰在營業廳大聲念我的個資，傻眼。", "zh_TW", LEAKS[0][0], { extraNames: ["宗翰"] }),
               "那傢伙在營業廳大聲念我的個資，傻眼。");
  assert.equal(replaceNames("宗翰在营业厅大声念我的个资。", "zh_CN", "专员宗翰在帮我办理挂失时大声复诵。", { extraNames: ["宗翰"] }),
               "那家伙在营业厅大声念我的个资。");
  const en = LEAKS[3][0];
  assert.equal(replaceNames("I hate it. Brenda ruined it. Brenda's fault, Brendan's not.", "en_US", en, { extraNames: ["Brenda"] }),
               "I hate it. That person ruined it. That person's fault, Brendan's not.");
  assert.equal(replaceNames("翔が悪い。", "ja_JP", "翔が約束を破った。", { extraNames: ["翔"] }), "翔が悪い。");
  assert.equal(replaceNames("Mary-Jane lied.", "en_US", "Mary-Jane lied to me.", { extraNames: ["Mary-Jane"] }), "That person lied.");
  assert.equal(replaceNames("老闆的思維還停在二十年前。", "zh_TW", "老闆思維還停在二十年前。", { extraNames: [] }), "老闆的思維還停在二十年前。");
  assert.equal(replaceNames("다나카가 또 늦었다.", "ko_KR", "다나카가 또 늦었다.", { extraNames: ["다나카"] }), "다나카가 또 늦었다.");
});

test("stripNameAddress uses the model's names too", () => {
  assert.equal(stripNameAddress("宗翰你是把個資當廣播在念喔？", "zh_TW", LEAKS[0][0], { extraNames: ["宗翰"] }), "你是把個資當廣播在念喔？");
  assert.equal(stripNameAddress("Fuck your ego, Brenda.", "en_US", LEAKS[3][0], { extraNames: ["Brenda"] }), "Fuck your ego.");
});

test("the old rules' false names are gone: 對方總說 is not 方總, and 錢 is money", () => {
  for (const s of ["我想拒絕專案客戶的要求。對方總說這只是隨手改一下。", "錢再不還，我就把你的機車砸了。", "五千塊借了半年，錢不用還是吧。"]) {
    assert.deepEqual(situationNames(s, "zh_TW"), [], s);
  }
});

// --- handler ----------------------------------------------------------------------

function kv() {
  const m = new Map();
  return { async get(k) { return m.has(k) ? m.get(k) : null; }, async put(k, v) { m.set(k, v); } };
}
function env(extra = {}) {
  return { OPENROUTER_API_KEY: "test-key", DEFAULT_MODEL: "a/primary", FALLBACK_MODELS: "b/fallback", RATE_LIMITS: kv(),
           ROAST_MODE_ENABLED: "true", DAILY_LIMIT_PER_DEVICE: "100000", APP_DAILY_LIMIT_PER_IP: "100000", ...extra };
}
function stub(reply) {
  const calls = [];
  globalThis.fetch = async (_url, init) => {
    const body = JSON.parse(init.body);
    calls.push(body);
    const content = reply(body, calls.length - 1);
    return new Response(JSON.stringify({ model: "a/primary", choices: [{ message: { content } }] }), {
      status: 200, headers: { "Content-Type": "application/json" } });
  };
  return calls;
}
async function vent(body, e) {
  const req = new Request("https://worker.test/v1/vent", {
    method: "POST", headers: { "Content-Type": "application/json", "CF-Connecting-IP": "203.0.113.9" },
    body: JSON.stringify({ deviceId: "names-test", intensity: "vent", ...body }) });
  const res = await worker.fetch(req, e, { waitUntil() {} });
  return { status: res.status, json: await res.json() };
}

test("handler: with NAME_EXTRACT on, the model's name drives the retry and a name that survives it is replaced", async () => {
  const [sit] = LEAKS[4];
  const calls = stub((body) => body.messages[0].content === NAME_EXTRACT_SYSTEM
    ? '{"names": ["悠真"]}'
    : "悠真が勝手に高いビールを入れやがって、ほんとムカつく。");
  const { status, json } = await vent({ situation: sit, locale: "ja_JP" }, env({ NAME_EXTRACT: "on" }));
  assert.equal(status, 200);
  assert.ok(!json.text.includes("悠真"), json.text);
  assert.ok(json.text.includes("あいつ"), json.text);
  assert.equal(calls.filter((c) => c.messages[0].content === NAME_EXTRACT_SYSTEM).length, 1, "one extraction call");
  assert.equal(calls.filter((c) => c.messages[0].content !== NAME_EXTRACT_SYSTEM).length, 2, "the draft and its one quality retry");
  assert.ok(!("names" in json) && !("names_found" in json), "the response carries no names");
});

test("handler: with NAME_EXTRACT off there is no extraction call, as before 1.9.1", async () => {
  const calls = stub(() => "結衣がまたリストを上書きしやがって、マジでムカつく。");
  const { status } = await vent({ situation: LEAKS[5][0], locale: "ja_JP" }, env());
  assert.equal(status, 200);
  assert.ok(calls.every((c) => c.messages[0].content !== NAME_EXTRACT_SYSTEM));
});

test("handler: a failed extraction never fails the request", async () => {
  globalThis.fetch = async (_url, init) => {
    const body = JSON.parse(init.body);
    if (body.messages[0].content === NAME_EXTRACT_SYSTEM) return new Response("boom", { status: 500 });
    return new Response(JSON.stringify({ model: "a/primary", choices: [{ message: { content: "ほんとムカつく、いい加減にしろ。" } }] }),
      { status: 200, headers: { "Content-Type": "application/json" } });
  };
  const { status, json } = await vent({ situation: LEAKS[5][0], locale: "ja_JP" }, env({ NAME_EXTRACT: "on" }));
  assert.equal(status, 200);
  assert.ok(json.text.length > 0);
});

test("the /v1/_names bench hook exists only with BENCH_DEBUG=1", async () => {
  stub(() => '{"names": ["悠真"]}');
  const ask = (e) => worker.fetch(new Request("https://worker.test/v1/_names", {
    method: "POST", headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ situation: LEAKS[4][0], locale: "ja_JP" }) }), e, { waitUntil() {} });
  assert.equal((await ask(env({ NAME_EXTRACT: "on" }))).status, 404);
  const res = await ask(env({ NAME_EXTRACT: "on", BENCH_DEBUG: "1" }));
  assert.equal(res.status, 200);
  assert.deepEqual(await res.json(), { rules: [], model: ["悠真"], names: ["悠真"], raw: '{"names": ["悠真"]}' });
});

test("replaceNames leaves the person-word + の rule's ordinary words alone unless the model named them", () => {
  const sit = "上司の様子がおかしいと思ったら、私の評価を勝手に下げてた。";
  assert.deepEqual(situationNames(sit, "ja_JP"), ["様子"], "1.9.0's rule still reads it (retry only)");
  assert.equal(replaceNames("上司の様子がおかしいのは前から。評価下げるとかありえない。", "ja_JP", sit, { extraNames: [] }),
               "上司の様子がおかしいのは前から。評価下げるとかありえない。");
  const named = "元カレの健太が別れた後、私が浮気したと言いふらしている。";
  assert.equal(replaceNames("健太が全部悪いのに。", "ja_JP", named, { extraNames: ["健太"] }), "あいつが全部悪いのに。");
  assert.equal(replaceNames("健太が全部悪いのに。", "ja_JP", named, { extraNames: [] }), "健太が全部悪いのに。",
               "a loose rule name the model did not confirm is not replaced");
  assert.equal(replaceNames("田中が全部悪い。", "ja_JP", "同僚の田中が手柄を横取りした。", { extraNames: [] }), "あいつが全部悪い。",
               "a common surname is replaced without the model");
});
