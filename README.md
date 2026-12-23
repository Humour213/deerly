# 鹿了吗 · Deerly

> 记录每一次「起飞」的离线小工具。**娱乐向，不作为任何医疗凭证或健康建议。**

「鹿了吗」是一个以本地记录为主的安卓 / 鸿蒙双端应用：点一下封面，记下这次「起飞」飞了多久、心情如何、在哪个网站起飞、写一句心得，然后生成一张登机牌。记录会自动汇总为本周航迹、路线排行与成就。

- **Android 版（v2.0.0 起）**：`deerly/android-native/`（Kotlin + Jetpack Compose 原生重写，以鸿蒙版为模板移植），`dist/deerly-vX.apk` 为已签名安装包；旧 `deerly/android/` WebView 壳与 `deerly/web/` 保留作浏览器预览 / 测试台，不再随版本更新。
- **鸿蒙版（HarmonyOS）**：`deerly/harmony/`（原生 ArkUI / ArkTS，Stage 模型），不套 WebView，界面与逻辑全部原生实现，功能与安卓版逐项对齐。

界面参考 Apple Music：纯黑底、专辑封面式主卡、红色强调色、液态玻璃悬浮底栏。记录数据只存在本机；仅读取路线图标（favicon）与在应用内打开路线时会联网，不发送任何记录内容。

![首页](docs/screenshots/home.png)
![涂装](docs/screenshots/skins.png)
![记录面板](docs/screenshots/record.png)
![起飞记录](docs/screenshots/log.png)
![起飞路线](docs/screenshots/sites.png)
![登机牌](docs/screenshots/pass.png)

## 功能

- **起飞记录**：时长（10 / 20 / 30 / 45 分钟、1 小时+）、心情、标签（熬夜 / 解压 / 睡前 / 晨间 / 无聊 / 想念）、心得，选填起飞路线。
- **登机牌**：每次记录生成一张登机牌，可保存为图片；起飞路线不会出现在登机牌或分享图里。
- **起飞路线**：记录网站、可填名称、自动读取网站图标、按次数排行，只存本机；记录页可快捷选择已添加的路线或直接跳转添加；列表左滑露出垃圾桶、再滑一次删除；右上角回收站可恢复或「清空」，清空会先进入反贤者模式，手打忏悔语后把删掉的路线全部还回来。每条路线可设置「跳转软件」（安卓从已安装应用列表选择，鸿蒙填写包名 / 标识或链接）：打开路线前会先拉起该软件，返回应用后继续打开网站；路线行右侧的飞机按钮也可直接跳转该软件。没有可用浏览器时，鸿蒙端与安卓端会改用应用内页面打开路线；从路线返回应用时会弹出「鹿了没？」询问并显示停留时长，点「鹿了 · 记一笔」直接打开预填该路线的记录页。
- **记录列表与日历**：日志页顶部是搜索与月度日历，有记录的日期会点亮并按当天起飞次数着色（1 次绿 / 2 次黄 / 3 次+ 红）；点某一天会弹出当天的全部日志，再点一条即可翻出那次的登机牌。搜索用于筛选日历中的记录日期。记录行与路线行手势一致：左滑露出删除（再滑一次直接删除）、右滑直接编辑记录（编辑不重复发放星尘）。
- **涂装**：四套配色（苔藓号 / 极光号 / 汤圆号 / 霓虹号），用记录攒下的星尘兑换，入口在「我的」。
- **本周航迹（周报）**：并入日志页顶部，展示最近 7 天起飞次数、最常起飞时段与心情分布。
- **口令外壳**：一个能当计算器用的入口，输入正确口令后按 `=` 解锁；也可切到 4 位口令圆点输入页解锁。
- **我的**：昵称、年龄、解锁口令、涂装、计算器外壳与提示音设置，导出 JSON 备份、导出到文件、从文件恢复、恢复自动备份，清空数据。
- **数据备份与恢复**（v2.0.3）：每次成功保存后自动写一份 `deerly_auto_backup.json` 并滚动保留上一份；「我的」页可导出完整 JSON 到系统文件选择器、从文件恢复、或一键恢复最近自动备份，导入前均需确认，失败时数据保持不变。安卓通过系统文件选择器（SAF），鸿蒙通过 `DocumentViewPicker`。
- **鸿蒙桌面小组件**（v2.0.3）：2×2「记一笔」卡片，点击直接打开记录面板；冷启动（解锁后）与热启动（已在主界面）都会自动弹出记录。安卓端不做小组件。
- **首页**：每次进入应用都固定回到首页，方便直接记录；主封面、起飞天数 / 星尘 / 本周起飞统计卡，以及由记录衍生的鹿角成长、鹿相册、目的地收集、每周挑战四个瓷砖入口。
- **记录衍生内容**：鹿角按累计起飞天数成长；相册汇总记录配图；目的地按次数收集并回看最近记录；每周挑战展示最近 7 天的记录进度。
- **频率参考**：登机牌结果页显示最近 7 天起飞次数与年龄参考水平，不再显示「打败同龄人百分比」。点「参考依据」可查看数据来源与局限。
- **成就**：14 项记录向成就，自动按记录数据解锁，显示图标、名称、具体条件与进度；入口在首页底部「查看成就」（右侧显示已完成 / 总数），「我的」页不再重复放置。
- **隐私**：全部记录数据保存在本机（安卓原生版为 SharedPreferences，旧安卓 / Web 版为 `localStorage`，鸿蒙为应用偏好存储），不上传、无账号；仅读取路线图标时向对应网站请求 favicon、在应用内打开路线时会联网，不发送记录内容。

