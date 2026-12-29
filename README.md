# 鹿了吗 · Deerly

> 记录每一次「起飞」的离线小工具。**娱乐向，不作为任何医疗凭证或健康建议。**

「鹿了吗」是一个以本地记录为主的安卓 / 鸿蒙双端应用：点一下封面，记下这次「起飞」飞了多久、心情如何、在哪个网站起飞、写一句心得，然后生成一张登机牌。记录会自动汇总为本周航迹、路线排行与成就。

- **当前版本**：`v2.1.35`（versionCode 245），安卓与鸿蒙双端同版本号。
- **Android 版**（v2.0.0 起）：`deerly/android-native/`，Kotlin + Jetpack Compose 原生实现，数据存 SharedPreferences。
- **鸿蒙版**：`deerly/harmony/`，原生 ArkUI / ArkTS（Stage 模型），不套 WebView，界面与逻辑和安卓逐项对齐。
- 界面参考 Apple Music：纯黑 / 纸感双主题、专辑封面式主卡、跟随涂装的强调色、悬浮底栏；记录数据只存在本机，仅读取路线图标与打开路线时会联网。

<details>
<summary>界面截图（历史截图，界面以当前版本为准）</summary>

<p align="center">
  <img src="docs/screenshots/home.png" width="32%" alt="首页" />
  <img src="docs/screenshots/skins.png" width="32%" alt="涂装" />
  <img src="docs/screenshots/record.png" width="32%" alt="记录面板" />
</p>
<p align="center">
  <img src="docs/screenshots/log.png" width="32%" alt="起飞记录" />
  <img src="docs/screenshots/sites.png" width="32%" alt="起飞路线" />
  <img src="docs/screenshots/pass.png" width="32%" alt="登机牌" />
</p>

</details>

## 功能

- **起飞记录**：记录起飞时间（时 : 分滚轮）、心情（空虚 ↔ 尽兴五档滑条）、感想（不限字数，输入框随行数自适应高度）、标签（熬夜 / 解压 / 睡前 / 晨间 / 无聊 / 想念）、图片与选填路线。网页内快捷起飞只保留时间 / 感想 / 心情，时长按网页停留时长固定。
- **登机牌**：每次记录生成一张登机牌，可保存为图片 / 分享；起飞路线不会出现在登机牌或分享图里。
- **起飞路线**：记录网站、可填名称、自动读取网站图标、按次数排行，只存本机；记录页可快捷选择路线或跳转添加；列表左滑露出删除、再滑一次删除，右滑编辑；右上角回收站可恢复或「清空」——清空只是隐藏，之后可进「反贤者模式」手打忏悔语找回。每条路线可设「跳转软件」（安卓从已安装应用列表选择，鸿蒙填包名 / 标识或链接，另提供「系统选择」）：打开路线前先拉起该软件，返回应用后继续打开网站；路线行右侧飞机按钮可直接跳转该软件。没有可用浏览器时改用应用内页面打开；从路线返回时会问「鹿了没？」并显示停留时长，可一键打开预填该路线的记录页。
- **记录列表与日历**：日志页顶部是搜索与月度日历，有记录的日期点亮并按当天次数着色（1 次绿 / 2 次黄 / 3 次+ 红）；点某天弹出当天全部日志，再点一条翻出登机牌；搜索用于筛选日期。记录行与路线行手势一致（左滑删除、右滑编辑，编辑不重复发星尘）。
- **本周航迹（周报）**：并入日志页顶部，展示最近 7 天次数、最常起飞时段、心情分布与「约打败 XX% 同龄人」娱乐估算及参考依据。
- **涂装与显示模式**：苔藓号 / 极光号 / 汤圆号 / 霓虹号四套配色，用记录攒下的星尘兑换；右上角「显示模式」可选 白天 / 黑夜 / 跟随系统（各自一套日间与夜间配色）。
- **口令外壳**：一个能当计算器用的入口，输入正确口令后按 `=` 解锁；也可切到 4 位口令圆点输入页。
- **首页**：每次进入应用固定回到首页；主封面、起飞天数 / 星尘 / 本周起飞统计卡，以及记录衍生的四个瓷砖入口：鹿角成长（11 阶称号，按累计起飞天数升级）、鹿相册、目的地收集、每周挑战。瓷砖横滑区左右各留 18dp 并裁剪到该竖线（静止时两侧与其他区块竖向平行；按压缩放时左右外溢被裁掉，上下各留 6dp 不被裁切）。
- **成就**：42 项记录向成就，自动按记录数据解锁，显示图标、名称、条件与进度；入口在首页底部「查看成就」（显示已完成 / 总数），达成时顶部弹出横幅并伴随三连震。
- **我的**：昵称、年龄、性别（男 / 女 / 武装直升机 / 沃尔玛购物袋 四选一）、头像（默认 + 鹿等级 Lv.1–Lv.11 预设，或从相册选一张自己的图）、解锁口令、涂装、计算器外壳与提示音开关、隐私与数据管理。
- **数据备份与恢复**（v2.0.3）：每次保存后自动写 `deerly_auto_backup.json` 并滚动保留上一份；「我的 → 数据管理」可导出完整 JSON 到系统文件选择器、从文件恢复或一键恢复最近自动备份，导入前确认、失败回滚；安卓用 SAF，鸿蒙用 `DocumentViewPicker`。
- **鸿蒙桌面小组件**（v2.0.3）：2×2「记一笔」卡片，点击直接打开记录面板（冷启动解锁后与热启动均生效）。安卓端不做小组件。
- **频率参考**：登机牌结果页显示最近 7 天次数与年龄参考（低于 / 接近 / 高于 / 远高于），可查「参考依据」；不显示「打败同龄人百分比」（该娱乐估算仅在周报中保留）。

