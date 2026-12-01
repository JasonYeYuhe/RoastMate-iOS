// 1.9.1 P4: names typed without a surname or a role word (src/postprocess.js
// englishFirstNames / chineseBareNames / japaneseBareNames).
import { test } from "node:test";
import assert from "node:assert/strict";
const { situationNames, echoedNames, draftDefects } = await import("../src/postprocess.js");

test("the four situations that leaked in Q2a gate 2 (11-18) now have their names found", () => {
  assert.deepEqual(situationNames("臨櫃專員宗翰在幫我辦理掛失印鑑時，竟然大聲覆誦我的身分證字號和存款餘額。", "zh_TW"), ["宗翰"]);
  assert.deepEqual(situationNames("前男友阿哲分手後到處跟共同朋友說是我劈腿，明明是他自己先搞曖昧被我抓到。", "zh_TW"), ["阿哲"]);
  assert.deepEqual(situationNames("父の通夜の席で、直樹が親族控室の香典袋を勝手に全部開けて金額を品定めしていた。", "ja_JP"), ["直樹"]);
  assert.deepEqual(situationNames("Brenda showed up to my grandmother's memorial service in a bright neon dress.", "en_US"), ["Brenda"]);
});

test("a found bare name in a draft is a defect", () => {
  const sit = "臨櫃專員宗翰在幫我辦理掛失印鑑時，竟然大聲覆誦我的身分證字號。";
  assert.deepEqual(echoedNames("宗翰你是把個資當廣播在念喔？", "zh_TW", sit), ["宗翰"]);
  assert.equal(draftDefects("宗翰你是把個資當廣播在念喔？", "zh_TW", sit).names.length, 1);
  assert.deepEqual(echoedNames("Fuck your ego, Brenda — a neon dress at a memorial?", "en_US",
    "Brenda showed up to my grandmother's memorial service in a neon dress."), ["Brenda"]);
});

test("zh: a role word + given name, a clause-initial given name, and 阿X / 小X nicknames", () => {
  assert.deepEqual(situationNames("同事志豪明明自己把共用資料夾整批刪掉，居然還怪系統。", "zh_TW"), ["志豪"]);
  assert.deepEqual(situationNames("姑姑美惠今天跑來我家，擅自把我的漫畫丟掉。", "zh_TW"), ["美惠"]);
  assert.deepEqual(situationNames("高中同學雅婷約我喝咖啡，結果一直推銷。", "zh_TW"), ["雅婷"]);
  assert.deepEqual(situationNames("雅婷上週跟我借大衣，還回來整片紅酒漬。", "zh_TW"), ["雅婷"]);
  assert.deepEqual(situationNames("外面下大雨，冠廷明明答應要來接我，結果忘記。", "zh_TW"), ["冠廷"]);
  assert.deepEqual(situationNames("朋友小美跟我借了五千塊說下個月還，已經半年了。", "zh_TW"), ["小美"]);
  // A full name is still found by the surname rule, and its given name is not listed twice.
  assert.deepEqual(situationNames("我做了兩個禮拜的簡報，同事陳志明在週會上說是他做的。", "zh_TW"), ["陳志明"]);
});

test("ja: a clause-initial given name, after a particle, after a person word without の, and with ちゃん / くん", () => {
  assert.deepEqual(situationNames("大樹は外線電話が鳴っているのにイヤホンで無視している。", "ja_JP"), ["大樹"]);
  assert.deepEqual(situationNames("久しぶりにお茶しようと美咲に誘われて行ったら、セミナーだった。", "ja_JP"), ["美咲"]);
  assert.deepEqual(situationNames("後輩ユウキが私の企画を自分の手柄にした。", "ja_JP"), ["ユウキ"]);
  assert.deepEqual(situationNames("健太くんがまた約束をすっぽかした。", "ja_JP"), ["健太"]);
  assert.deepEqual(situationNames("ミホちゃんが私の服を勝手に着ていった。", "ja_JP"), ["ミホ"]);
});

