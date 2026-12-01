// Post-processing for private Vent / Feral drafts (mode "vent" only).
//
// Never applied to the roommate transcript — the app's EchoesParser reads its
// `[ROLE/IDX] …` lines, and their tags and the bridge word ("Sharp"/"Savage")
// are Latin runs by design — nor to the numbered sendable roast variants.
//
// Two kinds of fix, both measured on production output (2026-10-22 audit,
// 34 calls on the shipped prompt):
//   - cosmetic, applied in place: markdown emphasis / headings (literal
//     asterisks in 3 of 6 en replies) and the prompt's example words printed
//     after the draft (ja: "（うるせえ、ふざけんな、ありえねえ）").
//   - defects that need a new draft: English words inside zh/ja replies
//     ("fucking陳志明", "entitlement", "餡餅 stuffing": 3 of 14 zh-Hant),
//     Simplified characters inside zh-Hant replies (鸽/礼/妈/烦: 5 of 14),
//     a word stuck on repeat (「根本是根本根本根本」, gate run 2026-10-22), and
//     the person's name from the user's situation (zh only, below).
//     index.js asks the same model once more and keeps whichever draft has
//     fewer names, then fewer defects.
//   - names: the prompt says never to repeat a name, yet with the name in the
//     situation (「慣老闆陳志明…」「同事王强把…」) the primary model wrote it in 5
//     of 8 Chinese drafts and the fallback model in 4 of 4, nearly always as
//     the opening direct address 「陳志明你…」 / 「王强，你…」, and once in
//     English as "Fuck you, Kevin." (gate 2026-10-22). The draft may end up on
//     a share image. A name used as a form of address — opening the draft, or
//     closing an English sentence — is removed in place (stripNameAddress);
//     anywhere else it counts as a defect for the retry.
// Nothing else rewrites the text.

import { isTraditionalChinese } from "./locale.js";
import { VOICES } from "./vent_prompt.js";