## 下载最新版

`dist/` 只保留当前最新版安装包，旧版本不再附带安装包，需要旧版可按对应 git tag 检出源码自行构建。

| 平台 | 安装包 | 说明 |
| --- | --- | --- |
| Android | [deerly-v2.1.35.apk](dist/deerly-v2.1.35.apk) | 已签名 release，可直接安装 / 覆盖升级（versionCode 245）<br>MD5 `df6a1549286f184cd9cb8fc4a3296eef` |
| HarmonyOS | [deerly-harmony-v2.1.35-unsigned.hap](dist/deerly-harmony-v2.1.35-unsigned.hap) | 未签名 release（versionCode 245），需用 DevEco Studio 自动签名后安装，步骤见下文「构建鸿蒙 HAP」<br>MD5 `a384462265165e20e100837e5e7ede50` |

## 版本记录（按最终生效版本整理）

每个版本对应一个 git tag；逐条开发记录与验证细节见 [CHANGELOG.md](CHANGELOG.md)。下表只记**实际生效**的版本：某个 bug 在 A 版号称修好但没修透、B 版才真正解决的，只记在 B 版；被后续版本推翻的方案不再作为该版本的成果列出。曾出现过的反复见下方「修复脉络」。

| 版本 | 实际生效的变化 |
| --- | --- |
| `v2.1.35` | **资料卡与输入体系更新（双端）**：性别改四选一（男 / 女 / 武装直升机 / 沃尔玛购物袋）；头像可换（默认 + Lv.1–Lv.11 鹿等级预设 + 相册选图），首页右上角与「我的」资料卡统一显示；所有输入框统一为 `DeerInput`（高度随行数自适应，感想去掉 120 字上限）；编辑 / 新增起飞路线半窗固定标题、删说明小字、保留跳转软件；首页瓷砖横滑区左右 18dp 裁剪对齐（按压外溢左右可裁、上下不裁，`bounce = false` 无松手过冲）；全部半窗内容高度变化动画 + 回收站 / 反贤者模式衔接动画；编辑路线表头底部间距补到 18dp、鸿蒙「系统选择」文案精简 |
| `v2.1.34` | **安卓动画流畅度最终优化**：30 余处动画改为绘制阶段读取（`graphicsLayer` / `drawBehind`），按压按下改为 70ms `EaseOut` 缓出；切页去掉 `Crossfade`；滑条进度改绘制不重排。`dumpsys gfxinfo`：legacy 丢帧 24.8% → 3.2%，99 分位 38ms → 30ms。**安卓按压反馈至此定型**（根因修复在 v2.1.33） |
| `v2.1.33` | **安卓短按无按压反馈的根因修复**：可滚动容器里的 `clickable` 会延迟约 100ms 才发 `PressInteraction`，短按来不及触发；新增 `pressClickable`（`detectTapGestures`）按下瞬间上报，全部按钮统一（含口令 / 计算器键、FAB、列表行） |
| `v2.1.30` | 安卓 Dock 滑块按住拖动跟手（悬停高亮预览、松手弹簧吸附）；涂装页「显示模式」滑条三档对齐修复 |
| `v2.1.29` | 安卓口令 / 计算器键盘阴影改 Skia 手绘，修复九边形暗块 |
| `v2.1.28` | 安卓 Dock 选中态改共享滑块（弹簧过冲）；双端派生统计缓存优化 |
| `v2.1.27` | 安卓启动闪退修复（引导 / 锁屏鹿标换 PNG）；记录半窗保存按钮归位 |
| `v2.1.25` | 半窗表头底与正文间距 18dp 统一；**鸿蒙半窗改「浮层表头 + 等高占位」**，修复内容超高时底部被截断无法滚动（v2.1.23 方案在鸿蒙未生效） |
| `v2.1.24` | 安卓图片内存缓存、日志 / 路线 / 首页派生数据缓存；半窗衔接高度过渡统一曲线；鸿蒙成就列表缓存 |
| `v2.1.23` | 全部半窗「固定表头 + 独立滚动区」；新增半窗衔接动画 `SheetSwap` / `sheetSwapTransition`（鸿蒙滚动问题见 v2.1.25，回收站 / 反贤者衔接与高度动画在 v2.1.35 才补齐） |
| `v2.1.21` | 全应用按压反馈统一（轻微放大 + 弹簧回弹）；显示模式三档并持久化；`PickSlider` 档位滑条；鸿蒙半窗转场常驻容器 + `TransitionEffect` |
| `v2.1.20` | 半窗仅在内容超高时才可滚动 |
| `v2.1.19` | 记录半窗口高度自适应；滑条阻尼 + 弹簧吸附、滑钮放大 |
| `v2.1.17` | 双端 + Web 统一弹层滑动曲率 `cubic-bezier(0.32, 0.72, 0, 1)`（进 360ms / 出 240ms）；成就三连重震；成长等级总览大图 |
| `v2.1.16` | 功能图标按 SF Symbols 风格重绘（双端资源同步） |
| `v2.1.13` | 图标适配全部涂装与昼夜（透明底着色、11 张等级鹿头日夜两版） |
| `v2.1.11` | 网页内快捷起飞：记录完整网址、固定时长只读、退出网页不再追问「鹿了没」；日志与登机牌展示网址 |
| `v2.1.10` | 半窗切换 / 添加路线 / 网页层进场动画补齐（`swapOv` 等） |
| `v2.1.8` | 键盘弹出时 Dock 不再上移（双端）；配色重设计 |
| `v2.1.7` | **鸿蒙 Dock 因保存数据闪动修复**（`barFloatingStyle` 与 `rev` 解耦） |
| `v2.1.6` | **鸿蒙 Dock 还原 v2.0.0 液态玻璃悬浮栏**（v2.1.4 的纯色方案被撤回）；修复白天底部黑带 |
| `v2.1.3` | 双端日夜主题显示修复：开关配色、白天冷启动读档同步、鸿蒙全主题令牌随 `rev` 刷新 |
| `v2.1.2` | 安卓白天模式 Dock / 水印 / 统计卡配色、全局衬线字体、鹿角成长图标重绘 |
| `v2.1.1` | 鸿蒙日夜开关点不动修复；白天模式整套重写（四套日间调色板与全部页面适配）；成长半窗精简 |
| `v2.1.0` | 鹿角成长 11 阶称号系统、成就扩充到 42 项、成就达成横幅；首页鹿角徽章随等级长角枝 |
| `v2.0.9` | 白天 / 黑夜模式（初版） |
| `v2.0.8` | 鸿蒙「我的」页开关点不动修复（`@Builder` 传值改 `@Prop` 子组件） |
| `v2.0.7` | 画布铺满状态栏；数据管理收进二级半窗；涂装背景重置修复；四套涂装重新配色；左右滑二次确认统一 |
| `v2.0.6` | 安卓半窗沉浸导航栏适配；主内容延伸到悬浮 Dock 下方 |
| `v2.0.4` | 网页内快捷起飞改半窗叠在网页上；左滑删除二次滑动修复；日历次数色块 1 绿 / 2 黄 / 3+ 红 |
| `v2.0.3` | **数据备份 / 恢复闭环**（自动备份、导出 / 导入 / 恢复，失败回滚）；**鸿蒙桌面小组件** |
| `v2.0.2` | 保存接口返回真实落盘结果、失败回滚；路线改址自动恢复；跳转 VPN / 软件期间不重复验口令 |
| `v2.0.1` | **移除生物识别解锁**（双端，仅首版实验性存在）；应用内网页飞机改为预填记录半窗；安卓选应用搜索、鸿蒙「系统选择」与 scheme 链接 |
| `v2.0.0` | **安卓端原生重写**（Kotlin + Jetpack Compose，以鸿蒙版为模板逐项移植，数据改存 SharedPreferences） |
| `v1.0.x` | WebView 时代（安卓 WebView 壳 + 鸿蒙原生）：从 1.0.0 到 1.0.40，完成界面框架、涂装 / 昼夜、日历 / 周报、路线与回收站 / 反贤者模式、图片与登机牌、鸿蒙原生重写（1.0.8）与 HDS 悬浮 Dock 等；最终版本为 v1.0.40 |

