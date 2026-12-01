// 1.9.1 P4: the names of people in a Vent / Feral situation, found by the model.
//
// Why a model call: rule-based detectors for bare given names were built and
// measured on 12-01. On ~1,900 adversarial test sentences they misread 355
// ordinary words as names (思維, 英明, 國文老師, 紹介, 野郎, Trader Joe's …) and
// missed 60 real ones (悠真, 結衣, names after 借給 / 結果, lowercase "tyler"),
// and the P4 gate's first attempt failed on two missed names. A replaced
// false name corrupts the user's draft (「老闆思維」 → 「老闆那傢伙」).
//
// The call goes to the same OpenRouter models as the draft, with the same
// situation text — no new recipient. It runs in parallel with the draft call,
// so it adds no latency unless it is slower than the draft (bounded by its own
// short timeout). Any failure returns [], and the rule-based names
// (postprocess.situationNames) still apply.
//
// Off unless env.NAME_EXTRACT === "on" (wrangler.toml sets it), so a deploy
// can switch it off and tests that count upstream calls are unaffected.

export const NAME_EXTRACT_TIMEOUT_MS = 4000;

export const NAME_EXTRACT_SYSTEM = [
  "You find the names of PEOPLE in a short text. The text may be Chinese, Japanese or English.",
  'Reply with JSON only, exactly this shape: {"names": ["..."]}.',
  "A name is a word that identifies ONE specific person: a given name, a surname (also when a job title follows it, 田中部長 → 田中), a full name or a personal nickname (阿哲, 小美, 冠廷, 悠真, ユウキ, Jess, tyler). Copy it exactly as written. Leave off an honorific or title attached to it (田中さん → 田中, 翔くん → 翔, Mr. Lee → Lee).",
  "These are NOT names, never list them: pronouns (I, me, his, 他, 我媽, アイツ, アタシ); family words (mom, son, grandmother, 婆婆, 表姊, 叔父, 祖父, 義母, オカン, 元夫); roles and job titles (boss, roommate, 主管, 主任, 同事, 新人, 同期, 先輩, 師匠, 営業, 事務); insults and slang (野郎, 渣男); companies, stores, restaurants, brands, apps and products (Trader Joe's, Wendy's, 小紅書, 誠品, LINE); places, schools, organisations; weekdays, months, holidays; ordinary words (思維, 英明, 國文, 品德, 安逸, 紹介, 歴史).",
  "Examples:",
  '「前男友阿哲分手後到處亂講，我媽還叫我忍。」 → {"names": ["阿哲"]}',
  '「老闆思維還停在二十年前，主任也一樣。」 → {"names": []}',
  '「小紅每次都拿我的外套穿，婷姐也不管。」 → {"names": ["小紅", "婷"]}',
  '「田中部長がまた定時直前に仕事を振ってきた。」 → {"names": ["田中"]}',
  "「先週翔くんに貸したゲームがまだ返ってこない。あの野郎。」 → {\"names\": [\"翔\"]}",
  '"I worked a double at Wendy\'s and tyler still blamed me in front of my boss." → {"names": ["tyler"]}',
  'If there is no personal name, reply {"names": []}.'
].join("\n");

// Words a model sometimes returns although they are not names (measured on the
// 12-01 adversarial corpus): pronouns, family words, roles, slang.
const NOT_NAMES = new Set([
  "i", "me", "my", "mine", "you", "your", "he", "him", "his", "she", "her", "hers", "they", "them", "their", "we", "us", "our",
  "and", "or", "the", "a", "an", "it", "this", "that", "who", "someone", "everyone", "nobody", "name",
  "mom", "mum", "mother", "dad", "father", "parent", "parents", "son", "daughter", "kid", "kids", "child", "baby", "sister", "sis",
  "brother", "bro", "grandma", "grandpa", "grandmother", "grandfather", "aunt", "uncle", "cousin", "niece", "nephew", "wife",
  "husband", "ex", "boyfriend", "girlfriend", "partner", "fiance", "fiancé", "fiancee", "stepdad", "stepmom", "stepmother",
  "stepfather", "in-law", "mother-in-law", "father-in-law", "boss", "manager", "supervisor", "coworker", "co-worker", "colleague",
  "roommate", "flatmate", "housemate", "landlord", "landlady", "tenant", "neighbor", "neighbour", "friend", "bestie", "bestfriend",
  "teacher", "professor", "coach", "client", "customer", "doctor", "nurse", "driver", "cashier", "intern", "hr",
  "主管", "主任", "老闆", "老板", "老闆娘", "同事", "新人", "前輩", "前辈", "學長", "學姊", "學姐", "學弟", "學妹", "室友", "朋友", "閨蜜", "闺蜜",
  "前男友", "前女友", "男友", "女友", "男朋友", "女朋友", "老公", "老婆", "前夫", "前妻", "媽媽", "妈妈", "爸爸", "我媽", "我妈", "我爸", "媽", "爸",
  "婆婆", "公公", "岳母", "丈母娘", "表姊", "表姐", "表妹", "表哥", "表弟", "堂哥", "堂姊", "堂妹", "叔叔", "阿姨", "舅舅", "姑姑", "伯伯", "嬸嬸",
  "爺爺", "奶奶", "外婆", "外公", "哥哥", "姊姊", "姐姐", "弟弟", "妹妹", "兒子", "女兒", "儿子", "女儿", "房東", "房东", "經理", "经理", "老師", "老师",
  "鄰居", "邻居", "客戶", "客户", "店員", "店员", "他", "她", "它", "他們", "她們", "我", "你", "渣男", "渣女",
  "上司", "同僚", "同期", "先輩", "後輩", "部長", "課長", "係長", "店長", "社長", "師匠", "営業", "事務", "新人", "彼氏", "彼女", "旦那", "嫁",
  "夫", "妻", "元夫", "元妻", "元カレ", "元カノ", "元彼", "母", "父", "母親", "父親", "オカン", "オトン", "義母", "義父", "祖父", "祖母", "叔父", "叔母",
  "伯父", "伯母", "兄", "姉", "弟", "妹", "息子", "娘", "ルームメイト", "大家", "隣人", "アイツ", "あいつ", "アタシ", "あたし", "野郎", "ママ", "パパ"]);