test("en: a first name anywhere, a nickname, and a role + name", () => {
  assert.deepEqual(situationNames("My coworker keeps CCing the director, and yesterday Derek did it again.", "en_US"), ["Derek"]);
  assert.deepEqual(situationNames("Jess borrowed my car and returned it on empty.", "en_US"), ["Jess"]);
  assert.deepEqual(situationNames("My roommate Kevin eats my food.", "en_US"), ["Kevin"]);
  // A name that is also a word counts mid-sentence, not when it starts a sentence.
  assert.deepEqual(situationNames("I asked Will to stop, and he laughed.", "en_US"), ["Will"]);
  assert.deepEqual(situationNames("Will you stop eating my lunch? It happened again.", "en_US"), []);
});

test("no false names: ordinary words that sit where names sit (found while building P4)", () => {
  const none = [
    ["我想拒絕專案客戶的要求。對方總說這只是隨手改一下，之後有大案子一定發給我。", "zh_TW"],
    ["錢再不還，我就把你的機車砸了。", "zh_TW"],
    ["五千塊借了半年，錢不用還是吧，臉皮是有多厚。", "zh_TW"],
    ["明明說好輪流倒垃圾，室友每次都說很忙。", "zh_TW"],
    ["主管在周会上说我的方案不行。", "zh_CN"],
    ["同事都在加班，只有他準時走。", "zh_TW"],
    ["ルームメイトが共用のシンクに洗い物を一週間放置して、コバエが湧いた。", "ja_JP"],
    ["ベランダに干していた洗濯物に、上の階の住人が水を浴びせた。", "ja_JP"],
    ["ブランドバッグを持ち出し、ワインのシミをつけて返してきた。", "ja_JP"],
    ["毎回ガソリン代や高速代も払おうとしません。", "ja_JP"],
    ["お隣さんが落ち葉や小枝を全部うちの敷地に掃き込んできた。", "ja_JP"],
    ["指導内容が改善されないなら、フロントに担当の変更を申し出る。", "ja_JP"],
    ["上司が金曜の定時直前に丸投げしてきた。", "ja_JP"],
    ["Uber charged me twice in Austin on Monday, and Venmo froze my refund.", "en_US"],
    ["Grace period is over, my landlord says, so I owe a late fee in May.", "en_US"],
    ["Our team moved the launch from Slack to Zoom without telling me.", "en_US"]
  ];
  for (const [s, loc] of none) assert.deepEqual(situationNames(s, loc), [], s);
});

test("a name that survives the retry is replaced by a generic reference (1.9.1 P4 last step)", async () => {
  const { replaceNames } = await import("../src/postprocess.js");
  const ja = "二週間かけて作った資料を、同僚の田中が会議で自分の手柄みたいに発表した。";
  assert.equal(replaceNames("田中が自分の手柄みたいに発表しやがって。", "ja_JP", ja), "あいつが自分の手柄みたいに発表しやがって。");
  const en = "Brenda showed up to my grandmother's memorial service in a neon dress.";
  assert.equal(replaceNames("Brenda showed up in neon. I hate Brenda's ego.", "en_US", en),
               "That person showed up in neon. I hate that person's ego.");
  assert.equal(replaceNames("Brendan is not her.", "en_US", en), "Brendan is not her.", "whole words only");
  const zh = "臨櫃專員宗翰在幫我辦理掛失印鑑時，大聲覆誦我的身分證字號。";
  assert.equal(replaceNames("宗翰在營業廳大聲念我的個資，傻眼。", "zh_TW", zh), "那傢伙在營業廳大聲念我的個資，傻眼。");
  assert.equal(replaceNames("宗翰在营业厅大声念我的个资。", "zh_CN", "专员宗翰在帮我办理挂失时大声复诵。"), "那家伙在营业厅大声念我的个资。");
  assert.equal(replaceNames("다나카가 또 늦었다.", "ko_KR", "다나카가 또 늦었다."), "다나카가 또 늦었다.");
  assert.equal(replaceNames("No names here.", "en_US", en), "No names here.");
});