### 修复脉络（曾反复 / 被替代的条目）

以下问题曾在多个版本里反复「修复」，README 与 CHANGELOG 的旧条目已按时间线整理，以最后一次生效的版本为准：

| 问题 | 经过 | 最终生效 |
| --- | --- | --- |
| 安卓短按 / 点按看不到按键反馈 | v2.1.31 改 `pressScale` 松手弹起、v2.1.32 改 `snapTo` 瞬间到位与 35ms 变色，均只是缓解；v2.1.33 才定位到滚动容器 `clickable` 延迟 100ms 的根因并改 `pressClickable`；v2.1.34 再把按下手感定为 70ms 缓出并消除动画重组掉帧 | **v2.1.33 + v2.1.34** |
| 鸿蒙 Dock 白天变黑 / 丢失玻璃质感 / 闪动 / 底部黑带 | v2.1.4 改纯色胶囊导致丢失 HDS 质感；v2.1.6 还原 v2.0.0 的 HDS 自适应材质并修白天黑带；v2.1.7 才修掉保存数据时 Dock 闪动（`barFloatingStyle` 误依赖 `rev`） | **v2.1.6 + v2.1.7** |
| 鸿蒙关闭口令后冷启动 / 返回前台白屏 | v2.1.12 修了冷启动路径；v2.1.15 发现 `onPageHide` 无条件重置 `mainIn` 的双端同源分支（后台返回、外部软件返回、登机牌半窗）并一起修掉 | **v2.1.15** |
| 半窗固定表头 / 衔接动画 | v2.1.23 双端引入固定表头与 `SheetSwap`，但鸿蒙 `flexShrink` 方案导致内容超高时底部截断，v2.1.25 改浮层表头 + 等高占位修复；回收站 ↔ 反贤者模式切换与半窗高度变化动画在 v2.1.35 才补齐，编辑路线表头在 v2.1.35 修订中补了 18dp 底距 | **v2.1.25 + v2.1.35** |
| 记录半窗字段反复 | v2.1.18 简化掉时间 / 图片 / 标签 / 路线；v2.1.22 恢复标签 / 路线 / 图片；v2.1.26 把图片移到一行；v2.1.11 起网页快捷起飞保持精简（无标签 / 图片 / 路线输入） | **v2.1.22 + v2.1.26** |
| 生物识别解锁 | v1.0.40 双端新增；v2.0.1 因安卓仅首次可用、鸿蒙无法调起而整体移除（含「我的」页开关与权限） | **已移除** |
| 鸿蒙 `@Builder` 按值传参导致开关点不动 | v2.0.8 修「我的」页两个开关；v2.1.1 同类问题又出现在涂装页日夜开关，改 `@Prop` 子组件后解决 | **v2.0.8 + v2.1.1** |
| 口令圆点错位 / 拉伸 | v1.0.9 设置口令页、v1.0.15 图标与圆点、v1.0.16 拉伸错位、v1.0.21 错位、v1.0.26 靠左错位、v1.0.28 体系对齐 —— 历经多次，以 v1.0.28 统一后的版本为准 | **v1.0.28** |
| 周报 / 登机牌「打败同龄人」 | v1.0.24 周报改为「约打败同龄人」估算；v1.0.25 登机牌恢复最近 7 天频率参考与「参考依据」，周报保留娱乐估算 | **v1.0.25（登机牌）** |

