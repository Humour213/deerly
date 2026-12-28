package com.deerly.app.data

import kotlinx.serialization.Serializable
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json
import java.time.Instant
import java.time.LocalDate
import java.time.LocalTime
import java.time.ZoneId
import kotlin.math.exp
import kotlin.math.roundToInt

// 本文件对应鸿蒙端 common/Data.ets：模型、默认数据、纯逻辑与文案。
// 不依赖 Android API，方便在 JVM 单测里与 Web / 鸿蒙端做逻辑对拍。

@Serializable
data class Entry(
    var id: String = "",
    var ts: Long = 0L,
    var dur: Int = 0,
    var mood: Int = 0,
    var tags: MutableList<String> = mutableListOf(),
    var note: String = "",
    var site: String = "",
    /** 网页快捷起飞时记录的具体页面网址（如某个视频页），普通记录为空串。 */
    var url: String = "",
    var dest: String = "",
    var gate: String = "",
    var seat: String = "",
    var hideTime: Boolean = false,
    var img: String = ""
)

@Serializable
data class Profile(
    var name: String = "机长",
    var pass: String = "",
    /** 是否开启解锁口令；关闭后打开应用不再验证口令（计算器外壳也一并不再上锁）。 */
    var passOn: Boolean = true,
    var shell: Boolean = true,
    var sound: Boolean = true,
    var age: Int = 0,
    var gender: String = "",
    /** 头像：空 = 昵称首字渐变；"lv01".."lv11" = 内置鹿等级头像；其余为相册导入的本地图片路径。 */
    var avatar: String = "",
)

@Serializable
data class DB(
    var v: Int = 1,
    var onboarded: Boolean = false,
    var profile: Profile = Profile(),
    var entries: MutableList<Entry> = mutableListOf(),
    var sites: MutableList<String> = mutableListOf(),
    var trash: MutableList<String> = mutableListOf(),
    var sage: MutableList<String> = mutableListOf(),
    var siteNames: MutableMap<String, String> = mutableMapOf(),
    var siteApps: MutableMap<String, String> = mutableMapOf(),
    var siteAppNames: MutableMap<String, String> = mutableMapOf(),
    var stardust: Long = 0L,
    var skin: String = "moss",
    var owned: MutableList<String> = mutableListOf("moss"),
    var day: Boolean = false,
    /** 显示模式：day 白天 / night 黑夜 / auto 跟随系统；空串表示旧数据尚未迁移，由 normalize 补齐。 */
    var dayMode: String = "",
    var fortuneDate: String = "",
    var fortuneIdx: Int = -1,
    var restored: Int = 0,
    var achReady: Boolean = false,
    var achSeen: MutableList<String> = mutableListOf()
)

data class SkinDef(val id: String, val name: String, val desc: String, val price: Int)

data class SkinPalette(
    val l1: String,
    val l2: String,
    val l3: String,
    val l4: String,
    val st: String,
    val am1: String,
    val am2: String,
    val am3: String,
    val am4: String,
    val bg1: String,
    val bg2: String,
    val accent: String,
    val accentInk: String,
    val accentSoft: String,
    val accentDeep: String,
    val accentRgb: String,
    val hero: List<Pair<String, Double>>,
    val art: List<Pair<String, Double>>
)

data class Achievement(
    val id: String,
    val name: String,
    val condition: String,
    val target: Int,
    val value: Int,
    val icon: String,
    val hidden: Boolean = false
)

data class SiteStat(val site: String, val name: String, var count: Int, var last: Long)

data class WeekDay(
    val key: String,
    val label: String,
    var count: Int,
    val ts: Long,
    val today: Boolean
)

data class WeekInfo(
    val days: List<WeekDay>,
    val total: Int,
    val topPeriod: String,
    val topMood: String,
    val dust: Long
)

data class GrowthLevel(
    val level: Int,
    val name: String,
    val at: Int,
    val quote: String
)

data class GrowthInfo(
    val level: Int,
    val name: String,
    val nextAt: Int,
    val nextName: String,
    val pct: Int,
    val quote: String,
    val days: Int
)

/** 鹿角成长 11 阶：称号 / 所需起飞天数 / 梗句（斗破苍穹原文微改）。 */
val GROWTH_LEVELS: List<GrowthLevel> = listOf(
    GrowthLevel(1, "鹿之气", 0, "鹿之力，三段！"),
    GrowthLevel(2, "鹿者", 3, "三十年河东，三十年河西，莫欺少年鹿穷！"),
    GrowthLevel(3, "鹿师", 7, "幼鹿已长，当空而舞，年少不狂枉少年。"),
    GrowthLevel(4, "大鹿师", 14, "一头咬人的鹿并不可怕，可怕的是，这头鹿，懂得隐忍……"),
    GrowthLevel(5, "鹿灵", 30, "这种天赋，就算是放眼整个鹿气大陆，都是凤毛麟角的存在。"),
    GrowthLevel(6, "鹿王", 60, "此鹿不可留，待我回族定要带强者将其铲除。"),
    GrowthLevel(7, "鹿皇", 100, "每一个级别都是一道难以跨越的鸿沟，很多鹿都是停留在这个级别一辈子都无法突破。"),
    GrowthLevel(8, "鹿宗", 150, "鹿宗强者，恐怖如斯！"),
    GrowthLevel(9, "鹿尊", 220, "鹿尊强者，竟然恐怖如斯！"),
    GrowthLevel(10, "鹿圣", 300, "为得鹿角洒热血，我命由我不由天！"),
    GrowthLevel(11, "鹿帝", 365, "吾以鹿帝之名，赦天下美梦，听本帝号令！")
)

data class DestinationStat(
    val name: String,
    var count: Int,
    var last: Long,
    var id: String
)

data class WeeklyChallenge(
    val name: String,
    val value: Int,
    val target: Int,
    val done: Boolean,
    val pct: Int
)

const val APP_VERSION: String = "2.1.35"

const val C_DANGER = "#FF453A"

