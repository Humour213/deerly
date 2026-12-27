package com.deerly.app.data

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import java.time.LocalDate
import java.time.ZoneId

class DataTest {

    @Before
    fun setUp() {
        persist = null
        store = defaultDB()
    }

    private fun dayStart(daysAgo: Long): Long =
        LocalDate.now().minusDays(daysAgo).atStartOfDay(ZoneId.systemDefault()).toInstant().toEpochMilli()

    private fun entry(
        id: String,
        ts: Long,
        site: String = "",
        dest: String = "",
        note: String = "",
        img: String = "",
        dur: Int = 30,
        mood: Int = 4,
        tags: List<String> = emptyList()
    ) = Entry(
        id = id, ts = ts, dur = dur, mood = mood, tags = tags.toMutableList(),
        note = note, site = site, dest = dest, gate = "被窝", seat = "1A", img = img
    )

    @Test
    fun defaultDbMatchesHarmony() {
        val d = defaultDB()
        assertEquals(1, d.v)
        assertFalse(d.onboarded)
        assertEquals("机长", d.profile.name)
        assertEquals("", d.profile.pass)
        assertTrue(d.profile.passOn)
        assertTrue(d.profile.shell)
        assertTrue(d.profile.sound)
        assertEquals(0, d.profile.age)
        assertEquals("", d.profile.gender)
        assertTrue(d.entries.isEmpty())
        assertTrue(d.sites.isEmpty())
        assertTrue(d.siteApps.isEmpty())
        assertTrue(d.siteAppNames.isEmpty())
        assertEquals(0L, d.stardust)
        assertEquals("moss", d.skin)
        assertEquals(listOf("moss"), d.owned)
        assertEquals(-1, d.fortuneIdx)
        assertFalse(d.day)
        assertEquals("night", d.dayMode)
    }

    @Test
    fun hashMatchesWeb() {
        assertEquals("yhvold", hash("1234"))
        assertEquals("yhuww5", hash("0000"))
        assertEquals("yhuxqd", hash("0123"))
        assertEquals("qgo5p9", hash("humour"))
        assertEquals("45h", hash(""))
    }

    @Test
    fun normSiteNormalizesLikeWeb() {
        assertEquals("sub.foo.example", normSite("https://Sub.Foo.Example/path?a=1"))
        assertEquals("named.example", normSite("https://www.Named.Example/hello"))
        assertEquals("example.com", normSite("  Example.com  "))
        assertEquals("a.b", normSite("www.a.b"))
        assertEquals("x.y", normSite("https://x.y。"))
        assertEquals("", normSite("not a site"))
        assertEquals("", normSite("foo"))
        assertEquals("", normSite(""))
        assertEquals("", normSite(null))
        assertEquals(48, normSite("a".repeat(60) + ".com").length)
    }

    @Test
    fun siteAppConfigSetReadClear() {
        addSite("named.example", "我的小站")
        assertEquals("", siteAppId("named.example"))
        setSiteApp("named.example", " com.example.vpn ", "加速器")
        assertEquals("com.example.vpn", siteAppId("named.example"))
        assertEquals("加速器", siteAppName("named.example"))
        // 无名回退为包名
        setSiteApp("named.example", "com.example.vpn", "   ")
        assertEquals("com.example.vpn", siteAppName("named.example"))
        // 清除写空串
        setSiteApp("named.example", "", "")
        assertEquals("", siteAppId("named.example"))
        assertEquals("", siteAppName("named.example"))
        // 空路线不写入
        val sizeBefore = store.siteApps.size
        setSiteApp("", "com.example.vpn", "X")
        assertEquals(sizeBefore, store.siteApps.size)
        // 截断长度
        setSiteApp("named.example", "p".repeat(200), "n".repeat(40))
        assertEquals(120, siteAppId("named.example").length)
        assertEquals(16, siteAppName("named.example").length)
    }