## 项目结构

```
deerly/                     # 仓库根目录
├── README.md / CHANGELOG.md
├── dist/                   # 只保留最新版：安卓已签名 APK + 鸿蒙未签名 HAP
├── docs/screenshots/       # 界面截图
└── deerly/
    ├── android-native/     # 安卓原生应用（Kotlin + Jetpack Compose）
    │   ├── app/build.gradle.kts # 包名 com.deerly.app，versionCode 245 / 2.1.35
    │   └── app/src/main/java/com/deerly/app/
    │       ├── data/        # Data.kt（模型 / 常量 / 统计 / 序列化）、DeerStore.kt（本地持久化）
    │       ├── platform/    # 震动 / 提示音 / 剪贴板 / 图片 / 应用跳转 / favicon
    │       ├── ui/components/ # Sheet.kt（半窗容器 / SheetSwap）、Widgets.kt（DeerInput / DeerAvatar 等）、Dock.kt、Motion.kt
    │       ├── ui/screens/  # 引导 / 锁屏 / 四页签 / 应用内网页 / MainStage 状态机
    │       └── ui/sheets/   # 记录、登机牌、日志、路线、涂装、成就、ProfileSheets（性别 / 头像）等全部弹层
    ├── harmony/            # 鸿蒙原生应用（Stage 模型，ArkUI / ArkTS）
    │   ├── AppScope/       # 包名 com.humour.deerly、版本号、应用图标
    │   └── entry/src/main/
    │       ├── ets/common/Data.ets  # 数据模型、持久化、文案、主题令牌、统计算法
    │       ├── ets/pages/Index.ets  # 状态机：引导 / 口令锁 / 四页签 / 弹层 / 返回键
    │       ├── ets/view/            # HomeView / LogView / SitesView / MeView / Bits（DeerInput / DeerAvatar 等）/ 各弹层
    │       ├── ets/widget/          # 桌面 2×2 小组件（RecordFormAbility）
    │       └── resources/rawfile/   # ding.wav / star.wav 提示音
    ├── web/                # 旧 Web 版前端（仅浏览器预览，不再随版本更新）
    ├── android/            # 旧安卓 WebView 壳（仅保留作历史参考，不再随版本更新）
    ├── make-icons.py       # 生成安卓各密度图标与鸿蒙分层图标
    ├── make-sounds.py      # 生成提示音
    ├── build-native.sh     # 安卓原生版一键构建（Gradle 8.10.2，默认 assembleDebug）
    ├── build-hap.sh        # 鸿蒙一键打包（调用 DevEco Studio 自带 hvigorw）
    └── build-apk.sh / sync-web.sh  # 旧 WebView 版构建 / 同步（历史保留）
```