## 历史版本

每个版本对应一个 git tag，`dist/` 下附带用同一把密钥签名、可直接安装的 APK（覆盖安装即可升级）。

| 版本 | 主要变化 | APK |
| --- | --- | --- |
| `v1.0.0` | 首个版本：Apple Music 风格界面、离线 WebView 壳、星图与涂装 | [deerly-v1.0.0.apk](dist/deerly-v1.0.0.apk) |
| `v1.0.1` | 口令键盘加高、首页更整洁、页面切换过渡、时长与标签优化 | [deerly-v1.0.1.apk](dist/deerly-v1.0.1.apk) |
| `v1.0.2` | 恢复「为你准备」瓷砖，移除每日一签，新增起飞网址记录 | [deerly-v1.0.2.apk](dist/deerly-v1.0.2.apk) |
| `v1.0.3` | 计算器重写为图标式按键 + 新自适应图标（苔藓渐变「鹿」） | [deerly-v1.0.3.apk](dist/deerly-v1.0.3.apk) |
| `v1.0.4` | 修复计算器等号键在旧 WebView 上被压扁的问题 | [deerly-v1.0.4.apk](dist/deerly-v1.0.4.apk) |
| `v1.0.5` | 涂装独立成弹层不再跳星图；去掉「塔台」「鹿角工坊」等黑话，文案全面直白化 | [deerly-v1.0.5.apk](dist/deerly-v1.0.5.apk) |
| `v1.0.6` | 星图页顶部新增本月日历（按次数分色点亮、可切月、点日期看小结），星图移到日历下方 | [deerly-v1.0.6.apk](dist/deerly-v1.0.6.apk) |
| `v1.0.7` | 新增鸿蒙版（HarmonyOS），功能与安卓版对齐；双端版本号统一；修复原生端数组震动时长丢失 | [deerly-v1.0.7.apk](dist/deerly-v1.0.7.apk) |
| `v1.0.8` | 鸿蒙版重写为原生 ArkUI；日历移入日志页、点日期弹出当天日志；清理注释与提示文案 | [deerly-v1.0.8.apk](dist/deerly-v1.0.8.apk) |
| `v1.0.9` | 鸿蒙原生版对照 APK 补齐全部动效与细节（背景色块漂移、按压反馈、页面/弹层/Toast 动画、错误抖动），改用华为官方 HarmonyOS Symbol 图标，修复设置口令页错位 | [deerly-v1.0.9.apk](dist/deerly-v1.0.9.apk) |
| `v1.0.10` | 点击日历任意日期都进入当天记录（没记录也显示空态），点记录看登机牌；删除计算器底部及页面上的多余操作提示 | [deerly-v1.0.10.apk](dist/deerly-v1.0.10.apk) |
| `v1.0.11` | 重画首页登机牌瓷砖图（迷你登机牌卡片）；双端逐字清理「顺便说一句」「本周一句」、极夜航线短篇、自动填入等多余文案与提示 | [deerly-v1.0.11.apk](dist/deerly-v1.0.11.apk) |
| `v1.0.12` | 鸿蒙登机牌改用原生组件重绘（修复文字不显示）并支持保存分享图；双端新增每次起飞配图、年龄设置与「打败了 XX% 的人」 | [deerly-v1.0.12.apk](dist/deerly-v1.0.12.apk) |
| `v1.0.13` | 双端删除解释性文字并改为图标；新增 16 项记录向成就与进度页 | [deerly-v1.0.13.apk](dist/deerly-v1.0.13.apk) |
| `v1.0.14` | 删除星图、重排首页与 Dock；本周航迹并入日志、网址独立成页、涂装移入我的；鸿蒙接入官方 HDS 沉浸 Dock，修复口令红点并补齐双端粘贴按钮 | [deerly-v1.0.14.apk](dist/deerly-v1.0.14.apk) |
| `v1.0.15` | 修复鸿蒙 Dock 图标与密码圆点，恢复解锁和切页动画；双端首页统计放大、记录页单屏化、网址添加与浏览器跳转、日志去重、成就改名与入口调整 | [deerly-v1.0.15.apk](dist/deerly-v1.0.15.apk) |
| `v1.0.16` | 修复鸿蒙口令圆点拉伸错位；首页恢复封面统计卡与「为你准备」瓷砖；「打败同龄人」改为最近 7 天频率与年龄参考，附调查论文来源及娱乐分档说明 | [deerly-v1.0.16.apk](dist/deerly-v1.0.16.apk) |
| `v1.0.18` | 首页四个瓷砖改为记录衍生的鹿角成长、鹿相册、目的地收集与每周挑战，新增四个双端内容页并保留原尺寸排版 | [deerly-v1.0.18.apk](dist/deerly-v1.0.18.apk) |
| `v1.0.19` | 修复安卓 / Web 底部 Dock 仍按 3 列布局导致第 4 个页签换行重叠的问题，改为稳定 4 列并防止文字换行 | [deerly-v1.0.19.apk](dist/deerly-v1.0.19.apk) |
| `v1.0.20` | 进入应用固定回首页；修复网址添加按钮闪烁、日志卡片间距和我的页排版；Dock 文案改为「我的」；鸿蒙网址列表对齐安卓样式 | [deerly-v1.0.20.apk](dist/deerly-v1.0.20.apk) |
| `v1.0.21` | 修复鸿蒙口令圆点错位、首页瓷砖只能上下滚动、添加起飞网址粘贴失效；粘贴按钮改为合规安全组件样式 | [deerly-v1.0.21.apk](dist/deerly-v1.0.21.apk) |
| `v1.0.22` | 首页统计区改为苹果健康摘要风格：起飞天数 / 星尘 / 本周起飞改为三张独立磨砂卡，配彩色图标徽章与白色数字 | [deerly-v1.0.22.apk](dist/deerly-v1.0.22.apk) |
| `v1.0.23` | 底部 Dock 改为居中悬浮胶囊并减少底部黑色占位；安卓 / 鸿蒙适配沉浸式状态栏与导航栏，系统栏透明、内容避开安全区 | [deerly-v1.0.23.apk](dist/deerly-v1.0.23.apk) |
| `v1.0.24` | 彻底移除 Dock 背后黑色遮挡并上移胶囊；首页统计改为「主卡 + 双小卡」摘要布局；周报改为“约打败同龄人”娱乐估算；登机牌下方增加图片与用户信息；鸿蒙鹿角成长改图标、口令圆点对齐安卓 | [deerly-v1.0.24.apk](dist/deerly-v1.0.24.apk) |
| `v1.0.25` | 鸿蒙底部 Dock 改回官方 HDS `HdsTabs` 并启用系统材质（液态玻璃）同时关闭渐变遮罩；双端登机牌结果页恢复最近 7 天「频率参考」与「参考依据」 | [deerly-v1.0.25.apk](dist/deerly-v1.0.25.apk) |
| `v1.0.26` | 修复安卓 / Web 设置口令页 4 个口令圆点靠左错位的问题，改为水平居中 | [deerly-v1.0.26.apk](dist/deerly-v1.0.26.apk) |
| `v1.0.27` | 修复以 0 开头的 4 位口令在计算器外壳无法输入解锁；修复 Web / 安卓登机牌「换个目的地」后信息区目的地不同步 | [deerly-v1.0.27.apk](dist/deerly-v1.0.27.apk) |
| `v1.0.28` | 鸿蒙口令界面（设置口令 + 圆点锁屏）对齐安卓 / Web：圆点外环与光晕、错误晃动、间距与键盘样式；鸿蒙「鹿角成长」改用官方符号 `leaf_fill`；鸿蒙首页补齐「查看起飞记录」入口 | [deerly-v1.0.28.apk](dist/deerly-v1.0.28.apk) |
| `v1.0.29` | 双端深度自检修复：鸿蒙「本周航迹」柱状图比例、成长升级文案与卡片底色、成就双列卡片、相册 / 目的地空态与网格、弹层完成按钮与「星尘兑换」标题、日历当天日志 kicker、网址页数量胶囊、记录页标题排版、震动节奏与输入框自动聚焦对齐安卓 / Web；双端纯逻辑对拍 24 项通过 | [deerly-v1.0.29.apk](dist/deerly-v1.0.29.apk) |
| `v1.0.30` | 鸿蒙锁屏圆点去掉黑色方块；网址可填名称并读取网站图标；记录页快选网址与「＋ 添加网址」入口，无浏览器时改用应用内 Web 打开；网址左滑露出垃圾桶、再滑一次删除；右上角改为回收站，可单个恢复 / 清空，清空先进入「反贤者模式」手打忏悔语后把删掉的网址还回来；记录页可选起飞时间并修正按钮尺寸 | [deerly-v1.0.30.apk](dist/deerly-v1.0.30.apk) |
| `v1.0.31` | 从收录的网址返回应用时弹出「鹿了没？」询问，显示停留时长并可一键打开预填该网址的记录页；鸿蒙「我的」页对齐安卓排版：操作按钮居中、红色箭头、去掉末行多余分隔线与多余内边距、开关尺寸对齐 | [deerly-v1.0.31.apk](dist/deerly-v1.0.31.apk) |
| `v1.0.32` | 修复鸿蒙记录页「起飞时间」无法调整（改用 UIContext 日期 / 时间选择对话框）；首页底部「查看起飞记录」改为「查看成就」入口并显示完成数，同时移除「我的」页的成就入口 | [deerly-v1.0.32.apk](dist/deerly-v1.0.32.apk) |
| `v1.0.33` | 添加网址等底部弹层避让输入法：安卓沉浸式窗口监听 IME insets 垫高 WebView、Web 侧按 `visualViewport` 键盘高度抬升弹层并滚动聚焦输入框、鸿蒙按键盘避让区收底，输入框与「添加」按钮不再被键盘挡住 | [deerly-v1.0.33.apk](dist/deerly-v1.0.33.apk) |
| `v1.0.34` | 网址页左滑删除按钮改为圆形红底；回收站「清空」改为仅从前端隐藏（数据仍保留本地），清空后显示「反贤者模式」按钮，手打忏悔语后把清空的网址全部加回列表 | [deerly-v1.0.34.apk](dist/deerly-v1.0.34.apk) |
| `v1.0.35` | 文案统一为「起飞路线 / 路线」；修复鸿蒙成长/挑战/成就进度条居中填充改为从左向右；后门昵称 Humour 拥有无限星尘（显示 ∞ 且兑换不扣）；鸿蒙星尘图标居中、移除 Dock 下方黑色渐变蒙版、状态栏与键盘改用系统默认避让；安卓补齐状态栏/导航栏 insets | [deerly-v1.0.35.apk](dist/deerly-v1.0.35.apk) |
| `v1.0.36` | 鸿蒙恢复上下沉浸状态栏/导航栏与手搓键盘避让，背景层独立铺满全屏消除 Dock 下方黑层；双端路线行新增右滑编辑（与左滑删除同款圆形按钮，仅换铅笔图标与配色），编辑可改名称与地址并同步历史记录；加方向锁避免左右滑与纵向滚动抢手势 | [deerly-v1.0.36.apk](dist/deerly-v1.0.36.apk) |
| `v1.0.40` | 双端新增指纹 / 人脸解锁：开启后锁屏直接调用系统生物识别（安卓 `BiometricPrompt`、鸿蒙 `userAuth`），验证通过免输入口令，取消 / 失败可重试或回退口令，设备未录入时自动走原口令路径；「我的」页新增开关。双端起飞路线可设置「跳转软件」：打开路线前先拉起指定软件，返回应用后继续打开网站；路线行新增飞机按钮可直接跳转；安卓可从已安装应用列表选择，鸿蒙填包名 / 标识或链接 | [deerly-v1.0.40.apk](dist/deerly-v1.0.40.apk) |
| `v1.0.39` | 体验修复：双端路线行删除/编辑手势优先（鸿蒙关闭 Dock 标签页左右滑动切换页面）；鸿蒙应用内网页头部改用随涂装变化的背景层并与状态栏融为一体，右上角「应用内打开」改为飞机按钮，按打开网页到点击的停留时长快捷记录起飞；登机牌目的地改为网页名称（有网页时「换个目的地」变为「换个登机口」）；双端起飞记录图标改为网页图标、无图标回退网页名称首字；鸿蒙修复记录面板时长与标签点选不刷新（Chip 选中态改为响应式）| [deerly-v1.0.39.apk](dist/deerly-v1.0.39.apk) |
| `v1.0.38` | 代码自检修复：Web 启动（锁屏 / 引导页）即同步主题色、主题色 meta 与 favicon 并通知安卓切图标；安卓 4 个图标 alias 每进程重新校验，先启用目标再停用其余避免桌面入口空档；鸿蒙全部调色板与主题取色显式读取 `rev`，换装后各视图（含嵌套组件）即时重绘 | [deerly-v1.0.38.apk](dist/deerly-v1.0.38.apk) |
| `v1.0.37` | 涂装主题色全面生效：双端主色、按钮 / 选中态 / 进度条 / 徽标等随涂装即时切换，背景改为每款涂装专属配色渐变并加强环境色块；安卓桌面图标随涂装切换（4 套自适应 + 传统图标），Web 标签页图标 / theme-color 同步 | [deerly-v1.0.37.apk](dist/deerly-v1.0.37.apk) |
| `v2.0.0` | **安卓端原生重写**：不再套 WebView，改用 Kotlin + Jetpack Compose，以鸿蒙版结构逐项移植全部页面、弹层、动效与状态机（引导 / 计算器与口令锁 / 四页签 Dock / 记录 / 登机牌 / 日志日历与周报 / 路线排行与回收站 / 我的与全部设置 / 涂装 / 成就 / 四个收藏页 / 应用内网页）；数据改存 SharedPreferences，按「全新软件」写，不迁移旧版 localStorage；包名切回 `com.deerly.app` 并用同一把密钥签名，可直接覆盖升级 | [deerly-v2.0.0.apk](dist/deerly-v2.0.0.apk) |
| `v2.0.1` | 体验修复：移除双端生物识别解锁（安卓仅首次可用、鸿蒙无法调起，连带移除「我的」页开关与权限）；应用内网页右上角飞机改为打开记录面板并预填路线与停留时长，不再一键直接保存；安卓口令页整体下移；日志页删除与日历下方重复的右上角飞机 / 次数胶囊；「鹿了没」页删除与「还没鹿」重复的右上角 ×；底部弹层改为高度随内容自适应、整个面板一起滚动，消除嵌套滚动；安卓选应用列表加搜索，鸿蒙新增「系统选择」模式并支持 scheme 链接以兼容卓易通里的 VPN | [deerly-v2.0.1.apk](dist/deerly-v2.0.1.apk) |
| `v2.0.2` | 路线与记录修复：保存接口返回真实落盘结果（安卓 `commit()` / 鸿蒙 `await flush()`），只有保存成功才提示「已保存」，失败回滚；正常路线改址到回收站里的地址时自动恢复正常显示；应用内跳转 VPN / 软件期间不重复要求口令验证，真正退到后台仍上锁；起飞记录与起飞路线手势一致，支持左滑删除、右滑编辑（编辑已有记录不重复加星尘，图片与删除状态同步） | [deerly-v2.0.2.apk](dist/deerly-v2.0.2.apk) |
| `v2.0.3` | **数据备份 / 恢复闭环**（双端）：每次保存成功后自动备份并滚动保留上一份；「我的」页新增导出到文件、从文件恢复、恢复自动备份，导入前确认、失败回滚；解析校验 `v==1` 后才覆盖。**鸿蒙桌面小组件**：2×2「记一笔」卡片，点击直接打开记录面板（冷启动解锁后与热启动均生效）；安卓端不做小组件 | [deerly-v2.0.3.apk](dist/deerly-v2.0.3.apk) |
| `v2.0.4` | 体验修复：网页内快捷起飞改为半窗叠在网页上（不退网页，返回键先关半窗）；路线标号统一为第一名渐变样式；修复左滑删除双次滑动（拖动结束先对齐再放手，手势键不再随展开重建）；鸿蒙搜索去掉连带布局的 `.animation()`；安卓日志图标挖空不再写死背景色、铅笔图标重绘、日历起飞次数色块改 1 绿 / 2 黄 / 3+ 红 | [deerly-v2.0.4.apk](dist/deerly-v2.0.4.apk) |
| `v2.0.5` | 半窗右上角 × 去冗余：底部已有「完成 / 知道了 / 取消」等出口的半窗（成就、四个收藏页、周报、登机牌、文本确认弹层）不再显示 ×；保存类表单与回收站 / 涂装 / 某天日志保留 × | [deerly-v2.0.5.apk](dist/deerly-v2.0.5.apk) |
| `v2.0.6` | 安卓半窗沉浸导航栏适配（面板背景铺到屏幕底边、内容避让导航栏 / 键盘）、安卓口令界面略上移；首页三张统计卡统一不透明底色；双端主内容画布延伸至悬浮 Dock 下方（「为你准备」瓷砖不再被截断），补齐各页底部留白与路线页悬浮按钮位置 | [deerly-v2.0.6.apk](dist/deerly-v2.0.6.apk) |
| `v2.0.7` | 双端主内容画布同时铺满状态栏区域（标题仍避让状态栏）；「我的」页导出 / 恢复 / 清空收进「数据管理」二级半窗；修复启动或更新后涂装背景回落默认（鸿蒙读档后立即刷新、安卓背景层订阅涂装变更）；重新设计四套涂装配色并加强环境色块：苔藓号墨绿 + 暖金、极光号极夜深蓝 + 青紫、汤圆号暖棕红 + 奶油橙、霓虹号暗紫 + 霓虹粉 + 电光青；双端左滑删除 / 右滑编辑统一为两次确认（先滑开露出按钮，再滑一次或点按钮触发），越界加弹性阻尼、拖动跟手无延迟并修复未过阈值时卡片卡在半路 | [deerly-v2.0.7.apk](dist/deerly-v2.0.7.apk) |
| `v2.0.8` | 修复鸿蒙端「我的」页「启动计算器外壳」「提示音」两个开关点不动：`@Builder` 按值传参导致 `Toggle` 被旧值改回，改为独立子组件 `MeSwitchRow` / `MeInfoRow` 用 `@Prop` 单向同步（切涂装 / 改昵称后行内副标题也即时刷新） | [deerly-v2.0.8.apk](dist/deerly-v2.0.8.apk) |
| `v2.0.9` | 新增白天 / 黑夜模式（双端）：涂装半窗顶部加「显示模式」分段开关，四套涂装各自配一套日间浅色背景与强调色（装饰渐变保持原样，卡片 / 文字 / 描边 / 输入框全部随模式切换）；偏好写入本地数据，启动后保持 | [deerly-v2.0.9.apk](dist/deerly-v2.0.9.apk) |
| `v2.1.7` | **鸿蒙开关 Dock 闪动修复 + 安卓端排查**：鸿蒙 `Index.ets` 将 `barFloatingStyle` 与 `rev` 解耦——新增 `dockDay` 状态与缓存的两套样式对象，仅白天/黑夜切换时更新 `gradientMask`，点击「提示音 / 启动计算器外壳」保存数据时不再重设悬浮栏触发 HDS 定位动画（Dock 不再从顶部闪到底部）；安卓端排查确认无同类问题（Compose 重组保节点，Dock 入场动画仅 `LaunchedEffect(Unit)` 执行一次，Switch 仅自身滑块动画） | [deerly-v2.1.7.apk](dist/deerly-v2.1.7.apk) |
| `v2.1.6` | **鸿蒙 Dock 还原 v2.0.0 样式 + 移除底部导航条黑带**：恢复 v2.0.0 的 HDS 自适应液态玻璃悬浮 Dock（`MaterialType.ADAPTIVE` 材质、手指按下光效保留），去掉 v2.1.4 误加的整体背景色 / 模糊层，白天与黑夜统一为同一套玻璃胶囊；仅按主题覆盖 `gradientMask` 背板蒙层——白天透明（消除系统深色模式下默认 `#99000000` 蒙层在浅色背景底部形成的黑色横带），黑夜保持默认 `#99000000` | [deerly-v2.1.6.apk](dist/deerly-v2.1.6.apk) |
| `v2.1.5` | **安卓白天模式移除 Dock 阴影 + 代码清理优化**：安卓 `Dock.kt` 白天模式下不再绘制底部阴影（夜间保持原深色玻璃胶囊与投影），胶囊与页签圆角形状提升为常量复用；鸿蒙抽取共用 `PinPad` 组件消除引导页与解锁页重复的 4×3 口令键盘，Dock 底色 / 光效色收归 `Data.ets` 主题令牌（`cDockBg` / `cDockLight`），修复引导切换步骤时沿用旧滚动偏移的问题，移除已废弃的 `TabItem` 组件 | [deerly-v2.1.5.apk](dist/deerly-v2.1.5.apk) |
| `v2.1.4` | **鸿蒙 Dock 透明化 + 口令界面禁滑**：鸿蒙底部悬浮 Dock 关闭跟随系统深色模式的 HDS 自适应材质（`MaterialType.NONE`），改为应用内主题的半透明胶囊（白天暖白 `rgba(255,253,248,0.72)` / 黑夜深色玻璃 `rgba(44,44,48,0.62)`）+ 轻模糊 + 跟随主题的光效色，切白天后不再变成黑夜胶囊；鸿蒙引导流程「设一个 4 位口令」页禁用滚动交互与回弹（`enableScrollInteraction(false)` + `EdgeEffect.None`），数字键盘不再整页滑动 | [deerly-v2.1.4.apk](dist/deerly-v2.1.4.apk) |
| `v2.1.3` | **修复双端主题显示问题**：安卓「我的」页「启动计算器外壳 / 提示音」开关改为随日夜模式变色（白天浅灰轨道 + 亮色强调轨道，不再黑轨道）；修复安卓冷启动读档后未同步 `dayMode` 导致白天模式卡片 / 控件仍为夜间深色的问题；鸿蒙开关补全 `switchStyle`（关闭态浅灰轨道 + 白色圆点，不再看不到圆点）；双端背景色块 / 首页瓷砖 / 统计卡 / 各类组件在切换白天 / 黑夜后立即随主题刷新（鸿蒙所有主题令牌读取 `rev` 状态、`@Builder` 按值传色改为内部现取；安卓背景与徽标订阅 `dayMode`） | [deerly-v2.1.3.apk](dist/deerly-v2.1.3.apk) |
| `v2.1.2` | **安卓界面视觉优化**：白天模式 Dock 栏改为暖白磨砂胶囊 + 强调色选中态（不再黑底看不清）；首页「鹿」字水印白天提高对比度；全局字体切换为宋体 / Noto Serif 风格（`FontFamily.Serif`，日夜统一）；「鹿角成长」图标重绘为圆形徽章 + 实心鹿头剪影（镂空眼睛）+ 加粗鹿角与等级角枝 + Lv.10 星芒；白天统计卡改用与登机牌粉彩配套的鲜绿 / 暖金 / 涂装强调色与纯白卡片底 | [deerly-v2.1.2.apk](dist/deerly-v2.1.2.apk) |
| `v2.1.1` | **修复日夜开关 + 白天模式重做 + 成长半窗精简 + 鹿角图标重做**（双端）：鸿蒙涂装页「黑夜 / 白天」开关改为 `@Prop` 子组件 `ModeOption` 修复点不动；成长半窗右上角只留 ⓘ、去掉底部「查看全部 11 阶」重复入口；首页鹿角成长图标改为 Canvas 手绘鹿角徽章（圆底 + 双主梁 + 鹿头 + 按等级长角枝 + Lv.10 星芒）；重写四套日间调色板（浅色纸感底 + 明亮粉彩 hero / art / l1–l4 + 深色强调色），新增 `cOnArt / cOnArt2 / cShadow`、`markArt()`、`logArtOf()` / `LOG_ART_DAY`，首页 hero / 瓷砖 / 头像、目的地卡片、挑战进度、日志与日历、站点列表、粘贴按钮、登机牌星尘等全部接入日间配色 | [deerly-v2.1.1.apk](dist/deerly-v2.1.1.apk) |
| `v2.1.0` | **鹿角成长等级系统重做 + 成就扩充 + 达成弹窗**（双端）：11 阶斗破风称号（鹿之气 → 鹿帝，按累计起飞天数 0/3/7/14/30/60/100/150/220/300/365 晋升，每阶配一句原文微改梗句）；成长半窗显示当前称号与台词，右上角 ⓘ 或「查看全部 11 阶」打开等级总览（当前高亮、未解锁置灰）；首页鹿角成长瓷砖换成随等级长角枝的鹿角徽章（Lv.2/4/7/10 各长一对）。成就扩充到 42 个（新增贪狼之握、不灭之握、致命节奏、贤者时间、下次一定、时间管理大师、秋名山车神、我全都要、真香、你已有取死之道、没有废物的武魂只有废物的魂师、复活吧我的爱人！等，隐藏成就「一夜七次郎」达成前显示？？？）；新增持久计数 `restored`（累计恢复路线）与 `achSeen/achReady`（已弹过的成就）。成就达成时顶部滑入统一风格弹窗（深色/浅色自适应卡片 + 强调色图标 + 成就名与条件），多条依次排队展示；首次升级只建基线，不补弹旧成就 | [deerly-v2.1.0.apk](dist/deerly-v2.1.0.apk) |