val MOODS: List<String> = listOf("", "有点空", "平静", "回神", "松弛", "尽兴")
/** 心情档位标签（去掉 0 档的占位空串，滑条用 0..4）。 */
val MOOD_LABELS: List<String> = MOODS.drop(1)
val DURS: List<Int> = listOf(10, 20, 30, 45, 60)
val TAGS: List<String> = listOf("熬夜", "解压", "睡前", "晨间", "无聊", "想念")
val WD: List<String> = listOf("周日", "周一", "周二", "周三", "周四", "周五", "周六")
val DEST: List<String> = listOf(
    "梦乡", "被窝", "云层之上", "贤者时间", "明天再说", "手机充电中", "月亮背面", "无网区",
    "热水澡", "凌晨电台", "棉花云", "软沙发", "慢车道", "甜筒星", "空教室", "海平面",
    "蓝屏前", "凌晨三点", "自然醒", "下个周末"
)
val GATES: List<String> = listOf("被窝", "床尾", "沙发", "窗边", "阳台", "书桌", "浴室门口", "地毯")
val SEATS: List<String> = listOf("1A", "2A", "2F", "3C", "4A", "5B", "6D", "7F")

val SKINS: List<SkinDef> = listOf(
    SkinDef("moss", "苔藓号", "初始涂装", 0),
    SkinDef("aurora", "极光号", "星尘兑换", 180),
    SkinDef("tangyuan", "汤圆号", "冬季限定", 220),
    SkinDef("neon", "霓虹号", "星尘兑换", 260)
)

/**
 * 黑夜模式调色板（对应 iOS 深色系统色）：
 * 背景近纯黑只带一层极轻的涂装色晕，卡片由系统灰（#1C1C1E / #2C2C2E）承担，
 * 涂装的主要区分交给强调色（Apple 系统色）与艺术品渐变。
 */
val PALETTES: Map<String, SkinPalette> = mapOf(
    // 苔藓号：Apple systemGreen + systemYellow
    "moss" to SkinPalette(
        l1 = "#0F2A1D", l2 = "#23945A", l3 = "#5BE38C", l4 = "#FFD60A", st = "#5BE38C",
        am1 = "#30D158", am2 = "#FFD60A", am3 = "#40C8E0", am4 = "#8FE388",
        bg1 = "#0B0C0B", bg2 = "#101712",
        accent = "#30D158", accentInk = "#8CEBA8", accentSoft = "#6BE08F", accentDeep = "#1E8A3C",
        accentRgb = "48,209,88",
        hero = listOf("#1C7A4A" to 0.0, "#0B2418" to 0.85),
        art = listOf("#5BE38C" to 0.0, "#1C8A52" to 0.52, "#0B2B1C" to 1.0)
    ),
    // 极光号：Apple systemBlue / systemCyan / systemIndigo
    "aurora" to SkinPalette(
        l1 = "#0B1B3F", l2 = "#1F6FEB", l3 = "#64D2FF", l4 = "#BF5AF2", st = "#64D2FF",
        am1 = "#0A84FF", am2 = "#64D2FF", am3 = "#5E5CE6", am4 = "#30B0C7",
        bg1 = "#0A0B0E", bg2 = "#0E1524",
        accent = "#0A84FF", accentInk = "#8FD0FF", accentSoft = "#6FB8FF", accentDeep = "#0B5FD6",
        accentRgb = "10,132,255",
        hero = listOf("#1D4FD7" to 0.0, "#0A1535" to 0.85),
        art = listOf("#64D2FF" to 0.0, "#2A6BF0" to 0.52, "#0B1B45" to 1.0)
    ),
    // 汤圆号：Apple systemOrange / systemPink / systemYellow
    "tangyuan" to SkinPalette(
        l1 = "#33150D", l2 = "#C94C24", l3 = "#FF9F0A", l4 = "#FFD60A", st = "#FFB340",
        am1 = "#FF9F0A", am2 = "#FF375F", am3 = "#FFD60A", am4 = "#FF8A5C",
        bg1 = "#0C0A09", bg2 = "#19120E",
        accent = "#FF9F0A", accentInk = "#FFC266", accentSoft = "#FFB340", accentDeep = "#CC6A00",
        accentRgb = "255,159,10",
        hero = listOf("#D95B2E" to 0.0, "#33150D" to 0.85),
        art = listOf("#FFB340" to 0.0, "#D9582B" to 0.55, "#3A1B10" to 1.0)
    ),
    // 霓虹号：Apple systemPurple / systemPink / systemCyan
    "neon" to SkinPalette(
        l1 = "#1B0E33", l2 = "#8E44EC", l3 = "#64D2FF", l4 = "#FF7AA8", st = "#64D2FF",
        am1 = "#BF5AF2", am2 = "#FF375F", am3 = "#64D2FF", am4 = "#5E5CE6",
        bg1 = "#0B0A0F", bg2 = "#151024",
        accent = "#BF5AF2", accentInk = "#DA8FFF", accentSoft = "#CF7CF5", accentDeep = "#8944AB",
        accentRgb = "191,90,242",
        hero = listOf("#8A3BEB" to 0.0, "#1A0D31" to 0.85),
        art = listOf("#64D2FF" to 0.0, "#9A4CF0" to 0.52, "#1B0E33" to 1.0)
    )
)