    @Test
    fun editSiteMigratesNamesAppsEntriesTrashAndSage() {
        addSite("named.example", "我的小站")
        setSiteApp("named.example", "com.example.vpn", "加速器")
        store.entries.add(entry("e1", 1000L, site = "named.example", dest = "我的小站"))
        store.trash.add("named.example")
        store.sage.add("named.example")

        assertTrue(editSite("named.example", "https://Renamed.Example/x", "改名小站"))
        assertFalse(store.sites.contains("named.example"))
        assertTrue(store.sites.contains("renamed.example"))
        assertEquals("", siteName("named.example"))
        assertEquals("改名小站", siteName("renamed.example"))
        assertEquals("com.example.vpn", siteAppId("renamed.example"))
        assertEquals("", siteAppId("named.example"))
        assertEquals("加速器", siteAppName("renamed.example"))
        assertEquals("", siteAppName("named.example"))
        assertEquals("renamed.example", store.entries[0].site)
        assertTrue(store.trash.contains("renamed.example"))
        assertTrue(store.sage.contains("renamed.example"))
        assertFalse(store.trash.contains("named.example"))

        // 与已有路线重名被拒绝
        addSite("other.example", "别处")
        assertFalse(editSite("renamed.example", "other.example", "冲突"))
        // 非法地址被拒绝
        assertFalse(editSite("renamed.example", "not a site", "x"))
    }

    @Test
    fun editSiteToPreviouslyTrashedAddressRestoresIt() {
        addSite("active.example", "现用")
        addSite("old.example", "旧址")
        deleteSite("old.example")
        assertTrue(inTrash("old.example"))

        assertTrue(editSite("active.example", "old.example", "改回旧址"))
        assertFalse(store.sites.contains("active.example"))
        assertTrue(store.sites.contains("old.example"))
        assertFalse(inTrash("old.example"))
        assertEquals("改回旧址", siteName("old.example"))
        assertTrue(siteStats().any { it.site == "old.example" })
    }

    @Test
    fun trashAndSageFlow() {
        addSite("a.example", "A")
        addSite("b.example", "B")
        setSiteApp("a.example", "com.a", "A软件")
        assertTrue(deleteSite("a.example"))
        assertFalse(store.sites.contains("a.example"))
        assertTrue(inTrash("a.example"))
        assertEquals(1, clearTrash())
        assertEquals(0, store.trash.size)
        assertTrue(store.sage.contains("a.example"))
        assertEquals(1, restoreSage())
        assertTrue(store.sites.contains("a.example"))
        assertFalse(inTrash("a.example"))
        // 回收站/反贤者恢复后跳转软件配置还在
        assertEquals("com.a", siteAppId("a.example"))
        assertEquals(0, store.sage.size)
        // 恢复单个
        deleteSite("b.example")
        assertTrue(restoreSite("b.example"))
        assertTrue(store.sites.contains("b.example"))
    }

    @Test
    fun destForUsesSiteNameOrFallback() {
        addSite("named.example", "我的小站")
        assertEquals("我的小站", destFor("https://named.example/x", "随机目的地"))
        assertEquals("other.example", destFor("other.example", "随机"))
        assertEquals("随机目的地", destFor("", "随机目的地"))
        assertEquals("随机目的地", destFor("not a site", "随机目的地"))
    }

    @Test
    fun siteStatsAndQuickSites() {
        addSite("a.example", "A")
        addSite("b.example", "B")
        addSite("c.example", "C")
        store.entries.add(entry("e1", 100L, site = "a.example"))
        store.entries.add(entry("e2", 200L, site = "a.example"))
        store.entries.add(entry("e3", 300L, site = "b.example"))
        store.entries.add(entry("e4", 400L, site = "d.example"))
        deleteSite("c.example")

        val stats = siteStats()
        assertEquals(listOf("a.example", "d.example", "b.example"), stats.map { it.site })
        assertEquals(2, stats[0].count)
        assertEquals(200L, stats[0].last)

        val quick = quickSites()
        assertEquals(listOf("b.example", "a.example", "d.example"), quick)
        assertFalse(quick.contains("c.example"))
    }