> 鸿蒙版自 v1.0.8 起为原生 ArkUI 实现（不再加载网页）；安卓版自 v2.0.0 起为 Kotlin + Jetpack Compose 原生实现，两端功能逐项对齐。鸿蒙安装包（`.hap`）需要开发者签名，仓库不附带签名材料，构建方式见下文「构建鸿蒙 HAP」。

更细的改动见 [CHANGELOG.md](CHANGELOG.md)。

## 项目结构

```
deerly/
├── web/                    # 安卓端前端来源（也可直接用浏览器打开 index.html 预览）
│   ├── index.html          # 页面骨架：首页 / 日志 / 网址 / 我 + 底部弹层
│   ├── style.css           # Apple Music 风格样式 + 玻璃弹层
│   └── app.js              # 状态、计算器、登机牌 Canvas、网址、涂装、周报
├── android/                # 旧安卓 WebView 壳（保留作预览 / 测试台）
│   ├── AndroidManifest.xml # 包名 com.deerly.app，minSdk 26 / targetSdk 34
│   ├── java/com/deerly/app/MainActivity.java  # WebView 壳 + JS 桥 DeerBridge
│   └── res/                # 图标、颜色、主题
├── android-native/         # 安卓原生应用（Kotlin + Jetpack Compose，v2.0.0 起）
│   ├── app/build.gradle.kts # 包名 com.deerly.app，versionCode 217 / 2.1.7，release 用同一把密钥签名
│   └── app/src/main/java/com/deerly/app/
│       ├── data/            # Data.kt（模型 / 常量 / 统计 / 序列化）、DeerStore.kt（本地持久化）
│       ├── platform/        # 震动 / 提示音 / 剪贴板 / 图片 / 应用跳转 / favicon
│       ├── ui/components/   # 手绘图标、Dock、弹层容器与通用组件
│       ├── ui/screens/     # 引导 / 锁屏 / 四页签 / 应用内网页
│       └── ui/sheets/      # 记录、登机牌、日志、路线、涂装、成就等全部弹层
├── harmony/                # 鸿蒙原生应用（Stage 模型，ArkUI / ArkTS）
│   ├── AppScope/           # 包名 com.humour.deerly、版本号、应用图标
│   ├── entry/              # 入口模块
│   │   └── src/main/
│   │       ├── ets/entryability/EntryAbility.ets   # 深色模式、黑色状态栏
│   │       ├── ets/pages/Index.ets                 # 状态机：引导 / 口令锁 / HDS 四页签 / 弹层 / 返回键
│   │       ├── ets/common/Data.ets                 # 数据模型、本地存储、文案、网址与周报算法
│   │       ├── ets/view/                           # HomeView / LogView / SitesView / MeView / 各底部弹层
│   │       ├── ets/entrybackupability/             # 系统备份扩展
│   │       └── resources/rawfile/                  # ding.wav / star.wav 提示音
│   ├── build-profile.json5 # SDK 版本（target 26.0.0 / compatible 6.1.1(24)）、不附带签名
│   └── hvigor/             # hvigor 配置
├── make-icons.py           # 宋体「鹿」+ 苔藓渐变：生成安卓各密度图标与鸿蒙分层图标
├── make-sounds.py          # 生成提示音 ding.wav / star.wav
├── sync-web.sh             # 把 web/ 同步到 android/assets
├── build-apk.sh            # 旧 WebView 版一键打包（aapt2 + javac + d8 + zipalign + apksigner，无需 Gradle）
├── build-native.sh         # 原生版一键构建（Gradle 8.10.2 + 阿里云镜像，默认 assembleDebug）
└── build-hap.sh            # 鸿蒙一键打包（调用 DevEco Studio 自带的 hvigorw）
dist/                       # 各版本已签名的 APK（鸿蒙 HAP 需本地签名，不随仓库分发）
docs/screenshots/           # 界面截图
```