/** 白天模式：浅色系统底（近白 / 系统灰 6） + 低饱和粉彩 hero / art + 同色相深强调色。 */
val DAY_PALETTES: Map<String, SkinPalette> = mapOf(
    "moss" to SkinPalette(
        l1 = "#1E7A3F", l2 = "#34C759", l3 = "#8FE3AC", l4 = "#FFD966", st = "#8FE3AC",
        am1 = "#B8EBC9", am2 = "#FFE8A3", am3 = "#B8E8E0", am4 = "#D6EDC2",
        bg1 = "#F7F7F3", bg2 = "#EDF4EF",
        accent = "#248A3D", accentInk = "#1D6E33", accentSoft = "#34C759", accentDeep = "#14612C",
        accentRgb = "36,138,61",
        hero = listOf("#E6F5EA" to 0.0, "#F2F7EE" to 0.6, "#FAF1DA" to 1.0),
        art = listOf("#E4F7EB" to 0.0, "#B2EAC8" to 0.55, "#5CC98A" to 1.0)
    ),
    "aurora" to SkinPalette(
        l1 = "#1A4FBF", l2 = "#3B8BFF", l3 = "#8FD3FF", l4 = "#D9CCFF", st = "#8FD3FF",
        am1 = "#B7D3FF", am2 = "#BFE9FF", am3 = "#CFCCFF", am4 = "#BDE6F0",
        bg1 = "#F6F7FA", bg2 = "#EAF1FC",
        accent = "#007AFF", accentInk = "#0062CC", accentSoft = "#4DA3FF", accentDeep = "#0050B3",
        accentRgb = "0,122,255",
        hero = listOf("#DFEBFF" to 0.0, "#E9F4FF" to 0.58, "#EEE8FF" to 1.0),
        art = listOf("#E3F2FF" to 0.0, "#A8D2FF" to 0.55, "#5B93F5" to 1.0)
    ),
    "tangyuan" to SkinPalette(
        l1 = "#A93A1B", l2 = "#E8663F", l3 = "#FFB08A", l4 = "#FFE3BC", st = "#FFC79E",
        am1 = "#FFD3B0", am2 = "#FFC2CC", am3 = "#FFE7A8", am4 = "#FFCBB8",
        bg1 = "#FBF8F4", bg2 = "#F9EFE4",
        accent = "#FF9500", accentInk = "#B25000", accentSoft = "#FFB340", accentDeep = "#C93400",
        accentRgb = "255,149,0",
        hero = listOf("#FFE3CC" to 0.0, "#FFF1DF" to 0.58, "#FFF8EE" to 1.0),
        art = listOf("#FFE8D6" to 0.0, "#FFC29B" to 0.55, "#F08050" to 1.0)
    ),
    "neon" to SkinPalette(
        l1 = "#6A2BB5", l2 = "#AF52DE", l3 = "#D4B5FF", l4 = "#FFC2E0", st = "#BFE9FF",
        am1 = "#DCC6FF", am2 = "#FFC9DC", am3 = "#C4EDFF", am4 = "#D4CCFF",
        bg1 = "#FAF8FC", bg2 = "#F2EBFD",
        accent = "#AF52DE", accentInk = "#8E34C4", accentSoft = "#C77DF0", accentDeep = "#7A2BA0",
        accentRgb = "175,82,222",
        hero = listOf("#F0DFFF" to 0.0, "#EFE6FF" to 0.55, "#E3F2FF" to 1.0),
        art = listOf("#F6E0FF" to 0.0, "#CFA8FF" to 0.55, "#9256E8" to 1.0)
    )
)

/** 日志缩略图装饰渐变 · 日间亮色版（配深色字）。 */
val LOG_ART_DAY: List<List<Pair<String, Double>>> = listOf(
    listOf("#DCE9FF" to 0.0, "#B3CEFF" to 1.0),
    listOf("#FFE1E8" to 0.0, "#FFB8C8" to 1.0),
    listOf("#D8F6E8" to 0.0, "#A8E8CB" to 1.0),
    listOf("#EEE4FF" to 0.0, "#D2BEFF" to 1.0)
)

/** 日志缩略图渐变：白天用亮色版，黑夜用原版。 */
fun logArtOf(dest: String): List<Pair<String, Double>> {
    val list = if (isDay()) LOG_ART_DAY else LOG_ART
    return list[logArtIndex(dest) % list.size]
}

val LOG_ART: List<List<Pair<String, Double>>> = listOf(
    listOf("#4E8CFF" to 0.0, "#1F2F6E" to 1.0),
    listOf("#FF6B8C" to 0.0, "#7A1733" to 1.0),
    listOf("#3CD48A" to 0.0, "#0E4D36" to 1.0),
    listOf("#B07CFF" to 0.0, "#3F2078" to 1.0)
)

/** 目的地收集卡片渐变 · 日间粉彩版（配深色字）。 */
val DEST_ART_DAY: List<Pair<String, String>> = listOf(
    "#D9F7E3" to "#A8E6BF",
    "#DCE9FF" to "#A8C8FF",
    "#FFE0E6" to "#FFB3C4",
    "#EEE3FF" to "#C6AEFF"
)

/** 目的地收集卡片渐变 · 夜间深色版。 */
val DEST_ART: List<Pair<String, String>> = listOf(
    "#2E9E5B" to "#0B3B26",
    "#2563EB" to "#0E2159",
    "#E0526E" to "#4A1424",
    "#8E44EC" to "#23103F"
)

const val DISCLAIMER: String =
    "「鹿了吗」是一款私密记录与娱乐向收集应用，适合 18 岁及以上成年人使用。\n\n" +
        "1. 应用内所有内容仅供自我记录与娱乐，不构成任何医疗、心理或健康建议，也不可作为任何医疗或健康评估的凭证。\n\n" +
        "2. 我们不提供诊断、治疗、疗效或改善承诺；如果你对自己的身体或情绪有真实困扰，请咨询专业医生或心理咨询师。\n\n" +
        "3. 所有记录数据只保存在你的设备本地，不上传、无账号体系；读取路线图标时会向对应网站请求 favicon，不会发送你的记录内容。卸载应用或清除数据后，航迹将永久消失。\n\n" +
        "4. 口令仅用于防止他人误看，属于本机便利性保护，不提供额外的加密安全保证。\n\n" +
        "5. 登机牌为娱乐性原创设计，与任何真实航空公司无关。\n\n" +
        "6. 作者：Humour　开源仓库："

const val AUTHOR_NAME: String = "Humour"
const val REPO_URL: String = "https://github.com/Humour213/deerly"

const val FREQ_REF_SOURCE: String =
    "这里比较的是最近 7 天的记录次数，不计算单次时长，也不生成“打败同龄人”百分比。\n\n" +
        "参考数据：Twenge, Sherman & Wells（2017），Declines in Sexual Frequency among American Adults, 1989–2014，Archives of Sexual Behavior 46(8): 2389–2401。基于美国综合社会调查（GSS），N = 26,620。论文报告：25 岁前后约 80 次/年，65 岁约 20 次/年。\n\n" +
        "应用把这两个已发表锚点按年龄线性插值，18–25 岁使用 80 次/年，66 岁以上使用 20 次/年，再换算为每周。未填年龄时按 30 岁参考显示，但结果不标注同龄人。\n\n" +
        "“低于 / 接近 / 高于 / 远高于参考”是应用自定义的娱乐分档（以参考值的 0.5、1.5、2.5 倍为界），不是论文原文分档，也不是同龄人百分位、正常范围或健康建议。调查来自 1989–2014 年的美国自我报告数据，存在文化与年代差异。\n\n" +
        "DOI：10.1007/s10508-017-0953-1"