    @Test
    fun weekInfoStreakAndChallenges() {
        val today = dayStart(0)
        val yesterday = dayStart(1)
        val twoDaysAgo = dayStart(2)
        val evening = 20 * 3600_000L
        store.entries.add(entry("e1", today + evening, note = "有备注", mood = 4))
        store.entries.add(entry("e2", today + evening + 3600_000L, img = "data:image/png;base64,xx", mood = 4))
        store.entries.add(entry("e3", yesterday + evening, mood = 5))
        store.entries.add(entry("e4", yesterday + evening + 3600_000L, mood = 5))
        store.entries.add(entry("e5", twoDaysAgo + evening, mood = 5))

        val w = weekInfo()
        assertEquals(7, w.days.size)
        assertEquals(5, w.total)
        assertEquals(55L, w.dust)
        assertEquals(2, w.days[6].count)
        assertTrue(w.days[6].today)
        assertEquals("夜里", w.topPeriod)
        assertEquals("尽兴", w.topMood)
        assertEquals(3, streakDays())
        assertEquals(3, flightDays())

        val ch = weeklyChallenges()
        assertEquals(5, ch.size)
        assertEquals(3, ch[0].value)
        assertTrue(ch[0].done)
        assertEquals(1, ch[1].value)
        assertFalse(ch[1].done)
        assertEquals(1, ch[2].value)
        assertTrue(ch[2].done)
        assertEquals(0, ch[3].value)
        assertFalse(ch[3].done)
        assertEquals(5, ch[4].value)
        assertFalse(ch[4].done)
    }

    @Test
    fun growthAchievementsAndDestinations() {
        assertEquals(1, growthInfo().level)
        assertEquals("鹿之气", growthInfo().name)
        assertEquals(3, growthInfo().nextAt)
        assertEquals(0, growthInfo().pct)
        assertEquals("鹿之力，三段！", growthInfo().quote)
        assertEquals(11, GROWTH_LEVELS.size)
        assertEquals("鹿帝", GROWTH_LEVELS.last().name)

        val today = dayStart(0)
        for (i in 0 until 3) {
            store.entries.add(
                entry("e$i", dayStart(i.toLong()) + 10 * 3600_000L + i * 3600_000L, dest = if (i == 0) "梦乡" else "被窝", dur = 60, note = "n")
            )
        }
        val g = growthInfo()
        assertEquals(2, g.level)
        assertEquals("鹿者", g.name)
        assertEquals(7, g.nextAt)
        assertEquals(0, g.pct)

        val ach = achievements()
        assertEquals(42, ach.size)
        assertEquals(1, ach[0].value)
        assertEquals(1, ach[0].target)
        assertTrue(ach[4].value == 3 && ach[4].target == 3)
        assertTrue(ach[12].value == 3)
        // 隐藏成就：一夜七次郎
        assertTrue(ach[20].hidden)
        assertEquals("一夜七次郎", ach[20].name)
        // 回收站 / 恢复计数
        addSite("r.example", "R")
        deleteSite("r.example")
        assertTrue(restoreSite("r.example"))
        assertEquals(1, store.restored)
        val ach2 = achievements()
        assertEquals(1, ach2[33].value)
        assertEquals(1, ach2[41].value)
        // 同步：首次只建基线，不弹旧成就
        store.achReady = false
        store.achSeen = mutableListOf()
        assertTrue(syncAchievements().isEmpty())
        assertTrue(store.achReady)
        assertTrue(store.achSeen.contains("a0"))
        // 新达成：同一天凑满 3 次且同一小时内 → 一日三飞 + 致命节奏，且不重复弹
        store.entries.add(entry("e9", today + 10 * 3600_000L + 10 * 60_000L, dur = 30))
        store.entries.add(entry("e10", today + 10 * 3600_000L + 20 * 60_000L, dur = 30))
        val fresh = syncAchievements()
        val freshNames = fresh.map { it.name }
        // 同一天三次 + 同一小时内三次是必然解锁；「打工人打工魂」依赖运行当天是否为工作日，单独验证。
        assertTrue(freshNames.containsAll(listOf("一日三飞", "致命节奏")))
        assertTrue(syncAchievements().isEmpty())

        // 工作日 09:00–18:00 记录 5 次：固定落在周三，避免随运行当天星期几漂移
        val savedEntries = store.entries.toMutableList()
        store.entries.clear()
        val back = ((java.time.LocalDate.now().dayOfWeek.value - 3) + 7) % 7
        val wed = dayStart(back.toLong())
        for (k in 0 until 5) {
            store.entries.add(entry("w$k", wed + 10 * 3600_000L + k * 60_000L, dur = 30))
        }
        assertEquals(5, achievements()[28].value)
        store.entries.clear()
        store.entries.addAll(savedEntries)

        val dest = destinationStats()
        assertEquals(listOf("被窝", "梦乡"), dest.map { it.name })
        assertEquals(2, dest[0].count)
        assertEquals(1, dest[1].count)
    }