// An honorific that may follow a one-character Japanese / Chinese name; only
// then is a one-character name kept (翔くん, but not a bare 翔 or 王).
const ONE_CHAR_OK = /^(?:くん|さん|ちゃん|君|様|先輩|哥|姐|姊)/u;

/// The names in a model reply that are really in the situation: copied as
/// the situation writes them (a Latin name matched case-insensitively), at
/// most 20 characters, not a role word, not digits, and at least two
/// characters in Chinese / Japanese. Anything unparsable is [].
export function parseExtractedNames(raw, situation) {
  const s = String(situation || "");
  const m = String(raw || "").match(/\{[\s\S]*\}/);
  if (!m) return [];
  let names;
  try {
    names = JSON.parse(m[0]).names;
  } catch {
    return [];
  }
  if (!Array.isArray(names)) return [];
  const out = [];
  for (const item of names) {
    if (typeof item !== "string") continue;
    const n = item.trim().replace(/(?:さん|くん|ちゃん|君|様|先生|先輩)$/u, "").trim();
    if (!n || [...n].length > 20 || /^[\d\s\p{P}]+$/u.test(n) || NOT_NAMES.has(n) || NOT_NAMES.has(n.toLowerCase())) continue;
    // A one-character name is used only to trigger the quality retry, never
    // replaced (replaceNames): a bare 王 or 翔 also sits inside ordinary words
    // in a draft (王八蛋, 飛翔).
    if (!/^[A-Za-z]/.test(n) && [...n].length < 2) {
      // Japanese (the situation has kana) uses one-kanji names a lot (翔, 蓮,
      // 森); Chinese keeps one only before an honorific (婷姐).
      const at = s.indexOf(n);
      const japanese = /[\u3040-\u30ff]/.test(s);
      if (at < 0 || (!japanese && !ONE_CHAR_OK.test(s.slice(at + n.length)))) continue;
    }
    let found = s.includes(n) ? n : "";
    if (!found && /^[A-Za-z][A-Za-z .'’-]*$/.test(n)) {
      const at = s.toLowerCase().indexOf(n.toLowerCase());
      if (at >= 0) found = s.slice(at, at + n.length);
    }
    if (found && !out.includes(found)) out.push(found);
  }
  return out;
}

/// One short model call (temperature 0) that lists the situation's names;
/// [] when switched off, on any failure, or on timeout. `call` is index.js's
/// callOpenAICompatible (passed in so this module has no fetch of its own).
export async function extractNames({ situation, env, models, call, timeoutMs = NAME_EXTRACT_TIMEOUT_MS }) {
  if (!env || env.NAME_EXTRACT !== "on" || !env.OPENROUTER_API_KEY || !models || !models.length || !situation) return [];
  try {
    const r = await call({
      endpoint: "https://openrouter.ai/api/v1/chat/completions",
      apiKey: env.OPENROUTER_API_KEY,
      model: models,
      systemPrompt: NAME_EXTRACT_SYSTEM,
      userPrompt: String(situation),
      timeoutMs,
      extraHeaders: {
        "HTTP-Referer": env.OPENROUTER_REFERER || "https://roastmate.app",
        "X-Title": env.OPENROUTER_TITLE || "RoastMate"
      },
      extraBody: { temperature: 0, max_tokens: 120 }
    });
    return r && r.ok ? parseExtractedNames(r.text, situation) : [];
  } catch {
    return [];
  }
}