const val FREQUENCY_SOURCE: String =
    "“约打败 XX% 同龄人”是娱乐估算：用最近 7 天的记录次数，对照论文给出的同年龄段平均频率，按泊松分布模型计算“低于本周次数”的概率。它只表示相对高低，不是真实百分位、正常范围或健康建议。\n\n" +
        "参考数据：Twenge, Sherman & Wells（2017），Declines in Sexual Frequency among American Adults, 1989–2014，Archives of Sexual Behavior 46(8): 2389–2401。基于美国综合社会调查（GSS），N = 26,620。论文报告：25 岁前后约 80 次/年，65 岁约 20 次/年。\n\n" +
        "应用把这两个已发表锚点按年龄线性插值，18–25 岁使用 80 次/年，66 岁以上使用 20 次/年，再换算为每周；未填年龄时按 30 岁参考。泊松分布只是把“平均值”换算成周次数概率的简化模型，论文并未给出百分位表。\n\n" +
        "调查来自 1989–2014 年的美国自我报告数据，存在文化与年代差异，请勿用于医疗或自我评价。\n\n" +
        "DOI：10.1007/s10508-017-0953-1"

// ---------- 存储与序列化 ----------

private val json = Json {
    ignoreUnknownKeys = true
    encodeDefaults = true
    coerceInputValues = true
    isLenient = true
}

var store: DB = defaultDB()

/** 保存时由 Android 层注入：把 JSON 写入 SharedPreferences（JVM 单测里保持为空）。 */
var persist: ((String) -> Boolean)? = null

/** 数据修订号：每次 save() 自增，Compose 层可用作刷新信号。 */
var rev: Int = 0
    private set

fun defaultDB(): DB = DB(dayMode = "night")

fun db(): DB = store

fun touch() {
    rev++
}

fun encodeDb(): String = json.encodeToString(store)

/** 落盘并返回是否真正写入成功；调用方据此决定能否提示「已保存」。 */
fun save(): Boolean {
    touch()
    return try {
        persist?.invoke(encodeDb()) ?: false
    } catch (_: Throwable) {
        false
    }
}

/** 从本地 JSON 恢复；无效或版本不符时回到默认数据（对齐鸿蒙 initStore / Web load）。 */
fun initFromJson(raw: String?): DB {
    if (!raw.isNullOrBlank()) {
        try {
            val parsed = json.decodeFromString<DB>(raw)
            if (parsed.v == 1) {
                store = normalize(parsed)
                return store
            }
        } catch (_: Throwable) {
        }
    }
    store = defaultDB()
    return store
}

/** 解析备份 JSON（不改动当前数据）；无效或版本不符时返回 null。 */
fun parseDb(raw: String?): DB? {
    if (raw.isNullOrBlank()) return null
    return try {
        val parsed = json.decodeFromString<DB>(raw)
        if (parsed.v == 1) normalize(parsed) else null
    } catch (_: Throwable) {
        null
    }
}

/** 用备份内容覆盖当前数据并落盘；解析失败或写入失败返回 false，当前数据保持不变。 */
fun importDb(raw: String): Boolean {
    val parsed = parseDb(raw) ?: return false
    val backup = store
    store = parsed
    if (!save()) {
        store = backup
        return false
    }
    return true
}

fun normalize(d: DB): DB {
    if (d.dayMode != "day" && d.dayMode != "night" && d.dayMode != "auto") {
        // 旧数据没有 dayMode：按已保存的白天 / 黑夜落地为固定模式。
        d.dayMode = if (d.day) "day" else "night"
    }
    d.sites = d.sites.filter { it != "" }.take(100).toMutableList()
    d.trash = d.trash.filter { it != "" }.take(100).toMutableList()
    d.sage = d.sage.filter { it != "" }.take(100).toMutableList()
    if (d.owned.isEmpty()) d.owned = mutableListOf("moss")
    if (d.skin.isEmpty()) d.skin = "moss"
    if (d.restored < 0) d.restored = 0
    if (d.profile.gender !in GENDER_OPTIONS) d.profile.gender = ""
    if (d.profile.avatar.isNotEmpty() && avatarLevel(d.profile.avatar) == 0 && !d.profile.avatar.contains("/imgs/")) {
        d.profile.avatar = ""
    }
    for (e in d.entries) {
        if (e.img.isEmpty()) e.img = ""
    }
    // 旧数据没有 passOn 字段时由 Profile 默认值补 true（等价于原来始终验证口令）。
    return d
}

/** 是否需要解锁口令：开关打开且已设置口令；关闭或口令为空时直接进入主界面。 */
fun lockEnabled(): Boolean = store.profile.passOn && store.profile.pass.isNotEmpty()

fun infiniteDust(): Boolean = store.profile.name.trim().lowercase() == "humour"

fun dustText(): String = if (infiniteDust()) "∞" else store.stardust.toString()

// ---------- 资料：性别选项与头像 ----------

/** 性别固定四选一。 */
val GENDER_OPTIONS: List<String> = listOf("男", "女", "武装直升机", "沃尔玛购物袋")

/** 头像预设共 11 个，对应鹿等级 lv01..lv11；返回 0 表示不是预设。 */
const val AVATAR_PRESET_COUNT: Int = 11

fun avatarPresetId(level: Int): String = "lv" + pad(level)

/** "lv01".."lv11" → 1..11；其余返回 0。 */
fun avatarLevel(avatar: String): Int {
    if (avatar.length != 4 || !avatar.startsWith("lv")) return 0
    val n = avatar.substring(2).toIntOrNull() ?: return 0
    return if (n in 1..AVATAR_PRESET_COUNT) n else 0
}