### 双端同步约定

- 安卓端页面改 `deerly/web/`，改完运行 `bash deerly/sync-web.sh`（或直接运行 `build-apk.sh` 会自动同步）更新 `android/assets/`。
- 鸿蒙端是原生 ArkUI 工程，功能改动需要在 `deerly/harmony/entry/src/main/ets/` 下同步改一份；文案常量集中在 `common/Data.ets`。
- 安卓原生版以鸿蒙版为模板：`deerly/android-native/app/src/main/java/com/deerly/app/data/Data.kt` 对应 `common/Data.ets`，`ui/screens/` 与 `ui/sheets/` 对应鸿蒙 `view/`，`ui/screens/MainStage.kt` 对应 `pages/Index.ets` 的状态机。旧 `web/` 只作预览 / 测试台，不再与双端同步。
- 版本号：自 v2.0.3 起安卓与鸿蒙双端对齐（`versionName` 与 `versionCode` 一致）。安卓在 `deerly/android-native/app/build.gradle.kts`（`versionCode` / `versionName`）与 `data/Data.kt` 的 `APP_VERSION`；鸿蒙在 `deerly/harmony/AppScope/app.json5`、`deerly/build-hap.sh` 的 `VERSION_NAME` 与 `common/Data.ets` 的 `APP_VERSION`；旧版链沿用原有位置（`deerly/web/index.html` 页脚、`deerly/android/AndroidManifest.xml` 与 `deerly/build-apk.sh`）。