/// Characters that only exist in Simplified Chinese, in the BMP CJK block.
/// Generated from OpenCC 1.1's STCharacters.txt: every single-character key
/// whose Traditional candidates do NOT include the character itself, minus
/// every key of TSCharacters.txt (characters that are themselves
/// Traditional), minus every character on either side of OpenCC's TW/HK
/// variant tables (温, 床, 峰… are standard Taiwan or Hong Kong forms), minus
/// 着 and the other one-to-many forms Taiwan text uses. Checked against the
/// app's zh-Hant Localizable.strings (3,939 Han characters): 0 hits. Against
/// the 14 zh-Hant audit replies: exactly the 5 bleeds a human found.
const SIMPLIFIED_ONLY = new Set([
  "与专业丛东丝丢两严丧个临为丽举义乌乐乔习乡书买乱争亏亚产亩亲亵亸亿仅从仑仓仪们众优会伛伞伟传伡伣伤伥伦伧伪伫体佥侠侣侥侦侧侨侩侪侬侭俣俦俨俩俪俫俭债倾偬偻偾偿傤傥傧储傩儿兖兰关兴兹养兽冁内冈册写军农冯",
  "冲决况冻净凄凉减凑凛凤凫凭凯击凿刍刘则刚创删别刬刭刹刽刾刿剀剂剐剑剥剧劝办务劢动励劲劳势勋勚匀匦匮区医华协单卖卢卤卫却卺厅历厉压厌厍厐厕厢厣厦厨厩厮县参叆叇双发变叙叠号叹叽吓吕吗吨听启吴呐呒呓呕呖呗员",
  "呙呛呜咏咙咛咝咤响哑哒哓哔哕哗哙哜哝哟唛唝唠唡唢唤啧啬啭啮啯啰啴啸喷喽喾嗫嗳嘘嘤嘱噜嚣团园围囵国图圆圣圹场坏块坚坛坜坝坞坟坠垄垅垆垒垦垩垫垭垯垱垲垴埘埙埚堑堕塆墙壮声壳壶壸处备复够头夹夺奁奂奋奖奥妆妇",
  "妈妩妪妫姗姹娄娅娆娇娈娱娲娴婳婴婵婶媭嫒嫔嫱嬷孙学孪宁宝实宠审宪宫宽宾寝对寻导寿将尔尘尝尧尴尽层屃屉届属屡屦屿岁岂岖岗岘岚岛岭岽岿峃峄峡峣峤峥峦崂崃崄崭嵘嵚嵝巅巩巯币帅师帏帐帜带帧帮帱帻帼幂并庄庆庐庑",
  "库应庙庞废庼廪开异弃弑张弥弪弯弹强归当录彟彦彨彻径徕忆忏忧忾怀态怂怃怄怅怆怜总怼怿恋恒恳恶恸恹恺恻恼恽悫悬悭悮悯惊惧惨惩惫惬惭惮惯愤愦慑慭懑懒懔戆戋戏戗战戬戯扑执扩扪扫扬扰抚抛抟抠抡抢护报担拟拢拣拥拦",
  "拧拨择挚挛挜挝挞挟挠挡挢挣挤挥挦捞损捡换捣掳掴掷掸掺掼揽揿搀搁搂搄搅携摄摅摆摇摈摊撄撑撵撷撸撺擜擞攒敌敛敩数斋斓斩断无旧时旷旸昙昵昼昽显晋晒晓晔晕晖暂暅暧术机杀杂权条来杨杩构枞枢枣枥枧枨枪枫枭柠柽栀栅",
  "标栈栉栊栋栌栎栏树栖样栾桠桡桢档桤桥桦桧桨桩桪梦梼梾梿检棂椁椝椟椠椢椤椫椭椮楼榄榇榈榉榝槚槛槟槠横樯樱橥橱橹橼檩欢欤欧歼殁殇残殒殓殚殡殴毁毂毕毙毡毵毶氇气氢氩汇汉汤汹沄沟没沣沤沥沦沧沨沩沪泞泪泶泷泸泺",
  "泻泼泽泾洁洒洼浃浅浆浇浈浉浊测浍济浏浐浑浒浓浔浕涛涝涞涟涠涡涢涣涤润涧涨涩渊渌渍渎渐渑渔渖渗湾湿溁溃溅溆溇滗滚滞滟滠满滢滤滥滦滨滩滪潆潇潋潍潜潴澛澜濑濒灏灭灯灵灾灿炀炉炖炜炝点炼炽烁烂烃烛烟烦烧烨烩烫",
  "烬热焕焖焘爱爷牍牦牵牺犊状犷犸犹狈狝狞独狭狮狯狰狱狲猃猎猕猡猪猫猬献獭玑玙玚玛玮环现玱玺珐珑珰珲琎琏琐琼瑶瑷瑸璎瓒瓮瓯电画畅畴疖疗疟疠疡疬疭疮疯疱疴痈痉痒痖痨痪痫瘅瘆瘗瘘瘪瘫瘾瘿癞癣癫皑皱皲盏盐监盖盗",
  "盘眍眦眬睁睐睑瞆瞒瞩矫矶矾矿砀码砖砗砚砜砺砻砾础硁硕硖硗硙硚硵硷碍碛碜碱礼祃祎祢祯祷祸禀禄禅离秃秆积称秽秾稆稣稳穑穞穷窃窍窎窑窜窝窥窦窭竖竞笃笋笔笕笺笼笾筚筛筜筝筹筼签筿简箓箦箧箨箩箪箫篑篓篮篯篱簖籁",
  "籴类籼粜粝粤粪粮糁糇糍紧絷縆纟纠纡红纣纤纥约级纨纩纪纫纬纭纮纯纰纱纲纳纴纵纶纷纸纹纺纻纼纽纾线绀绁绂练组绅细织终绉绊绋绌绍绎经绐绑绒结绔绕绖绗绘给绚绛络绝绞统绠绡绢绣绤绥绦继绨绩绪绫绬续绮绯绰绱绲绳维",
  "绵绶绷绸绹绺绻综绽绾绿缀缁缂缃缄缅缆缇缈缉缊缋缌缍缎缏缐缑缒缓缔缕编缗缘缙缚缛缜缝缞缟缠缡缢缣缤缥缦缧缨缩缪缫缬缭缮缯缰缱缲缳缴缵罂网罗罚罢罴羁羟羡翘翙翚耢耧耸耻聂聋职聍联聩聪肃肠肤肮肴肾肿胀胁胆胧胨",
  "胪胫胶脉脍脏脐脑脓脔脚脶脸腘腭腻腼腾膑臜舆舣舰舱舻艰艳艺节芈芗芜芦苁苇苈苋苌苍苎苏茎茏茑茔茕茧荆荙荚荛荜荝荞荟荠荡荣荤荥荦荧荨荩荪荫荬荭荮药莅莱莲莳莴莶获莸莹莺莼萚萝萤营萦萧萨蒇蒉蒋蒌蒏蓝蓟蓠蓣蓥蓦蔂",
  "蔷蔹蔺蔼蕰蕲蕴薮藓蘖虏虑虚虬虮虱虽虾虿蚀蚁蚂蚃蚕蚬蛊蛎蛏蛮蛰蛱蛲蛳蛴蜗蝇蝈蝉蝼蝾螀螨蟏衅衔补衬衮袄袅袆袜袭袯装裆裈裢裣裤裥褛褴襕见观觃规觅视觇览觉觊觋觌觍觎觏觐觑觞触觯訚詟誉誊讠计订讣认讥讦讧讨让讪讫",
  "讬训议讯记讱讲讳讴讵讶讷许讹论讻讼讽设访诀证诂诃评诅识诇诈诉诊诋诌词诎诏诐译诒诓诔试诖诗诘诙诚诛诜话诞诟诠诡询诣诤该详诧诨诩诪诫诬语诮误诰诱诲诳说诵诶请诸诹诺读诼诽课诿谀谁谂调谄谅谆谇谈谉谊谋谌谍谎谏",
  "谐谑谒谓谔谕谖谗谘谙谚谛谜谝谞谟谠谡谢谣谤谥谦谧谨谩谪谫谬谭谮谯谰谱谲谳谴谵谶豮贝贞负贠贡财责贤败账货质贩贪贫贬购贮贯贰贱贲贳贴贵贶贷贸费贺贻贼贽贾贿赀赁赂赃资赅赆赇赈赉赊赋赌赍赎赏赐赑赒赓赔赕赖赗赘",
  "赙赚赛赜赝赞赟赠赡赢赣赪赵赶趋趱趸跃跄跞践跶跷跸跹跻踌踪踬踯蹑蹒蹰蹿躏躜躯车轧轨轩轪轫转轭轮软轰轱轲轳轴轵轶轷轸轹轺轻轼载轾轿辀辁辂较辄辅辆辇辈辉辊辋辌辍辎辏辐辑辒输辔辕辖辗辘辙辚辞辩辫边辽达迁过迈运",
  "还这进远违连迟迩迳迹选逊递逦逻遗遥邓邝邬邮邹邺邻郏郐郑郓郦郧郸酂酝酦酱酽酾酿释鉴銮錾钅钆钇针钉钊钋钌钍钎钏钐钑钒钓钔钕钖钗钘钙钚钛钜钝钞钟钠钡钢钣钤钥钦钧钨钩钪钫钬钭钮钯钰钱钲钳钴钵钶钷钸钹钺钻钼钽钾",
  "钿铀铁铂铃铄铅铆铇铈铉铊铋铌铍铎铏铐铑铒铓铔铕铖铗铘铙铚铛铜铝铞铟铠铡铢铣铤铥铦铧铨铩铪铫铬铭铮铯铰铱铲铳铴铵银铷铸铹铺铻铼铽链铿销锁锂锃锄锅锆锇锈锉锊锋锌锍锎锏锐锑锒锓锔锕锖锗锘错锚锛锜锝锞锟锠锡锢",
  "锣锤锥锦锧锨锩锪锫锬锭键锯锰锱锲锳锴锵锶锷锸锹锺锻锼锽锾锿镀镁镂镃镄镅镆镇镈镉镊镋镌镍镎镏镐镑镒镓镔镕镖镗镘镙镚镛镜镝镞镟镠镡镢镣镤镥镦镧镨镩镪镫镬镭镮镯镰镱镲镳镴镵镶长门闩闪闫闬闭问闯闰闱闲闳间闵闶",
  "闷闸闹闺闻闼闽闾闿阀阁阂阃阄阅阆阇阈阉阊阋阌阍阎阏阐阑阒阓阔阕阖阗阘阙阚阛队阳阴阵阶际陆陇陈陉陕陦陧陨险随隐隶隽难雇雏雠雳雾霁霉霡霭靓靔静靥鞑鞒鞯鞲韦韧韨韩韪韫韬韵页顶顷顸项顺须顼顽顾顿颀颁颂颃预颅领",
  "颇颈颉颊颋颌颍颎颏颐频颒颓颔颕颖颗题颙颚颛颜额颞颟颠颡颢颣颤颥颦颧风飏飐飑飒飓飔飕飖飗飘飙飚飞飨餍饣饤饥饦饧饨饩饪饫饬饭饮饯饰饱饲饳饴饵饶饷饸饹饺饻饼饽饾饿馀馁馂馃馄馅馆馇馈馉馊馋馌馍馎馏馐馑馒馓馔馕",
  "马驭驮驯驰驱驲驳驴驵驶驷驸驹驺驻驼驽驾驿骀骁骂骃骄骅骆骇骈骉骊骋验骍骎骏骐骑骒骓骔骕骖骗骘骙骚骛骜骝骞骟骠骡骢骣骤骥骦骧髅髋髌鬓鬶魇魉鱼鱽鱾鱿鲀鲁鲂鲃鲄鲅鲆鲇鲈鲉鲊鲋鲌鲍鲎鲏鲐鲑鲒鲓鲔鲕鲖鲗鲘鲙鲚鲛鲜",
  "鲝鲞鲟鲠鲡鲢鲣鲤鲥鲦鲧鲨鲩鲪鲫鲬鲭鲮鲯鲰鲱鲲鲳鲴鲵鲶鲷鲸鲹鲺鲻鲼鲽鲾鲿鳀鳁鳂鳃鳄鳅鳆鳇鳈鳉鳊鳋鳌鳍鳎鳏鳐鳑鳒鳓鳔鳕鳖鳗鳘鳙鳚鳛鳜鳝鳞鳟鳠鳡鳢鳣鳤鸟鸠鸡鸢鸣鸤鸥鸦鸧鸨鸩鸪鸫鸬鸭鸮鸯鸰鸱鸲鸳鸴鸵鸶鸷鸸鸹鸺",
  "鸻鸼鸽鸾鸿鹀鹁鹂鹃鹄鹅鹆鹇鹈鹉鹊鹋鹌鹍鹎鹏鹐鹑鹒鹓鹔鹕鹖鹗鹘鹙鹚鹛鹜鹝鹞鹟鹠鹡鹢鹣鹤鹥鹦鹧鹨鹩鹪鹫鹬鹭鹮鹯鹰鹱鹲鹳鹴鹾麦麸麹麺黄黉黡黩黪黾鼋鼌鼍鼹齐齑齿龀龁龂龃龄龅龆龇龈龉龊龋龌龙龚龛龟鿎鿏鿒鿔"
].join(""));