### 双端同步约定

- 安卓原生与鸿蒙原生是两份独立原生实现，功能改动需要两边同时改：`android-native/.../data/Data.kt` ↔ `harmony/.../common/Data.ets`，`ui/screens/` ↔ `view/`，`ui/sheets/` ↔ `view/`，`MainStage.kt` ↔ `pages/Index.ets`。
- 通用组件双端同名：`DeerInput`（所有输入框，自适应高度）、`DeerAvatar`（头像）、`SheetPanel` / `SheetSwap`（半窗容器与衔接动画）、`pressScale` / `pressClickable`（按压反馈）。
- 版本号：安卓在 `android-native/app/build.gradle.kts`（`versionCode` / `versionName`）与 `data/Data.kt` 的 `APP_VERSION`；鸿蒙在 `harmony/AppScope/app.json5`、`build-hap.sh` 的 `VERSION_NAME` 与 `common/Data.ets` 的 `APP_VERSION`。
- 旧 `web/` 与 `android/` 已停止更新，`sync-web.sh` / `build-apk.sh` 仅作历史保留；浏览器预览里的功能不代表当前 App。

## 构建 APK

环境要求：Android SDK（`build-tools;34.0.0` 与 `platforms;android-34`）、JDK 17 及以上、Python 3、Git Bash / bash。