    @Test
    fun jsonRoundTripAndLegacyMigration() {
        addSite("named.example", "我的小站")
        setSiteApp("named.example", "com.example.vpn", "加速器")
        store.entries.add(entry("e1", 123456789L, site = "named.example", dest = "我的小站", note = "n"))
        store.profile.age = 30
        store.stardust = 155
        val raw = encodeDb()

        store = defaultDB()
        val loaded = initFromJson(raw)
        assertEquals("我的小站", siteName("named.example"))
        assertEquals("com.example.vpn", siteAppId("named.example"))
        assertEquals("加速器", siteAppName("named.example"))
        assertEquals(1, loaded.entries.size)
        assertEquals("named.example", loaded.entries[0].site)
        assertEquals(30, loaded.profile.age)
        assertEquals(155L, loaded.stardust)

        // 老数据缺少 siteApps / siteAppNames 时按默认值迁移
        val legacy = """{"v":1,"onboarded":true,"profile":{"name":"老用户","pass":"yhvold","shell":true,"sound":true,"age":0,"gender":""},"entries":[],"sites":["old.example"],"trash":[],"sage":[],"siteNames":{},"stardust":12,"skin":"aurora","owned":["moss","aurora"],"fortuneDate":"","fortuneIdx":-1}"""
        val migrated = initFromJson(legacy)
        assertTrue(migrated.siteApps.isEmpty())
        assertTrue(migrated.siteAppNames.isEmpty())
        assertEquals("老用户", migrated.profile.name)
        assertEquals(listOf("old.example"), migrated.sites)
        // 旧数据没有 passOn 时按开启迁移；旧记录没有 url 时补空串
        assertTrue(migrated.profile.passOn)
        // 旧数据没有 dayMode 时按已保存的 day 落地为固定显示模式
        assertEquals("night", migrated.dayMode)
        store = migrated
        assertTrue(lockEnabled())

        // 口令开关与完整网址在保存后可往返
        store.profile.pass = "yhvold"
        store.profile.passOn = false
        store.entries.add(entry("e2", 2000L, site = "example.com", dest = "示例").also {
            it.url = "https://example.com/watch/123?from=test"
        })
        val round = initFromJson(encodeDb())
        assertFalse(round.profile.passOn)
        assertFalse(lockEnabled())
        assertEquals("https://example.com/watch/123?from=test", round.entries[0].url)
        round.profile.passOn = true
        assertTrue(lockEnabled())

        // 版本不符或损坏数据回退默认
        assertEquals(false, initFromJson("""{"v":2,"onboarded":true}""").onboarded)
        assertEquals(false, initFromJson("{broken").onboarded)
        assertEquals(false, initFromJson(null).onboarded)
    }