/** 是否为相册导入的本地头像文件（非空且不是预设）。 */
fun isLocalAvatar(avatar: String): Boolean = avatar.isNotEmpty() && avatarLevel(avatar) == 0

// ---------- 基础工具 ----------

fun pad(n: Int): String = (if (n < 10) "0" else "") + n

fun pick(arr: List<String>): String = arr[(Math.random() * arr.size).toInt().coerceIn(0, arr.size - 1)]

fun hash(s: String): String {
    var h = 5381
    for (c in s) {
        h = (h * 33) xor c.code
    }
    return (h.toLong() and 0xFFFFFFFFL).toString(36)
}

private fun zone(): ZoneId = ZoneId.systemDefault()

fun dayKey(ts: Long): String {
    val d = Instant.ofEpochMilli(ts).atZone(zone())
    return "${d.year}-${pad(d.monthValue)}-${pad(d.dayOfMonth)}"
}

fun todayKey(): String = dayKey(System.currentTimeMillis())

fun fmtWhen(ts: Long): String {
    val d = Instant.ofEpochMilli(ts).atZone(zone())
    return "${d.monthValue}.${pad(d.dayOfMonth)}"
}

fun fmtHM(ts: Long): String {
    val d = Instant.ofEpochMilli(ts).atZone(zone())
    return "${pad(d.hour)}:${pad(d.minute)}"
}

fun fmtDur(v: Int): String {
    if (v == 0) return ""
    return if (v >= 60) "1 小时+" else "$v 分钟"
}

fun tripDurationText(ms: Long): String {
    val m = (ms.coerceAtLeast(0L) / 60000L).toInt()
    if (m < 1) return "不到 1 分钟"
    if (m < 60) return "$m 分钟"
    val h = m / 60
    val r = m % 60
    return if (r > 0) "$h 小时 $r 分钟" else "$h 小时"
}

fun normSite(v: String?): String {
    var s = (v ?: "").trim().lowercase()
    if (s.isEmpty()) return ""
    s = s.replace(Regex("^[a-z][a-z0-9+.\\-]*://"), "").replace(Regex("^www\\."), "")
    s = s.split(Regex("[\\s/?#]")).firstOrNull() ?: ""
    s = s.replace(Regex("[。，,]+$"), "")
    if (s.length < 3 || !s.contains('.')) return ""
    return s.take(48)
}

// ---------- 路线 ----------

fun inTrash(v: String): Boolean = store.trash.contains(v) || store.sage.contains(v)

fun siteName(v: String): String = store.siteNames[v] ?: ""

fun siteLabel(v: String): String {
    val n = siteName(v)
    return if (n.isNotEmpty()) n else v
}

fun destFor(site: String?, fallback: String): String {
    val s = normSite(site)
    return if (s.isNotEmpty()) siteLabel(s) else fallback
}

fun siteAppId(v: String): String = store.siteApps[v] ?: ""

fun siteAppName(v: String): String = store.siteAppNames[v] ?: ""

fun setSiteApp(site: String, id: String, name: String) {
    if (site.isEmpty()) return
    val appId = id.trim().take(120)
    if (appId.isEmpty()) {
        store.siteApps[site] = ""
        store.siteAppNames[site] = ""
        return
    }
    val appName = name.trim().take(16)
    store.siteApps[site] = appId
    store.siteAppNames[site] = if (appName.isNotEmpty()) appName else appId
}

fun quickSites(): List<String> {
    val seen = mutableListOf<String>()
    val out = mutableListOf<String>()
    var i = store.sites.size - 1
    while (i >= 0 && out.size < 6) {
        val v = store.sites[i]
        if (v.isNotEmpty() && !seen.contains(v) && !inTrash(v)) {
            seen.add(v)
            out.add(v)
        }
        i--
    }
    i = store.entries.size - 1
    while (i >= 0 && out.size < 6) {
        val v = store.entries[i].site
        if (v.isNotEmpty() && !seen.contains(v) && !inTrash(v)) {
            seen.add(v)
            out.add(v)
        }
        i--
    }
    return out.take(3)
}

fun siteStats(): List<SiteStat> {
    val list = mutableListOf<SiteStat>()
    val map = LinkedHashMap<String, SiteStat>()
    for (site in store.sites) {
        if (site.isEmpty() || inTrash(site)) continue
        if (!map.containsKey(site)) {
            val st = SiteStat(site, siteName(site), 0, 0L)
            map[site] = st
            list.add(st)
        }
    }
    for (e in store.entries) {
        if (e.site.isEmpty() || inTrash(e.site)) continue
        var st = map[e.site]
        if (st == null) {
            st = SiteStat(e.site, siteName(e.site), 0, 0L)
            map[e.site] = st
            list.add(st)
        }
        st.count++
        if (e.ts > st.last) st.last = e.ts
    }
    list.sortWith(compareByDescending<SiteStat> { it.count }.thenByDescending { it.last })
    return list
}

fun addSite(v: String, name: String): Boolean {
    if (v.isEmpty()) return false
    if (!store.sites.contains(v)) store.sites.add(v)
    if (name.isNotEmpty()) store.siteNames[v] = name
    store.trash = store.trash.filter { it != v }.toMutableList()
    store.sage = store.sage.filter { it != v }.toMutableList()
    return true
}

fun deleteSite(v: String): Boolean {
    if (v.isEmpty()) return false
    store.sites = store.sites.filter { it != v }.toMutableList()
    if (!store.trash.contains(v)) store.trash.add(v)
    return true
}