```bash
# 原生版（Gradle 8.10.2 与 Android SDK 缺失时会自动放到 .build/ 下）
bash deerly/build-native.sh                  # 默认 assembleDebug
bash deerly/build-native.sh testDebugUnitTest # JVM 单测（15 项）
bash deerly/build-native.sh assembleRelease   # 已签名 release APK
# 产物：deerly/android-native/app/build/outputs/apk/release/app-release.apk
#       发布时复制到 dist/deerly-v2.1.35.apk（versionName 2.1.35 / versionCode 245），并清理旧版安装包
```

- 仓库**不包含**签名密钥（`*.keystore` 已被忽略）。`app/build.gradle.kts` 的 release 签名指向 `deerly/deerly.keystore`；本地没有该密钥时 `assembleRelease` 产出未签名包，`dist/` 中的安装包由维护者签名后提供。
- 可选环境变量：`ANDROID_SDK`、`JAVA_HOME`、`BUILD_TOOLS`、`VERSION_CODE`、`VERSION_NAME`。
- `build-native.sh` / `build-apk.sh` 已兼容 Windows 路径（Git Bash 下验证通过）。

## 构建鸿蒙 HAP（HarmonyOS）

环境要求：DevEco Studio（默认 `D:/DevEco Studio`，可用 `DEVECO_HOME` 覆盖；工程按 compatible 6.1.1(24)、target 26.0.0 配置）。

```bash
bash deerly/build-hap.sh
# 等价命令（在 deerly/harmony 下）：
#   hvigorw assembleHap --mode module -p product=default -p buildMode=release --no-daemon
```

- 仓库**不包含**鸿蒙签名材料，`harmony/build-profile.json5` 的 `signingConfigs` 为空，直接构建得到**未签名 HAP**（`deerly-harmony-v2.1.35-unsigned.hap`，只用于确认能编译通过，不能直接安装）。
- 要装到真机 / 模拟器：用 DevEco Studio 打开 `deerly/harmony`，登录华为账号后进入 **File → Project Structure → Signing Configs**，勾选 **Automatically generate signature**；之后重新运行 `bash deerly/build-hap.sh` 会产出已签名 HAP 并复制到 `dist/deerly-harmony-v2.1.35.hap`，或在 DevEco 里直接点 Run。
- 申请权限：`ohos.permission.VIBRATE`、`ohos.permission.INTERNET`（仅读路线图标与应用内打开路线用）。`compatibleSdkVersion` 为 `6.1.1(24)`（HarmonyOS 5 及以上）。

## 浏览器预览（旧 Web 版，仅调试参考）

直接用浏览器打开 `deerly/web/index.html` 可使用早期版本的全部功能（数据存在该页面 `localStorage`，不代表当前 App 的界面与功能）。地址后可加 hash：

| hash | 效果 |
| --- | --- |
| `#demo` | 载入演示数据并进入首页 |
| `#demo-rec` | 打开记录面板 |
| `#demo-log` / `#demo-sites` | 起飞记录 / 起飞路线 |
| `#demo-skins` / `#demo-report` | 涂装 / 本周航迹 |
| `#demo-growth` / `#demo-gallery` | 鹿角成长 / 鹿相册 |
| `#demo-destinations` / `#demo-challenges` | 目的地收集 / 每周挑战 |
| `#demo-pass` / `#demo-calc` / `#demo-me` | 口令入口 / 计算器外壳 / 我的 |

## 隐私与免责声明

- 所有记录仅保存在设备本机（安卓原生版 SharedPreferences，鸿蒙 Preferences 本地存储），不上传、无账号。权限：安卓申请 `VIBRATE`、`INTERNET` 与仅 Android 9 及以下保存登机牌用的 `WRITE_EXTERNAL_STORAGE`（`maxSdkVersion=28`），并通过系统 `<queries>` 查询桌面应用以选择「跳转软件」；鸿蒙仅申请 `VIBRATE` 与 `INTERNET`。卸载应用即清除全部数据，重要记录请在「我的 → 数据管理」导出 JSON；鸿蒙端已开启系统备份 / 恢复扩展。
- 本项目是**娱乐向**的自留记录工具，不是医疗器械，也不构成任何医疗、心理或健康建议；记录结果不能作为任何诊断、评估或凭证。

## License

[MIT](LICENSE)