/// Latin words that are normal inside Chinese or Japanese text: app and
/// service names, office shorthand, and the few English loanwords Taiwan
/// speech uses as-is. Words the user typed in their own situation are allowed
/// too (see strayLatin), so "tag", "LINE群組" or a product name they used
/// never trigger a retry.
const LATIN_OK = new Set([
  "app", "apps", "line", "ppt", "kpi", "ktv", "ceo", "cfo", "npc", "mrt", "ptt",
  "sns", "vip", "diy", "pdf", "dcard", "iphone", "ipad", "android", "google",
  "gmail", "email", "mail", "youtube", "youtuber", "netflix", "threads",
  "instagram", "facebook", "discord", "slack", "teams", "excel", "word", "zoom",
  "uber", "ubereats", "foodpanda", "switch", "steam", "wifi", "tiktok", "case",
  "deadline", "call", "tag", "high", "low",
  // Internet shorthand and the code-switching Taiwan chat uses as-is (review
  // 2026-10-22: these cost an unneeded retry). Japanese laughter (www…) is
  // matched separately in strayLatin.
  "lol", "lmao", "omg", "omfg", "wtf", "orz", "btw", "okay", "sorry", "care", "chill"
]);

/// Remove markdown the app would show literally: headings, bold / italic /
/// strikethrough pairs, inline code, list and quote markers at line start,
/// and the two-space hard line break. A marker glued to a Latin letter or
/// digit is left alone, so censoring ("f*ck", "sh*t") and snake_case survive;
/// CJK text has no spaces, so a CJK neighbour does not block the match.
export function stripMarkdown(text) {
  if (!text) return "";
  let t = String(text);
  t = t.replace(/^[ \t]{0,3}#{1,6}[ \t]+/gm, "");
  t = t.replace(/^[ \t]*>[ \t]?/gm, "");
  t = t.replace(/^[ \t]*[-*•][ \t]+/gm, "");
  t = t.replace(/`([^`\n]+)`/g, "$1");
  const pairs = [
    /(^|[^A-Za-z0-9*])(\*{1,3})(?=[^\s*])([^*\n]*?[^\s*])\2(?![A-Za-z0-9*])/gm,
    /(^|[^A-Za-z0-9_])(_{1,2})(?=[^\s_])([^_\n]*?[^\s_])\2(?![A-Za-z0-9_])/gm,
    /(^|[^~])(~~)(?=[^\s~])([^~\n]*?[^\s~])\2(?!~)/gm
  ];
  for (let pass = 0; pass < 3; pass++) {
    const before = t;
    for (const re of pairs) t = t.replace(re, "$1$3");
    if (t === before) break;
  }
  // Orphan runs of 2+ asterisks (an unclosed **bold) go too — except
  // self-censoring: a run glued to Latin letters on both sides ("f**k",
  // "a**hole", "f***ing") or closing a one- or two-letter fragment ("sh**",
  // "my a**"). Stripping those turned them into "fk" / "sh" / "ahole".
  t = t.replace(/\*{2,}/g, (run, at, s) => {
    const before = s.slice(0, at);
    const glued = /[A-Za-z0-9]$/.test(before);
    if (glued && /^[A-Za-z0-9]/.test(s.slice(at + run.length))) return run;
    if (glued && /(?:^|[^A-Za-z0-9])[A-Za-z]{1,2}$/.test(before)) return run;
    return "";
  });
  t = t.replace(/[ \t]+\n/g, "\n");
  return t;
}

/// Example words a vent prompt has carried: every current per-script list
/// (src/vent_prompt.js VOICES) plus the lists the pre-v1.7-cleanup prompt
/// sent, which is what the measured dump printed. A trailing bracketed list is
/// only removed when it is made of these words.
const OLD_PROMPT_WORDS = [
  "うるせえ", "マジで", "ふざけんな", "いい加減にしろ", "ありえねえ", "クソ", "クソが", "ふざけるな", "ばかやろう",
  "他媽的", "老子", "特麼", "服了", "裝什麼裝", "煩死了", "傻逼", "操", "幹", "滾", "神經病",
  "他妈的", "特么", "装什么装", "烦死了", "卧槽", "神经病", "尼玛", "屁话", "你妈", "操你妈"
];
const EXAMPLE_WORDS = [...new Set([
  ...OLD_PROMPT_WORDS,
  ...Object.values(VOICES).flatMap((v) => Object.values(v.vocab || {}))
    .flatMap((list) => String(list).split(/[、,，]\s*/))
].map((w) => w.trim()).filter((w) => w && !/[A-Za-z]/.test(w)))];

/// Drop a trailing bracketed group of two or more short, comma-separated
/// CJK items when at least half of them are the prompt's example words — the
/// word list printed after the draft. A single aside such as "(笑)", a genuine
/// aside such as "（煩、累）", a bracketed sentence, or anything with Latin
/// letters (an English aside like "(seriously, wtf)") is kept.
export function stripWordListTail(text) {
  const t = String(text || "");
  const m = t.match(/\s*[（(]([^()（）\n]{1,60})[)）]\s*$/);
  if (!m) return t;
  const items = m[1].split(/[、,，/／;；]/).map((s) => s.trim()).filter(Boolean);
  const listy = items.length >= 2 &&
    items.every((s) => s.length <= 10 && !/[。！？.!?A-Za-z\s]/.test(s));
  if (!listy) return t;
  const fromPrompt = items.filter((s) => EXAMPLE_WORDS.some((w) => s.includes(w))).length;
  return fromPrompt * 2 >= items.length ? t.slice(0, m.index).trimEnd() : t;
}

/// The cosmetic cleanup, never returning less than it was given: if stripping
/// would leave nothing, the original (trimmed) text stands.
export function cleanVentText(text) {
  const original = String(text || "").trim();
  const cleaned = stripWordListTail(stripMarkdown(original)).trim();
  return cleaned || original;
}

/// Runs of 3+ Latin letters in a zh / ja draft that are neither on the
/// allow-list, nor words the user typed, nor Japanese laughter (www…). Other
/// languages are never checked.
export function strayLatin(text, locale, situation = "") {
  const code = String(locale || "").toLowerCase();
  if (!code.startsWith("zh") && !code.startsWith("ja")) return [];
  const own = new Set((String(situation || "").match(/[A-Za-z]{3,}/g) || []).map((w) => w.toLowerCase()));
  return (String(text || "").match(/[A-Za-z]{3,}/g) || [])
    .filter((w) => !LATIN_OK.has(w.toLowerCase()) && !own.has(w.toLowerCase()) && !/^w+$/i.test(w));
}

/// Simplified-only characters in a Traditional Chinese draft ([] for every
/// other locale).
export function simplifiedChars(text, locale) {
  if (!isTraditionalChinese(locale)) return [];
  return [...String(text || "")].filter((c) => SIMPLIFIED_ONLY.has(c));
}

/// A unit of 2–4 Han / kana characters said three or more times in a row
/// (「根本根本根本」) in a zh / ja draft: the model stuck on repeat. Laughter,
/// interjections and one character over and over (哈哈哈哈哈哈, ねえねえねえ,
/// 滾滾滾滾滾滾) are not counted; a word said twice (「很長很長」) never is.
/// Returns the repeated units.
const REPEAT = /([\u3040-\u30ff\u3400-\u9fff]{2,4})\1{2,}/gu;
const INTERJECTION = /^[哈呵嘻嘿啊喔哦欸吼齁啦嗚嗯呀耶あぁいぃうぅえぇおぉねよなわっーアイウエオ]+$/u;
export function repeatedUnits(text, locale) {
  const code = String(locale || "").toLowerCase();
  if (!code.startsWith("zh") && !code.startsWith("ja")) return [];
  return [...String(text || "").matchAll(REPEAT)].map((m) => m[1])
    .filter((u) => new Set(u).size > 1 && !INTERJECTION.test(u));
}

// Common single-character surnames (Taiwan and mainland lists, both scripts).
const SURNAMES = new Set([..."陳陈林黃黄張张李王吳吴劉刘蔡楊杨許许鄭郑謝谢郭洪曾邱廖賴赖周徐蘇苏葉叶莊庄呂吕江何蕭萧羅罗高潘簡简朱鍾钟彭游詹胡施沈余趙赵盧卢梁顏颜柯孫孙魏翁戴范宋方鄧邓杜傅侯曹薛丁卓阮馬马董唐藍蓝蔣蒋石古紀纪姚連连馮冯歐欧程湯汤田康姜白汪鄒邹尤巫黎涂龔龚嚴严韓韩袁金童陸陆夏柳邵錢钱伍倪溫温譚谭熊任秦顧顾毛章史萬万俞雷崔尹孔辛賀贺龍龙段郝邢孟喬乔賈贾鄔邬焦付覃"]);
// What typically follows a name used as the subject or object in a vent:
// 「陳志明又在…」「王强把…」. Generic followers (是 / 的 / 在 / 都 / punctuation)
// are left out on purpose: with them 「紀念日，」「高鐵的…」 would look like
// names.
// 在 added in 1.9.0 (Q2a): 「同事陳志明在週會上…」 was missed and 陳志明 reached
// 2 of 24 zh_TW drafts on the bench.
const NAME_FOLLOWERS = new Set([..."又把說说講讲跟竟居每還还就也被給给叫問问突老總总再已在"]);
// What comes right before a name: the end of a role word (老闆 / 同事 / 主管 /
// 室友 / 學長 …), a preposition, or the start of a sentence. Without this,
// 「在周会上说」「让我周末把」 read as names.
const NAME_PRECEDERS = new Set([..."闆板事管司長长友姊姐哥弟妹爸媽妈公婆舅叔姨嫂師师生學学員员東东客任跟和被對对給给叫找問问幫帮"]);
const NOT_NAMES = new Set(["周末", "週末", "周一", "周二", "周三", "周四", "周五", "周六", "周日", "周會", "周会", "周年", "方案", "方法", "高鐵", "高铁", "馬上", "马上", "萬一", "万一", "任何", "何必", "連續", "连续", "金額", "金额"]);
const HAN = /[\u3400-\u9fff]/;

/// Names of people in a situation. Chinese: a common surname plus one or two
/// more Han characters, right after a role word, a preposition or the start of
/// a sentence, and followed by one of NAME_FOLLOWERS (「慣老闆陳志明又…」
/// 「同事王强把…」). English: a capitalised word right after a role word ("my
/// manager Kevin", "my roommate Jess"; the role word in lower case, as in a
/// sentence, so a title like "Roommate Group" is not read as one), so places
/// and products ("in Vegas", "on Slack") never count. Deliberately narrow — a miss only means the name
/// is left to the prompt, as before, while a false hit would make a retry
/// prefer a draft without an ordinary word. Japanese and Korean return [].
const EN_ROLE_NAME = /\b(?:manager|boss|supervisor|co-?worker|colleague|room-?mate|flatmate|housemate|landlord|landlady|neighbou?r|friend|bestie|boyfriend|girlfriend|husband|wife|partner|ex|sister|brother|cousin|mom|mum|mother|dad|father|aunt|uncle|teacher|professor|coach|classmate|teammate|client|customer|son|daughter|in-law)\s+([A-Z][a-z]{2,})\b/g;
const EN_NOT_NAMES = new Set(["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday",
  "January", "February", "March", "April", "June", "July", "August", "September", "October", "November", "December"]);
export function situationNames(situation, locale) {
  const code = String(locale || "").toLowerCase();
  const s = String(situation || "");
  if (code.startsWith("zh")) return withBareNames(chineseNames(s), chineseBareNames(s));
  if (code.startsWith("ja")) return withBareNames(japaneseNames(s), japaneseBareNames(s));
  if (code.startsWith("ko")) return [];
  const roleNames = [...new Set([...s.matchAll(EN_ROLE_NAME)].map((m) => m[1])
    .filter((n) => /^[A-Z]/.test(n) && !EN_NOT_NAMES.has(n) && !LATIN_OK.has(n.toLowerCase())))];
  return withBareNames(roleNames, englishFirstNames(s));
}

/// The names found by the older, narrower rules first (their order is relied
/// on), then any bare name they missed. A bare name inside a full name already
/// found (志明 in 陳志明) is not listed twice.
function withBareNames(found, bare) {
  const out = [...found];
  for (const n of bare) if (!out.some((f) => f.includes(n) || n.includes(f))) out.push(n);
  return out;
}

// --- 1.9.1 P4: names typed without a surname or a role word ----------------------
// Q2a gate 2 (11-18) leaked 4/84 production-path drafts, all with names the rules
// above cannot see: 「臨櫃專員宗翰在…」, 「父の通夜の席で、直樹が…」,
// 「前男友阿哲分手後…」, and "Brenda showed up…" (sentence-initial, used once).
// Each detector below is narrow on purpose (see situationNames' note): a false
// hit makes the quality retry prefer a draft without an ordinary word.

// English: a capitalised word from a list of common first names and nicknames.
// Names that are also ordinary words count only when not starting a sentence
// ("Will you…", "Grace period…"); months, cities and assistant names are left
// out of the list entirely.
const EN_FIRST_NAMES = new Set(`Aaron Abby Abigail Adam Adrian Aiden Alan Albert Alex Alexander Alexis Alice Alicia Allison Amanda Amber Amy
  Andrea Andrew Andy Angela Anna Anne Annie Anthony Ashley Ava Barbara Becca Becky Ben Benjamin Beth Betty Bill Billy Blake Bob Bobby
  Brad Bradley Brandon Brenda Brent Brett Brian Brittany Brooke Bruce Bryan Caleb Cameron Carl Carla Carlos Carol Caroline Carrie Casey
  Cassie Catherine Cathy Chad Charles Charlie Chelsea Cheryl Chloe Chris Christian Christina Christine Christopher Cindy Claire Cody Colin
  Connor Courtney Craig Crystal Cynthia Dan Dana Daniel Danielle Danny Dave David Dean Debbie Deborah Denise Dennis Derek Diana Diane Dominic
  Donna Doug Douglas Drew Dustin Dylan Eddie Edward Elijah Elizabeth Ella Ellie Emily Emma Eric Erica Erin Ethan Evan Frank Gabriel Gabby Gary
  Gavin Greg Gregory Hailey Haley Hannah Harry Heather Helen Henry Holly Ian Isaac Isabella Jack Jackie Jacob Jake James Jamie Jan Jane Janet
  Jared Jason Jay Jeff Jeffrey Jen Jenna Jennifer Jenny Jeremy Jerry Jess Jesse Jessica Jill Jim Jimmy Joan Joanna Joe Joel Joey John Johnny
  Jon Jonathan Jose Joseph Josh Joshua Joyce Juan Judy Julia Julie Justin Kaitlyn Karen Kate Katelyn Katherine Kathy Katie Kayla Keith
  Kelly Ken Kenny Kevin Kim Kimberly Kris Kristen Kyle Lance Laura Lauren Leah Lee Leo Liam Linda Lindsay Lindsey Lisa Liz Logan Lori Lucas
  Lucy Luis Luke Lydia Lynn Maddie Maggie Mandy Marcus Margaret Maria Marie Marissa Mark Marty Mary Mason Matt Matthew Megan Meg
  Melanie Melissa Michael Michelle Mike Mikey Mindy Molly Monica Morgan Nancy Natalie Nate Nathan Nick Nicole Noah Olivia Owen Pam Pamela
  Patrick Patty Paul Peter Phil Rachel Randy Rebecca Riley Rob Robert Robin Ron Ronald Ross Ruth Ryan Sam Samantha Samuel Sara Sarah Scott
  Sean Seth Shannon Sharon Shawn Shelby Sophia Sophie Stacy Stephanie Steph Stephen Steve Steven Sue Susan Tammy Tanya Tara Taylor Ted Teresa
  Terry Tiffany Tim Timothy Tina Todd Tom Tommy Tony Tracy Travis Trevor Tyler Valerie Vanessa Vicky Vince Wayne Wendy Will William Zach
  Zachary Zoe Ashlyn Brianna Kendra Kirsten Priya Raj Wei Mei Hiro Ken Yuki`.split(/\s+/).filter(Boolean));
const EN_NAME_ALSO_WORD = new Set(["Will", "Bill", "Mark", "Rob", "Frank", "Jack", "Drew", "Sue", "Holly", "Amber", "Crystal",
  "Bob", "Jan", "Kim", "Lee", "Taylor", "Morgan", "Casey", "Lance", "Chad", "Dean", "Ken", "Jay"]);
function englishFirstNames(s) {
  const found = [];
  for (const m of s.matchAll(/\b([A-Z][a-z]{1,11})\b(?!['’]?[A-Z])/g)) {
    const w = m[1];
    if (!EN_FIRST_NAMES.has(w) || found.includes(w)) continue;
    const before = s.slice(0, m.index);
    const sentenceStart = /^[\s"“‘'(]*$/.test(before) || /[.!?…]["”’')]*\s+["“‘'(]*$/.test(before) || /\n\s*$/.test(before);
    if (sentenceStart && EN_NAME_ALSO_WORD.has(w)) continue;
    found.push(w);
  }
  return found;
}

// Chinese: a two-character given name (both characters common in given names,
// the pair not an ordinary word) or a nickname 阿X / 小X, where a name sits: at
// the start of a clause, after a role word (同事 / 專員 / 前男友 / 姑姑 …), or
// after a NAME_PRECEDERS character.
const ZH_GIVEN = new Set([...("雅婷怡君欣宜佳惠美淑玲芳慧瑜涵萱庭妤琪筠婕恩宸睿彥廷翔凱瑋維博文立安晨昱哲毅誠仁祥榮昌鴻國勝" +
  "雯珊蓉瑩靜蘭華芬珍秀麗鈺綺穎潔媛嫻薇茹菁琳瑤璇姿婉詩思品書語伶心若沛柔彤韻晴映姵妍妮紋甄嵐喬瑄翊霖澤浩軒皓宏輝銘鈞晉漢" +
  "磊霆峰崴謙奕韋宇冠承柏宗俊志建偉豪傑明嘉家翰威信智育德孟達寧綸倫盈筑蓁姍純貞梅春玉英鳳琴蓮嬌蕙采蕾苓瑀璟琦瑞祐佑煒耀揚陽杰" +
  "碩頡叡曜婕郁恬琬瑋鈴菲蓓鴻駿廷聖賢彬斌淳琛逸凡亭儀萍霈蔚" +
  "伟杰涛鹏辉军强勇静丽敏艳娟霞燕洁颖晶雪倩莹兰红刚帆鑫悦萌")]);
const ZH_ROLE_WORDS = ["前男友", "前女友", "男朋友", "女朋友", "實習生", "实习生", "同事", "專員", "专员", "主管", "老闆", "老板", "經理", "经理",
  "室友", "朋友", "好友", "閨蜜", "闺蜜", "鄰居", "邻居", "房東", "房东", "客戶", "客户", "店員", "店员", "組長", "组长", "助理", "同學", "同学",
  "學長", "学长", "學姊", "學姐", "学姐", "學妹", "学妹", "學弟", "学弟", "老師", "老师", "教練", "教练", "男友", "女友", "老公", "老婆", "前夫",
  "前妻", "姑姑", "阿姨", "舅舅", "叔叔", "伯伯", "嬸嬸", "表哥", "表姊", "表姐", "表弟", "表妹", "堂哥", "堂姊", "堂弟", "堂妹", "哥哥", "姊姊",
  "姐姐", "弟弟", "妹妹", "婆婆", "公公", "大嫂", "隊友", "队友", "組員", "组员", "夥伴", "伙伴", "業務", "业务", "客服", "會計", "会计", "秘書",
  "秘书", "司機", "司机", "網友", "网友", "學生", "学生", "主任", "店長", "店长", "總監", "总监", "副理", "協理", "协理", "保母", "保姆", "前任"];
// Ordinary words made of given-name characters, as they start a clause or
// follow a role word in a vent.
const ZH_NOT_BARE = new Set(["明明", "美國", "美国", "英國", "英国", "英文", "中文", "文明", "安心", "平安", "安靜", "安静", "平靜", "平静",
  "真心", "誠心", "诚心", "誠信", "诚信", "信心", "家家", "國家", "国家", "建國", "家庭", "心思", "春秋", "美麗", "美丽", "華麗", "华丽",
  "文書", "文书", "書信", "书信", "品質", "思念", "柔和", "純真", "纯真", "真誠", "真诚", "正義", "明年", "明星", "安寧", "安宁", "寧靜",
  "宏偉", "宏伟", "俊美", "英俊", "傑出", "杰出", "家用", "博士", "博文", "文字", "美好", "美心", "心愛", "心爱", "嘉義", "嘉义", "宜蘭",
  "宜兰", "台中", "陽明", "阳明", "信義", "信义", "文華", "文华", "國語", "国语", "語文", "语文", "家長", "家长", "明亮", "明智", "平凡",
  "凡事", "立刻", "立即", "立志", "志願", "建立", "成立", "國立", "国立", "安排", "達成", "达成", "傑作", "佳作", "美食", "家裡", "家里",
  "春天", "思考", "品味", "信用", "智慧", "育兒", "育儿", "德國", "德国", "冠軍", "冠军", "承認", "承认", "承諾", "承诺", "宗教", "俊俏",
  "志工", "建議", "建议", "偉大", "伟大", "豪華", "豪华", "嘉年", "家具", "威脅", "威胁", "信件", "智商", "寧可", "宁可", "倫理", "伦理",
  "純粹", "纯粹", "真的", "真是", "玉米", "英雄", "英語", "英语", "琴房", "蓮霧", "瑞士", "揚言", "扬言", "陽台", "阳台", "陽光", "阳光",
  "碩士", "硕士", "聖誕", "圣诞", "賢慧", "凡是", "儀式", "仪式", "亭子", "雪花", "红包", "紅包", "强调", "勇敢", "静静", "丽丽", "敏感",
  "洁癖", "晶片", "悦耳", "鑫鑫", "國華", "家豪宅"]);
const ZH_CLAUSE_START = /[，,。．.！!？?、；;：:「」『』（）()\s~～…—]/;
function zhNameSlot(s, i) {
  if (i === 0) return true;
  if (ZH_CLAUSE_START.test(s[i - 1]) || NAME_PRECEDERS.has(s[i - 1])) return true;
  return ZH_ROLE_WORDS.some((r) => s.slice(Math.max(0, i - r.length), i) === r);
}
function chineseBareNames(s) {
  const found = [];
  for (let i = 0; i + 1 < s.length; i++) {
    if (!zhNameSlot(s, i)) continue;
    const pair = s.slice(i, i + 2);
    const nickname = (pair[0] === "阿" || pair[0] === "小") && ZH_GIVEN.has(pair[1]) && pair !== "小心";
    const given = ZH_GIVEN.has(pair[0]) && ZH_GIVEN.has(pair[1]) && pair[0] !== pair[1];
    if (!nickname && !given) continue;
    if (ZH_NOT_BARE.has(pair) || ZH_NOT_BARE.has(s.slice(i, i + 3))) continue;
    if (!found.includes(pair)) found.push(pair);
  }
  return found;
}

// Japanese: a given name the surname rules miss, where a name sits — the start
// of a clause, after a hiragana particle, or right after a person word without
// の — and followed by a particle or an honorific. Kanji names must end in a
// character common at the end of given names (直樹, 美咲, 健太, 大樹); katakana
// names (ユウキ) must not contain ー and must not be a common loanword.
const JA_NAME_END = new Set([..."樹太郎子美香奈恵也介輔斗翔希菜彩愛乃紀雄史輝哉吾朗彦隆剛亮拓匠聡舞瞳遥茜楓梓杏雫穂華絵織汰咲萌優陽葵凛蓮悠湊颯翼"]);
const JA_NOT_BARE = new Set(["様子", "調子", "息子", "帽子", "椅子", "菓子", "女子", "男子", "双子", "王子", "弟子", "電子", "扇子", "障子",
  "賛美", "優美", "太陽", "雰囲気", "時代", "世代", "交代", "現代", "電気代", "部屋代", "食事代", "世紀", "風紀", "組織", "豪華", "中華",
  "線香", "香", "火花", "生花", "造花", "花火", "絶佳", "成功", "拓", "開拓", "完結", "選択", "希望", "期待", "最愛", "恋愛", "友愛",
  "相愛", "可愛", "樹", "冷蔵庫", "上司", "社長", "部長", "課長", "店長", "先輩", "後輩", "同僚", "家族", "彼女", "彼氏", "旦那",
  "演奏", "優秀", "最優", "優", "遥か", "輝き", "平和", "秀吉", "江戸", "近江", "上野", "野菜", "白菜", "前菜", "総菜", "惣菜", "定食", "給料",
  "立派", "派手", "彩", "色彩", "多彩", "精彩", "迫力", "台風", "旅行", "旅", "瞳", "目", "美容", "美術", "美人", "美味", "完璧", "芸術",
  "結婚", "誕生", "日曜", "土曜", "月曜", "火曜", "水曜", "木曜", "金曜"]);
const JA_KATAKANA_NOT_NAMES = new Set(["スマホ", "バイト", "ライン", "メモ", "ドア", "シフト", "レジ", "ネット", "アプリ", "カフェ", "ランチ",
  "パート", "ママ", "パパ", "ママ友", "ルームメイト", "クラスメイト", "トイレ", "ゴミ", "テレビ", "ホテル", "タクシー", "バス", "スーツ", "シャツ",
  "ケーキ", "コンビニ", "スタバ", "マック", "インスタ", "ツイッター", "エクセル", "ワード", "パソコン", "スマートフォン", "セミナー", "マルチ", "サークル",
  "グループ", "チーム", "プロジェクト", "メンバー", "ミス", "ストレス", "マナー", "ルール", "プラン", "コース", "サイト", "ゲーム", "アニメ", "ドラマ",
  "イヤホン", "シャワー", "キッチン", "リビング", "ソファ", "ベッド", "カード", "ポイント", "クーポン", "セール", "ブランド", "デート", "プレゼント",
  "コバエ", "ワイン", "ベランダ", "フロント", "クソ", "シミ", "ゴキブリ", "ペット", "マンション", "アパート", "オフィス"]);
const JA_FOLLOW = "(?:が|は|に|を|と|って|も|から|の|ちゃん|くん|君|さん)";
function japaneseBareNames(s) {
  const found = [];
  const add = (n) => { if (n && !found.includes(n) && !JA_NOT_BARE.has(n) && !JA_KATAKANA_NOT_NAMES.has(n) && !JA_PERSON_WORDS.includes(n)) found.push(n); };
  const kanji = `([\u4E00-\u9FFF々]{1,2}[${[...JA_NAME_END].join("")}])`;
  const kata = "([\u30A1-\u30FA]{2,5})";
  // A kanji given name at a clause start or after a hiragana particle.
  for (const m of s.matchAll(new RegExp(`(?:^|[、。！？!?「」\\s]|[\u3041-\u3096])${kanji}${JA_FOLLOW}`, "g"))) add(m[1]);
  // A katakana given name only at the very start, followed by は / が: after 、 or a
  // particle too many loanwords look the same (コバエが, ワインの, フロントに).
  for (const m of s.matchAll(new RegExp(`^[「\\s]*${kata}(?:が|は)`, "g"))) add(m[1]);
  // Any of them right after a person word, without の.
  const person = JA_PERSON_WORDS.join("|");
  for (const m of s.matchAll(new RegExp(`(?:${person})(${kanji.slice(1, -1)}|[\u30A1-\u30FA]{2,5})${JA_FOLLOW}`, "g"))) add(m[1]);
  // A katakana or kanji name with ちゃん / くん / 君 (an honorific is a strong sign on its own).
  for (const m of s.matchAll(/([\u4E00-\u9FFF]{1,3}|[\u30A1-\u30FA]{2,5})(?:ちゃん|くん|君)/g)) {
    if (!/^(?:赤|兄|姉|弟|妹|お兄|お姉|爺|婆)$/.test(m[1])) add(m[1]);
  }
  return found.filter((n) => !/ー/.test(n));
}

// 1.9.0 Q2a: Japanese had no name detection, so 「同僚の田中が…」 and
// 「元カレの健太が…」 came back as 田中 / 健太 in 5 of 17 Pro 痛罵 takes and
// at the same rate in single drafts (bench 11-18). Deliberately narrow, like
// chineseNames: a common surname followed by an honorific or a particle, or a
// person word + の + a 1–4 character kanji/katakana word + an honorific or a
// particle that is not a common noun (「同僚の資料を」 is not a name).
const JA_SURNAMES = ["佐藤", "鈴木", "高橋", "田中", "伊藤", "渡辺", "渡部", "山本", "中村", "小林", "加藤", "吉田",
  "山田", "佐々木", "松本", "井上", "木村", "斎藤", "斉藤", "清水", "山崎", "池田", "橋本", "阿部", "山下", "中島", "石井", "小川", "前田", "岡田", "長谷川", "藤田", "後藤", "近藤", "村上", "遠藤", "青木", "坂本",
  "福田", "太田", "西村", "藤井", "金子", "岡本", "藤原", "中野", "三浦", "原田", "中川", "松田", "竹内", "小野",
  "田村", "中山", "和田", "石田", "森田", "上田", "柴田", "酒井", "工藤", "横山", "宮本", "内田",
  "高木", "安藤", "谷口", "大野", "丸山", "今井", "高田", "藤本", "武田", "村田", "上野", "杉山", "増田", "小島",
  "平野", "大塚", "久保", "松井", "岩崎", "桜井", "野口", "松尾", "菊地", "木下", "野村", "新井", "渡邊"];
const JA_PERSON_WORDS = ["同僚", "上司", "部長", "課長", "係長", "先輩", "後輩", "同期", "友達", "友人", "親友", "元カレ",
  "元カノ", "元彼", "元夫", "元妻", "彼氏", "彼女", "夫", "妻", "旦那", "嫁", "兄", "姉", "弟", "妹", "いとこ",
  "ルームメイト", "店長", "大家", "隣人", "義母", "義父", "義姉", "義妹", "クラスメイト", "担任", "部下", "社長",
  "知り合い", "幼なじみ", "幼馴染", "ママ友", "パート"];
const JA_HONORIFIC = "(?:さん|くん|君|ちゃん|氏|様)";
const JA_PARTICLE = "(?:が|は|に|を|と|って|から|も|、)";
const JA_NOT_NAMES = new Set(["資料", "仕事", "発言", "態度", "言葉", "都合", "部屋", "家", "車", "荷物", "手柄", "成果",
  "企画", "提案", "話", "顔", "気持ち", "機嫌", "物", "皿", "服", "弁当", "財布", "お金", "金", "誕生日", "予定", "約束",
  "浮気", "指示", "命令", "報告", "連絡", "返事", "せい", "ため", "方", "人", "子", "家族", "友達", "彼氏", "彼女",
  "会社", "職場", "机", "席", "分", "件", "こと", "もの", "ところ", "前", "後", "中", "ミス", "メール", "LINE", "ライン",
  "奥", "娘", "息子", "母", "父", "子供", "親", "旦那", "奥様", "お子", "家族"]);
// Surnames that are also place names (千葉, 宮崎, 石川, 山口) and the one-character 原 are left out on purpose.

function japaneseNames(s) {
  const found = new Set();
  for (const name of JA_SURNAMES) {
    if (new RegExp(`${name}${JA_HONORIFIC}|${name}${JA_PARTICLE}`).test(s)) found.add(name);
  }
  const person = JA_PERSON_WORDS.join("|");
  const re = new RegExp(`(?:${person})の([\u4E00-\u9FFF\u30A0-\u30FF]{1,4}?)(?=${JA_HONORIFIC}|${JA_PARTICLE})`, "g");
  for (const m of s.matchAll(re)) {
    if (!JA_NOT_NAMES.has(m[1]) && !JA_PERSON_WORDS.includes(m[1])) found.add(m[1]);
  }
  return [...found];
}

function chineseNames(s) {
  const found = new Set();
  for (let i = 0; i < s.length; i++) {
    if (!SURNAMES.has(s[i])) continue;
    const prev = i > 0 ? s[i - 1] : "";
    if (prev && HAN.test(prev) && !NAME_PRECEDERS.has(prev)) continue;
    // 1.9.1 P4: 「對方總說」 is not a name 方總 (the surname character ends a
    // common word), and 錢 / 钱 in a vent is money (「錢再不還」「錢不用還」).
    if (prev && SURNAME_IN_WORD.has(prev + s[i])) continue;
    if (s[i] === "錢" || s[i] === "钱") continue;
    for (const len of [3, 2]) {
      const name = s.slice(i, i + len);
      const next = s[i + len];
      if (name.length === len && [...name].every((c) => HAN.test(c)) && next && NAME_FOLLOWERS.has(next) &&
          !NOT_NAMES.has(name.slice(0, 2))) {
        found.add(name);
        break;
      }
    }
  }
  return [...found];
}

// Titles that follow a surname when a person is named by role: 陳主管,
// 王經理, 林老師, 張總, 李姐 (both scripts; the two-character titles first,
// then the one-character ones, so 「陳總監」 is found as 陳總).
const TITLES = ["主管", "經理", "经理", "老闆", "老板", "老師", "老师", "先生", "小姐", "太太", "主任",
  "組長", "组长", "課長", "课长", "科長", "科长", "處長", "处长", "部長", "部长", "店長", "店长",
  "副理", "協理", "协理", "襄理", "特助", "秘書", "秘书", "教授", "醫師", "医师", "醫生", "医生",
  "律師", "律师", "同學", "同学", "學長", "学长", "學姊", "學姐", "学姐", "學弟", "学弟", "學妹", "学妹",
  "阿姨", "師傅", "师傅", "董", "總", "总", "哥", "姐", "姊"];
// Common words that END in a surname character, so the character is not a
// surname there: 「對方主管」 is not 方主管, 「每周主管會議」 is not 周主管.
const SURNAME_IN_WORD = new Set(["對方", "对方", "雙方", "双方", "甲方", "乙方", "官方", "地方", "一方", "各方", "警方", "校方",
  "每周", "上周", "下周", "本周", "這周", "这周", "一周", "两周", "兩周", "提高", "最高", "很高", "太高",
  "責任", "责任", "主任", "信任", "擔任", "担任", "現金", "现金", "資金", "资金", "獎金", "奖金", "租金",
  "明白", "告白", "坦白", "空白", "工程", "課程", "课程", "過程", "过程", "流程", "行程", "歷史", "历史",
  "文章", "健康", "行李", "森林", "手段", "其余", "支付", "預付", "预付", "應付", "应付",
  "任何", "如何", "為何", "为何", "奈何", "幾何", "几何", "有錢", "有钱", "金錢", "金钱", "千萬", "千万"]);
// 總 / 总 starts ordinary words too: 總共, 總算, 總之, 總是.
const NOT_AFTER_ZONG = new Set([..."共算之是"]);

/// Surname + title forms of the people a Chinese situation names, as they
/// appear in `text`: for 「慣老闆陳志明…」 a draft's 「陳主管」 or 「陳先生」.
/// Only surnames taken from a name detected in THIS situation count, so an
/// unrelated 「王經理」 never does. Deliberately narrow, like situationNames.
///
/// Used only for drafts written in a Pro style's voice (index.js passes
/// `{ titles: true }` to echoedNames / stripNameAddress / draftDefects): a
/// polite or formal voice is what reached for 「陳主管欸」 (style gate
/// 2026-10-22). Unstyled Vent / Feral drafts keep exactly HEAD 4ed652f's name
/// handling (full names only) until the owner decides otherwise.
export function surnameTitles(text, locale, situation = "") {
  const code = String(locale || "").toLowerCase();
  if (!code.startsWith("zh")) return [];
  const t = String(text || "");
  const surnames = new Set(situationNames(situation, locale).map((n) => n[0]));
  const found = new Set();
  for (const surname of surnames) {
    for (let i = t.indexOf(surname); i !== -1; i = t.indexOf(surname, i + 1)) {
      if (i > 0 && SURNAME_IN_WORD.has(t[i - 1] + surname)) continue;
      const title = TITLES.find((x) => t.startsWith(x, i + 1));
      if (!title) continue;
      if ((title === "總" || title === "总") && NOT_AFTER_ZONG.has(t[i + 2] || "")) continue;
      found.add(surname + title);
    }
  }
  return [...found];
}

/// The situation's names that a draft repeats (English: as a whole word),
/// and, with `titles` (styled drafts only), a detected Chinese name's surname
/// followed by a title.
export function echoedNames(text, locale, situation = "", { titles = false } = {}) {
  const t = String(text || "");
  const full = situationNames(situation, locale)
    .filter((n) => (/^[A-Za-z]/.test(n) ? new RegExp(`\\b${n}\\b`).test(t) : t.includes(n)));
  return titles ? [...new Set([...full, ...surnameTitles(t, locale, situation)])] : full;
}

/// Remove a name from the situation where the draft uses it to address that
/// person: opening the draft (「陳志明你又…」 → 「你又…」, 「王强，你…」 → 「你…」,
/// 「陳主管，你…」 → 「你…」 with `titles`, "Kevin, you…" → "You…") or, in
/// English, closing a sentence ("Fuck you, Kevin." → "Fuck you."). In those
/// positions the name is a vocative, so dropping it keeps the sentence whole;
/// anywhere else the text is left alone (and the quality retry sees the name).
export function stripNameAddress(text, locale, situation = "", { titles = false } = {}) {
  let t = String(text || "");
  const names = situationNames(situation, locale);
  for (const name of titles ? [...names, ...surnameTitles(t, locale, situation)] : names) {
    const latin = /^[A-Za-z]/.test(name);
    const lead = (t.match(/^(\s*[「『“"]?)/) || ["", ""])[1];
    if (t.startsWith(name, lead.length) && !(latin && /^[a-z]/.test(t[lead.length + name.length] || ""))) {
      const rest = t.slice(lead.length + name.length);
      if (!latin && /^[你妳]/.test(rest)) t = lead + rest;
      else if (/^\s*[，,、：:！!—]\s*\S/.test(rest)) {
        const after = rest.replace(/^\s*[，,、：:！!—]\s*/, "");
        t = lead + (latin ? after[0].toUpperCase() + after.slice(1) : after);
      }
    }
    if (latin) t = t.replace(new RegExp(`,\\s*${name}(?=\\s*[.!?])`, "g"), "");
  }
  return t;
}

/// 1.9.1 P4: the last step for a name that survived the quality retry (dev
/// 12-01: 2/84 drafts still named 田中 / 佐々木 after the retry, in production's
/// code as well). Every name echoedNames finds becomes a generic reference, so
/// a Vent/Feral draft never carries the person's name. English names are
/// replaced as whole words, keeping a possessive ("Brenda's" → "that person's").
const NAME_STAND_IN = { hant: "那傢伙", hans: "那家伙", ja: "あいつ", en: "that person" };
export function replaceNames(text, locale, situation = "", { titles = false } = {}) {
  let t = String(text || "");
  const code = String(locale || "").toLowerCase();
  const key = code.startsWith("zh") ? (isTraditionalChinese(locale) ? "hant" : "hans")
    : code.startsWith("ja") ? "ja" : code.startsWith("ko") ? null : "en";
  if (!key) return t;
  const stand = NAME_STAND_IN[key];
  const names = echoedNames(t, locale, situation, { titles }).sort((a, b) => b.length - a.length);
  for (const name of names) {
    if (/^[A-Za-z]/.test(name)) {
      t = t.replace(new RegExp(`\\b${name}\\b`, "g"), (m, offset) => {
        const atStart = /^[\\s"“‘'(]*$/.test(t.slice(0, offset)) || /[.!?…]["”’')]*\\s+["“‘'(]*$/.test(t.slice(0, offset));
        return atStart ? stand[0].toUpperCase() + stand.slice(1) : stand;
      });
    } else {
      t = t.split(name).join(stand);
    }
  }
  return t;
}

/// What is wrong with a draft that only a new draft can fix. `titled` lists
/// the surname + title forms among `names` (always empty without `titles`);
/// it only adds a clause to the retry nudge, so it is not counted twice.
export function draftDefects(text, locale, situation = "", { titles = false } = {}) {
  const latin = strayLatin(text, locale, situation);
  const simplified = simplifiedChars(text, locale);
  const repeats = repeatedUnits(text, locale);
  const names = echoedNames(text, locale, situation, { titles });
  const titled = titles ? surnameTitles(text, locale, situation) : [];
  return { latin, simplified, repeats, names, titled, count: latin.length + simplified.length + repeats.length + names.length };
}

/// True when draft `b` is better than draft `a`: fewer of the user's names,
/// then fewer defects overall.
export function fewerDefects(b, a) {
  if (b.names.length !== a.names.length) return b.names.length < a.names.length;
  return b.count < a.count;
}

/// The defect kinds present, for the operational log (never the words).
export function defectKinds(defects) {
  return ["latin", "simplified", "repeats", "names"].filter((k) => defects && defects[k] && defects[k].length > 0);
}

/// The model for the one quality retry: the model that just answered, so the
/// retry is a fresh draft from the same model with a nudge. If the provider
/// did not say which model answered, the same list the successful call sent
/// (OpenRouter routes it the same way). Never a model that already failed in
/// this request: `candidates` is the list of the call that succeeded.
///
/// Why not the fallback model (the first version did that): forced onto
/// qwen3-next-80b-a3b-instruct with this prompt, 4 of 4 Chinese drafts named
/// the person from the user's situation (陳志明 ×3, 王强 ×1), usually as the
/// first word, against the explicit no-names rule; the primary named nobody
/// in 23 gate drafts (gate 2026-10-22). Retrying there swapped a stray English
/// word for an identifying detail that may end up on a share image. And after
/// a tail retry the old choice went back to the primary that had just failed.
export function retryModels(candidates, used) {
  const list = (candidates || []).filter(Boolean);
  if (used && list.includes(used)) return [used];
  return list;
}

/// One extra line for the retry's user prompt, naming the kind of defect —
/// never quoting the draft. The surname + title clause is added only when
/// draftDefects found that form (styled drafts only), so every other retry
/// prompt is unchanged — including one for a full name that merely looks like
/// surname + title (「陳先生又…」 detected as the name 陳先生).
export function retryNudge(defects, locale) {
  const latin = Boolean(defects && defects.latin && defects.latin.length > 0);
  const simp = Boolean(defects && defects.simplified && defects.simplified.length > 0);
  const rep = Boolean(defects && defects.repeats && defects.repeats.length > 0);
  const names = Boolean(defects && defects.names && defects.names.length > 0);
  const titled = names && Boolean(defects.titled && defects.titled.length > 0);
  if (!latin && !simp && !rep && !names) return "";
  const code = String(locale || "").toLowerCase();
  const parts = [];
  if (isTraditionalChinese(locale)) {
    if (latin && simp) parts.push("這次全文只用中文，不要夾英文單字，而且每一個字都要是繁體字。");
    else if (latin) parts.push("這次全文只用中文，不要夾英文單字。");
    else if (simp) parts.push("這次每一個字都要是繁體字，不要出現任何簡體字。");
    if (rep) parts.push("同一個詞不要連著重複。");
    if (names) parts.push("不要寫出任何人名，連開頭稱呼也不要，用「那個主管」「對方」這類稱呼。");
    if (titled) parts.push("也不要用姓氏加職稱的叫法，只寫職稱或「對方」。");
  } else if (code.startsWith("zh")) {
    if (latin) parts.push("这次全文只用中文，不要夹英文单词。");
    if (rep) parts.push("同一个词不要连着重复。");
    if (names) parts.push("不要写出任何人名，连开头称呼也不要，用「那个领导」「对方」这类称呼。");
    if (titled) parts.push("也不要用姓氏加职称的叫法，只写职称或「对方」。");
  } else if (code.startsWith("ja")) {
    if (latin) parts.push("今回は英単語を混ぜず、すべて日本語で書くこと。");
    if (rep) parts.push("同じ言葉を続けて繰り返さないこと。");
    if (names) parts.push("人の名前は一切書かないこと(呼びかけも不可)。「あいつ」「あんた」や「上司」「元カレ」のような呼び方にする。");
  } else if (names) {
    parts.push("Do not use anyone's name anywhere, not even to address them; say \"you\" or their role.");
  }
  return parts.join("");
}