fun editSite(oldSite: String, newSite: String, name: String): Boolean {
    val oldV = normSite(oldSite)
    val v = normSite(newSite)
    if (oldV.isEmpty() || v.isEmpty()) return false
    if (v != oldV && store.sites.contains(v)) return false
    val nm = name.trim().take(16)
    if (v != oldV) {
        val had = store.sites.contains(oldV)
        store.sites = store.sites.map { if (it == oldV) v else it }.toMutableList()
        if (had && !store.sites.contains(v)) store.sites.add(v)
        val oldApp = store.siteApps[oldV] ?: ""
        if (oldApp.isNotEmpty()) {
            store.siteApps[v] = oldApp
            store.siteApps[oldV] = ""
        }
        val oldAppName = store.siteAppNames[oldV] ?: ""
        if (oldAppName.isNotEmpty()) {
            store.siteAppNames[v] = oldAppName
            store.siteAppNames[oldV] = ""
        }
        for (e in store.entries) {
            if (e.site == oldV) e.site = v
        }
        val oldTrashed = oldV in store.trash || oldV in store.sage
        store.trash = store.trash.map { if (it == oldV) v else it }.toMutableList()
        store.sage = store.sage.map { if (it == oldV) v else it }.toMutableList()
        // 正常路线改成一个曾在回收站/反贤者里的地址时，需要像 addSite 一样恢复它，否则会被 siteStats 过滤掉。
        if (!oldTrashed) {
            store.trash = store.trash.filter { it != v }.toMutableList()
            store.sage = store.sage.filter { it != v }.toMutableList()
        }
        store.siteNames[oldV] = ""
    }
    store.siteNames[v] = nm
    return true
}

fun restoreSite(v: String): Boolean {
    if (v.isEmpty()) return false
    val wasTrashed = store.trash.contains(v) || store.sage.contains(v)
    store.trash = store.trash.filter { it != v }.toMutableList()
    store.sage = store.sage.filter { it != v }.toMutableList()
    if (!store.sites.contains(v)) store.sites.add(v)
    if (wasTrashed) store.restored += 1
    return true
}

fun clearTrash(): Int {
    val tr = store.trash.toList()
    for (x in tr) {
        if (!store.sage.contains(x)) store.sage.add(x)
    }
    store.trash.clear()
    return tr.size
}

fun restoreSage(): Int {
    val back = store.sage.toList()
    for (x in back) restoreSite(x)
    store.sage.clear()
    return back.size
}

// ---------- 时间 / 统计 ----------

fun periodOf(ts: Long): String {
    val h = Instant.ofEpochMilli(ts).atZone(zone()).hour
    return when {
        h in 6..10 -> "清晨"
        h in 11..17 -> "白天"
        h in 18..23 -> "夜里"
        else -> "凌晨"
    }
}

fun greeting(): String {
    val h = LocalTime.now().hour
    return when {
        h < 5 -> "夜深了"
        h < 11 -> "早上好"
        h < 14 -> "中午好"
        h < 18 -> "下午好"
        else -> "晚上好"
    }
}

fun streakDays(): Int {
    val set = store.entries.map { dayKey(it.ts) }.toHashSet()
    var d = LocalDate.now()
    if (!set.contains(d.toString())) d = d.minusDays(1)
    var n = 0
    while (set.contains(d.toString()) && n < 999) {
        n++
        d = d.minusDays(1)
    }
    return n
}

fun frequencyReference(age: Int): Double {
    val a = (if (age <= 0) 30 else age).coerceIn(18, 65)
    val perYear = if (a <= 25) 80.0 else 80.0 - (a - 25) * 60.0 / 40.0
    return perYear / 52.0
}

private fun poissonCdf(k: Int, lambda: Double): Double {
    if (k <= 0) return 0.0
    var term = exp(-lambda)
    var sum = term
    for (i in 1..k) {
        term *= lambda / i
        sum += term
    }
    return minOf(1.0, sum)
}

fun beatPercent(): Int {
    val total = weekInfo().total
    val age = store.profile.age
    val v = (poissonCdf(total - 1, frequencyReference(age)) * 100.0).roundToInt()
    return v.coerceIn(0, 99)
}

fun beatText(): String {
    val age = store.profile.age
    return "本周 ${weekInfo().total} 次 · 约打败 ${beatPercent()}% 同龄人" +
        (if (age > 0) "（$age 岁）" else "（按 30 岁参考）")
}

fun frequencyText(): String {
    val total = weekInfo().total
    val age = store.profile.age
    val ratio = total / frequencyReference(age)
    val level = when {
        total == 0 -> "本周休整"
        ratio < 0.5 -> "低于参考"
        ratio <= 1.5 -> "接近参考"
        ratio <= 2.5 -> "高于参考"
        else -> "远高于参考"
    }
    return "本周 $total 次 · $level" + (if (age > 0) "（$age 岁）" else "")
}

fun growthInfo(): GrowthInfo {
    val days = flightDays()
    var idx = 0
    for (i in GROWTH_LEVELS.indices) {
        if (days >= GROWTH_LEVELS[i].at) idx = i
    }
    val cur = GROWTH_LEVELS[idx]
    val hasNext = idx + 1 < GROWTH_LEVELS.size
    val nextAt = if (hasNext) GROWTH_LEVELS[idx + 1].at else cur.at
    val nextName = if (hasNext) GROWTH_LEVELS[idx + 1].name else ""
    val pct = if (hasNext) ((days - cur.at).toDouble() / (nextAt - cur.at) * 100.0).roundToInt().coerceIn(0, 100) else 100
    return GrowthInfo(cur.level, cur.name, nextAt, nextName, pct, cur.quote, days)
}

fun entriesWithPhotos(): List<Entry> = store.entries.filter { it.img != "" }.reversed()

fun destinationStats(): List<DestinationStat> {
    val map = LinkedHashMap<String, DestinationStat>()
    for (e in store.entries) {
        if (e.dest.isEmpty()) continue
        val old = map[e.dest]
        if (old == null) {
            map[e.dest] = DestinationStat(e.dest, 1, e.ts, e.id)
        } else {
            old.count++
            if (e.ts >= old.last) {
                old.last = e.ts
                old.id = e.id
            }
        }
    }
    val out = map.values.toMutableList()
    out.sortWith(compareByDescending<DestinationStat> { it.count }.thenByDescending { it.last })
    return out
}