## 构建 APK

环境要求：Android SDK（`build-tools;34.0.0` 与 `platforms;android-34`）、JDK 17 及以上、Python 3、Git Bash / bash。

```bash
# 原生版（v2.0.0 起，Gradle 8.10.2 与 Android SDK 会自动放到 .build/ 下）
bash deerly/build-native.sh                 # 默认 assembleDebug
bash deerly/build-native.sh testDebugUnitTest # JVM 单测
bash deerly/build-native.sh assembleRelease  # 已签名 release APK
# 产物：deerly/android-native/app/build/outputs/apk/release/app-release.apk
#       发布时复制到 dist/deerly-v2.1.7.apk（versionName 2.1.7 / versionCode 217）

# 旧 WebView 版（保留作预览 / 测试台）
bash deerly/build-apk.sh
```

说明：

- 仓库**不包含**签名密钥（`*.keystore` 已被忽略）。原生版 `app/build.gradle.kts` 的 release 签名配置指向 `deerly/deerly.keystore`（与旧版 `build-apk.sh` 同一把密钥）；本地没有该密钥时 `assembleRelease` 会产出未签名包，`dist/` 中的安装包由维护者签名后提供。
- 旧版首次在本地构建时会自动生成一把新密钥，因此自行构建的旧版 APK 与 `dist/` 中的安装包签名不同；如需覆盖安装 `dist/` 里的版本，请先卸载旧版。
- 可选环境变量：`ANDROID_SDK`、`JAVA_HOME`、`BUILD_TOOLS`、`VERSION_CODE`、`VERSION_NAME`。
- `build-apk.sh` 的 Windows 路径与非 Windows 工具名均已兼容；默认在 Windows + Git Bash 下验证通过。