    @Test
    fun parseDbAndImportDbRestoreBackup() {
        // 损坏 / 空 / 版本不符 → null，不改动当前数据
        assertNull(parseDb(null))
        assertNull(parseDb(""))
        assertNull(parseDb("{broken"))
        assertNull(parseDb("""{"v":2,"onboarded":true}"""))

        addSite("a.example", "A")
        store.entries.add(entry("e1", 1000L, site = "a.example", dest = "A", note = "n"))
        store.profile.age = 28
        store.stardust = 40
        val raw = encodeDb()

        // 打乱当前数据后用备份恢复（测试里 persist 必须可写，否则 importDb 会回滚）
        persist = { _ -> true }
        store = defaultDB()
        store.profile.age = 99
        store.stardust = 0
        assertTrue(importDb(raw))
        assertEquals(28, db().profile.age)
        assertEquals(40L, db().stardust)
        assertEquals(1, db().entries.size)
        assertEquals("a.example", db().entries[0].site)
        assertEquals("A", siteName("a.example"))

        // 损坏备份不覆盖当前数据
        val beforeAge = db().profile.age
        assertFalse(importDb("{broken"))
        assertEquals(beforeAge, db().profile.age)

        // 落盘失败时回滚到导入前的数据
        persist = { _ -> false }
        store.profile.age = 33
        val beforeRaw = encodeDb()
        val backupRaw = """{"v":1,"onboarded":true,"profile":{"name":"备份","pass":"","shell":true,"sound":true,"age":0,"gender":""},"entries":[],"sites":[],"trash":[],"sage":[],"siteNames":{},"siteApps":{},"siteAppNames":{},"stardust":0,"skin":"moss","owned":["moss"],"fortuneDate":"","fortuneIdx":-1}"""
        assertFalse(importDb(backupRaw))
        assertEquals(33, db().profile.age)
        assertEquals(beforeRaw, encodeDb())
    }

    @Test
    fun miscFormattingHelpers() {
        assertEquals("", fmtDur(0))
        assertEquals("30 分钟", fmtDur(30))
        assertEquals("1 小时+", fmtDur(60))
        assertEquals("不到 1 分钟", tripDurationText(59_000L))
        assertEquals("2 分钟", tripDurationText(125_000L))
        assertEquals("1 小时 5 分钟", tripDurationText(65 * 60_000L))
        assertEquals("2 小时", tripDurationText(120 * 60_000L))
        assertEquals(logArtIndex(""), logArtIndex("鹿"))
        assertTrue(logArtIndex("梦乡") in 0..3)
        assertTrue(infiniteDust() == false)
        store.profile.name = "  Humour "
        assertTrue(infiniteDust())
        assertEquals("∞", dustText())
        store.profile.name = "阿哲"
        store.stardust = 88
        assertEquals("88", dustText())
    }

    @Test
    fun dayModeFixedAndFollowSystem() {
        // 默认黑夜固定模式
        assertEquals("night", modeOf())
        assertEquals(false, isDay())

        // 固定白天：系统深浅色变化不影响
        setDayMode("day")
        assertTrue(isDay())
        assertEquals("day", modeOf())
        setSystemDark(true)
        assertTrue(isDay())
        setSystemDark(false)
        assertTrue(isDay())

        // 跟随系统：系统深色 → 黑夜，系统浅色 → 白天
        setSystemDark(true)
        setDayMode("auto")
        assertEquals("auto", modeOf())
        assertFalse(isDay())
        setSystemDark(false)
        assertTrue(isDay())
        setSystemDark(true)
        assertFalse(isDay())

        // 固定黑夜
        setDayMode("night")
        assertEquals("night", modeOf())
        assertFalse(isDay())
        setSystemDark(false)
        assertFalse(isDay())

        // 非法值忽略，不改变当前模式
        setDayMode("bogus")
        assertEquals("night", modeOf())
        assertEquals("night", modeOf())

        // 旧数据带 day=true 时迁移为白天固定模式；dayMode 可随 JSON 往返
        val legacyDay = parseDb("""{"v":1,"day":true,"entries":[],"sites":[],"trash":[],"sage":[]}""")
        assertNotNull(legacyDay)
        assertEquals("day", legacyDay!!.dayMode)
        store = legacyDay
        setDayMode("auto")
        assertEquals("auto", parseDb(encodeDb())!!.dayMode)
        store = defaultDB()
        setSystemDark(false)
    }
}