fun weeklyChallenges(): List<WeeklyChallenge> {
    val start = weekInfo().days[0].ts
    var notes = 0
    var photos = 0
    var morning = 0
    for (e in store.entries) {
        if (e.ts < start) continue
        if (e.note.isNotEmpty()) notes++
        if (e.img.isNotEmpty()) photos++
        val h = Instant.ofEpochMilli(e.ts).atZone(zone()).hour
        if (h in 5..8) morning++
    }
    val total = weekInfo().total
    val vals = listOf(total, notes, photos, morning, total)
    val targets = listOf(3, 2, 1, 1, 7)
    val names = listOf("本周起飞 3 次", "写下 2 条留言", "添加 1 张照片", "留下 1 次晨间记录", "本周起飞 7 次")
    val out = mutableListOf<WeeklyChallenge>()
    for (i in names.indices) {
        val value = minOf(vals[i], targets[i])
        out.add(WeeklyChallenge(names[i], value, targets[i], value >= targets[i], (value.toDouble() / targets[i] * 100.0).roundToInt()))
    }
    return out
}

fun achievements(): List<Achievement> {
    val entries = store.entries
    val byDay = HashMap<String, Int>()
    val periodsByDay = HashMap<String, HashSet<String>>()
    val destSet = HashSet<String>()
    val times = ArrayList<Long>()
    var early = 0
    var late = 0
    var deep03 = 0
    var morning08 = 0
    var workTime = 0
    var notes = 0
    var longNote = 0
    var photos = 0
    var longFlights = 0
    var quick10 = 0
    var sageDest = 0
    var laterDest = 0
    var bestDay = 0
    var weekBest = 0
    val weekStart = LocalDate.now().minusDays(6).atStartOfDay(zone()).toInstant().toEpochMilli()
    for (e in entries) {
        val k = dayKey(e.ts)
        val c = (byDay[k] ?: 0) + 1
        byDay[k] = c
        val d = Instant.ofEpochMilli(e.ts).atZone(zone())
        val h = d.hour
        val dow = d.dayOfWeek.value
        if (h in 5..8) early++
        if (h in 0..4) late++
        if (h in 0..2) deep03++
        if (h in 5..7) morning08++
        if (dow in 1..5 && h in 9..17) workTime++
        if (e.note.isNotEmpty()) {
            notes++
            if (e.note.trim().length >= 100) longNote++
        }
        if (e.img.isNotEmpty()) photos++
        if (e.dur >= 60) longFlights++
        if (e.dur in 1..10) quick10++
        if (e.ts >= weekStart) weekBest++
        if (e.dest == "贤者时间") sageDest++
        if (e.dest == "明天再说") laterDest++
        if (e.dest.isNotEmpty()) destSet.add(e.dest)
        val ps = periodsByDay.getOrPut(k) { HashSet() }
        ps.add(periodOf(e.ts))
        times.add(e.ts)
    }
    for (v in byDay.values) {
        if (v > bestDay) bestDay = v
    }
    var maxPeriods = 0
    for (s in periodsByDay.values) {
        if (s.size > maxPeriods) maxPeriods = s.size
    }
    val weekDays = weekInfo().days.count { it.count > 0 }
    times.sort()
    var maxHour = 0
    var lo = 0
    for (hi in times.indices) {
        while (times[hi] - times[lo] >= 3600000L) lo++
        if (hi - lo + 1 > maxHour) maxHour = hi - lo + 1
    }
    val streak = streakDays()
    val days = flightDays()
    val siteN = siteStats().size
    val n = entries.size
    val restored = store.restored
    val trashNow = store.trash.size
    val owned = store.owned.size
    val ids = listOf(
        "a0", "a1", "a2", "a3", "a4", "a5", "a6", "a7", "a8", "a9", "a10", "a11", "a12", "a13",
        "a14", "a15", "a16", "a17", "a18", "a19", "a20", "a21", "a22", "a23", "a24", "a25", "a26", "a27",
        "a28", "a29", "a30", "a31", "a32", "a33", "a34", "a35", "a36", "a37", "a38", "a39", "a40", "a41"
    )
    val names = listOf(
        "初尝起飞", "十日飞行员", "半百机长", "百次起落", "三日不落", "全周无休",
        "早起的鹿", "午夜机长", "碎碎念机长", "路线收藏家", "影像记录员", "一日三飞", "耐力选手", "空中劳模",
        "不灭之握", "贪狼之握", "致命节奏", "芜湖起飞", "身体被掏空", "我真的一滴都没有了", "一夜七次郎",
        "强撸灰飞烟灭", "贤者时间", "下次一定", "月亮不睡我不睡", "秃头小宝贝", "早八人早八魂", "时间管理大师",
        "打工人打工魂", "老司机", "秋名山车神", "人在美国刚下飞机", "我全都要", "真香", "逐鹿中原",
        "我命由我不由天", "恐怖如斯", "小作文", "铁杵磨成针", "你已有取死之道", "没有废物的武魂，只有废物的魂师", "复活吧，我的爱人！"
    )
    val conditions = listOf(
        "累计记录 1 次起飞", "累计记录 10 次起飞", "累计记录 50 次起飞", "累计记录 100 次起飞",
        "连续 3 天有起飞记录", "连续 7 天有起飞记录", "在 05:00–09:00 记录 5 次", "在 00:00–05:00 记录 5 次",
        "累计写下 10 条留言", "累计添加 10 个路线", "累计添加 5 张图片", "同一天记录 3 次起飞",
        "累计记录 10 次 1 小时以上", "最近 7 天记录 10 次起飞",
        "同一天记录 5 次起飞", "最近 7 天里有 5 天留下记录", "1 小时内连续记录 3 次", "累计记录 20 次起飞",
        "同一天记录 4 次起飞", "同一天记录 6 次起飞", "同一天记录 7 次起飞",
        "累计记录 10 次 10 分钟以内的起飞", "目的地选「贤者时间」3 次", "目的地选「明天再说」5 次",
        "在 00:00–03:00 记录 10 次", "在 00:00–05:00 记录 20 次", "在 05:00–08:00 记录 3 次",
        "同一天覆盖 3 个时段（清晨/白天/夜里/凌晨）", "工作日 09:00–18:00 记录 5 次", "累计记录 30 次起飞",
        "累计收藏 20 个路线", "累计添加 5 个路线", "拥有 4 套涂装", "从回收站恢复 1 个路线", "累计记录 20 个不同目的地",
        "连续 30 天有记录", "累计记录 20 次 1 小时以上", "单条留言不少于 100 字", "累计记录 200 次起飞",
        "回收站里同时有 3 个被删路线", "累计起飞天数达到 30 天", "累计从回收站恢复 5 个路线"
    )
    val targets = listOf(
        1, 10, 50, 100, 3, 7, 5, 5, 10, 10, 5, 3, 10, 10,
        5, 5, 3, 20, 4, 6, 7, 10, 3, 5, 10, 20, 3, 3, 5, 30, 20, 5, 4, 1, 20, 30, 20, 1, 200, 3, 30, 5
    )
    val vals = listOf(
        n, n, n, n, streak, streak, early, late, notes, siteN, photos, bestDay, longFlights, weekBest,
        bestDay, weekDays, maxHour, n, bestDay, bestDay, bestDay, quick10, sageDest, laterDest, deep03, late, morning08,
        maxPeriods, workTime, n, siteN, siteN, owned, restored, destSet.size, streak, longFlights, longNote, n, trashNow,
        days, restored
    )
    val icons = listOf(
        "plane", "plane", "plane", "plane", "flame", "flame", "sun", "moon", "note", "compass", "pic",
        "calendar", "clock", "calendar", "flame", "flame", "clock", "plane", "flame", "moon", "moon", "flame", "compass",
        "compass", "moon", "moon", "sun", "clock", "calendar", "plane", "compass", "plane", "star", "star", "compass",
        "flame", "star", "note", "clock", "trash", "leaf", "star"
    )
    val out = mutableListOf<Achievement>()
    for (i in names.indices) {
        out.add(
            Achievement(
                ids[i], names[i], conditions[i], targets[i], minOf(vals[i], targets[i]), icons[i],
                hidden = ids[i] == "a20"
            )
        )
    }
    return out
}