## 构建鸿蒙 HAP（HarmonyOS）

环境要求：DevEco Studio（默认 `D:/DevEco Studio`，可用 `DEVECO_HOME` 覆盖；工程按 HarmonyOS 6.1.1(24) 及以上、target 26.0.0 配置）。

```bash
# 一键构建 release HAP（鸿蒙端为原生工程，不需要同步网页）
bash deerly/build-hap.sh
# 构建命令本身（在 deerly/harmony 下）：
#   hvigorw assembleHap --mode module -p product=default -p buildMode=release --no-daemon
```

关于签名：

- 仓库**不包含**鸿蒙签名材料，`deerly/harmony/build-profile.json5` 里 `signingConfigs` 为空，直接构建得到的是**未签名 HAP**（`deerly-harmony-v2.1.7-unsigned.hap`，只用于确认能编译通过，不能直接安装）。
- 要装到真机或模拟器：用 DevEco Studio 打开 `deerly/harmony`，登录华为账号后进入 **File → Project Structure → Signing Configs**，勾选 **Automatically generate signature**。DevEco 会把签名配置写回 `build-profile.json5`，之后重新运行 `bash deerly/build-hap.sh` 就会产出已签名 HAP，并自动复制到 `dist/deerly-harmony-v2.1.7.hap`；未签名构建也会复制为 `dist/deerly-harmony-v2.1.7-unsigned.hap`。也可以直接在 DevEco Studio 里点 Run 安装到已连接的鸿蒙设备。
- 工程申请 `ohos.permission.VIBRATE` 与 `ohos.permission.INTERNET`（仅用于读取网站图标与应用内打开所收录的路线）；所有记录数据仍只保存在本机，`compatibleSdkVersion` 为 `6.1.1(24)`（HarmonyOS 5 及以上）。

## 浏览器预览与调试

直接用浏览器打开 `deerly/web/index.html` 即可使用全部功能（数据存在该页面的 `localStorage`）。地址后加 hash 可以载入演示数据或直达某个界面：

| hash | 效果 |
| --- | --- |
| `#demo` | 载入演示数据并进入首页 |
| `#demo-rec` | 打开记录面板 |
| `#demo-log` | 进入起飞记录 |
| `#demo-sites` | 进入起飞网址 |
| `#demo-skins` | 打开涂装 |
| `#demo-report` | 打开本周航迹 |
| `#demo-growth` / `#demo-gallery` | 鹿角成长 / 鹿相册 |
| `#demo-destinations` / `#demo-challenges` | 目的地收集 / 每周挑战 |
| `#demo-pass` / `#demo-calc` | 口令入口 / 计算器外壳 |
| `#demo-me` | 进入「我的」 |

## 隐私与免责声明

- 所有记录仅保存在设备本机（安卓原生版为 SharedPreferences，旧安卓 / Web 版为 WebView `localStorage`，鸿蒙端为 Preferences 本地存储）；两端仅申请联网权限（读取路线图标、应用内打开路线）与震动权限（安卓另申请可枚举桌面应用以选择跳转软件），不收集、不上传任何数据；卸载应用即清除全部数据（重要记录可在「我的 → 导出数据」留存一份 JSON；鸿蒙端已开启系统备份/恢复扩展）。
- 本项目是**娱乐向**的自留记录工具，不是医疗器械，也不构成任何医疗、心理或健康建议；记录结果不能作为任何诊断、评估或凭证。

## License

[MIT](LICENSE)