/** 已达成但尚未弹过提示的成就：首次调用只建立基线，之后返回新解锁的成就。 */
fun syncAchievements(): List<Achievement> {
    val list = achievements()
    if (!store.achReady) {
        store.achSeen = list.filter { it.value >= it.target }.map { it.id }.toMutableList()
        store.achReady = true
        return emptyList()
    }
    val seen = store.achSeen.toHashSet()
    val fresh = mutableListOf<Achievement>()
    for (a in list) {
        if (a.value >= a.target && !seen.contains(a.id)) {
            seen.add(a.id)
            fresh.add(a)
        }
    }
    if (fresh.isNotEmpty()) store.achSeen = seen.toMutableList()
    return fresh
}

fun flightDays(): Int = store.entries.map { dayKey(it.ts) }.toHashSet().size

fun flightNum(idx: Int): Int = 128 + idx

fun weekInfo(): WeekInfo {
    val start = LocalDate.now().minusDays(6)
    val days = mutableListOf<WeekDay>()
    val map = HashMap<String, WeekDay>()
    for (i in 0..6) {
        val d = start.plusDays(i.toLong())
        val key = d.toString()
        val wd = WeekDay(
            key = key,
            label = "日一二三四五六".substring(d.dayOfWeek.value % 7, d.dayOfWeek.value % 7 + 1),
            count = 0,
            ts = d.atStartOfDay(zone()).toInstant().toEpochMilli(),
            today = key == todayKey()
        )
        days.add(wd)
        map[key] = wd
    }
    val periodCount = HashMap<String, Int>()
    val moodCount = HashMap<Int, Int>()
    var total = 0
    var dust = 0L
    val startTs = start.atStartOfDay(zone()).toInstant().toEpochMilli()
    for (e in store.entries) {
        if (e.ts >= startTs) {
            total++
            map[dayKey(e.ts)]?.let { it.count++ }
            val p = periodOf(e.ts)
            periodCount[p] = (periodCount[p] ?: 0) + 1
            moodCount[e.mood] = (moodCount[e.mood] ?: 0) + 1
            dust += 10L + if (e.note.isNotEmpty()) 5L else 0L
        }
    }
    var topPeriod = ""
    var pMax = 0
    for ((k, v) in periodCount) {
        if (v > pMax) {
            pMax = v
            topPeriod = k
        }
    }
    var topMood = ""
    var mMax = 0
    for (k in moodCount.keys.sorted()) {
        val v = moodCount[k] ?: 0
        if (v > mMax) {
            mMax = v
            topMood = if (k in MOODS.indices) MOODS[k] else ""
        }
    }
    return WeekInfo(days, total, topPeriod, topMood, dust)
}

// ---------- 涂装 / 杂项 ----------

fun isDay(): Boolean = store.day

/** 系统是否深色；由 Activity 在启动与系统主题变化时写入，供「跟随系统」判断。 */
private var sysDark: Boolean = false

fun setSystemDark(dark: Boolean) {
    sysDark = dark
    if (store.dayMode == "auto" && store.day == dark) {
        store.day = !dark
        save()
    }
}

fun modeOf(): String =
    if (store.dayMode == "day" || store.dayMode == "night" || store.dayMode == "auto") store.dayMode
    else if (store.day) "day" else "night"

/** 切换显示模式（day / night / auto）。 */
fun setDayMode(mode: String) {
    if (mode != "day" && mode != "night" && mode != "auto") return
    store.dayMode = mode
    store.day = when (mode) {
        "day" -> true
        "night" -> false
        else -> !sysDark
    }
    save()
}

fun palette(): SkinPalette {
    val map = if (store.day) DAY_PALETTES else PALETTES
    return map[store.skin] ?: map.getValue("moss")
}

/** 指定涂装的当前（白天 / 黑夜）调色板：涂装预览卡用。 */
fun paletteById(id: String): SkinPalette {
    val map = if (store.day) DAY_PALETTES else PALETTES
    return map[id] ?: map.getValue("moss")
}

fun skinById(id: String): SkinDef = SKINS.firstOrNull { it.id == id } ?: SKINS[0]

fun currentSkin(): SkinDef = skinById(store.skin.ifEmpty { "moss" })

fun logArtIndex(dest: String): Int {
    val dk = dest.ifEmpty { "鹿" }
    var idx = 0
    for (c in dk) {
        idx = (idx * 31 + c.code) % 4
    }
    return idx
}

fun findEntryIndex(id: String): Int = store.entries.indexOfFirst { it.id == id }
