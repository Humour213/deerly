# 更新日志

本项目遵循 [语义化版本](https://semver.org/lang/zh-CN/)；每个版本在仓库中对应同名 git tag，主要变化汇总在本文件。自 1.0.7 起安卓与鸿蒙双端共用同一版本号；`dist/` 只保留最新版安装包（安卓已签名 APK + 鸿蒙未签名 HAP），旧版本只保留更新公告，不再附带安装包；鸿蒙 HAP 需开发者用 DevEco Studio 签名后安装，构建方式见 README。

> **阅读说明**：版本按从新到旧排列，保留当时写下的原始记录，方便追溯。标有 **⚠️ 后续修订 / 未彻底修复 / 已被取代** 的条目，表示该版本宣称的修复当时并未真正解决或后来被推翻，请以注记指向的版本为准（例如安卓按压反馈最终由 v2.1.33 根因修复 + v2.1.34 定型，鸿蒙 Dock 最终由 v2.1.6 还原 + v2.1.7 修闪动）。README 的「版本记录（按最终生效版本整理）」与「修复脉络」已按同一口径归并，不再把同一个问题记在多个版本名下。

## [2.1.35] - 2026-12-29

### 资料卡：性别四选一 + 头像可换（双端）

- 性别：原自由文本改为固定单选 `男 / 女 / 武装直升机 / 沃尔玛购物袋`（`GENDER_OPTIONS`）。「我的」页点资料卡性别行打开「性别」半窗（`GenderSheet`，kicker `GENDER`），选项行选中态有强调色底与 ✓ 圆点，点选即保存并 toast「已更新性别」；`Profile.normalize()` 会把不在选项里的旧性别清空。
- 头像：`Profile` 新增 `avatar: String = ""`（`""` 昵称首字渐变 / `"lv01".."lv11"` 内置鹿等级头像 / 其余为本地图片路径），新增 `AVATAR_PRESET_COUNT = 11`、`avatarPresetId(level)`、`avatarLevel(avatar)`、`isLocalAvatar(avatar)`；`normalize()` 对非法值（非预设且不含 `/imgs/`）清空。
- 「我的」页点资料卡头像打开「头像」半窗（`AvatarSheet`，kicker `AVATAR`）：默认 + `Lv.1`–`Lv.11` 共 12 个预设（每行 4 格，选中带强调色描边），底部「从相册选择图片」— 安卓 `PickVisualMedia` → `Imgs.importUri`，鸿蒙 `PhotoViewPicker` + `fs.copyFileSync` 复制到 `filesDir/imgs/`；更换成功后清理旧本地头像文件，失败则回滚并删除新导入文件；当前非默认时显示「恢复默认头像」。
- 统一头像组件：安卓 `DeerAvatar(name, avatar, sz, fs, modifier)`、鸿蒙 `DeerAvatar({ name, avatar, sz, fs })`，首页右上角小圆头像（38）与「我的」资料卡头像（58）都用它显示所选头像。

### 输入框统一自适应（双端同一接口）

- 安卓 `Widgets.kt` 的 `DeerInput` 与鸿蒙 `Bits.ets` 的 `DeerInput`（基于 `TextArea`）作为唯一输入框组件，所有输入框（记录半窗感想 / 路线快捷填网址、文本输入半窗、添加 / 编辑路线名称 / 网址 / 包名 / 显示名称、回收站搜索、引导页昵称）全部换成它。
- 行为：`boxH` / `minH` 改为最小高度，随输入行数自动增高（单行输入 `singleLine` / `numeric` 去换行，可在高度内垂直居中）；`maxLen = 0` 表示不限长度；安卓新增 `focusRequester` / `onDone`（`ImeAction.Done`），鸿蒙新增 `padL` / `lineHeight` / `inputId` / `autoKeyboard` / `showBorder` / `idleBorder` / `onFocusChange`。
- 记录半窗「感想」去掉 120 字上限（`note.trim().take(120)` → `note.trim()`），高度自适应。

### 首页瓷砖横滑区对齐与按压缩放（双端）

- 首页瓷砖横滑区：左右各留 18dp 页边距并裁剪到这两条竖线（与标题 / 卡片 / 成就行同一条页边距竖线，静止时两侧平行；横向滚动时两端也裁在 18dp 线内）。按压缩放（1.05 倍）时左右外溢的几 dp 会被 18dp 线裁掉，作为可接受取舍；上下各留 6dp 内边距，196dp 画布内放大不被裁切。
- 演进说明：中途试过「按住时取消裁剪 / 只放开被按住那块所贴侧 / 按 `drawWithContent` 动态 `clipRect` / 鸿蒙按 `gutLv/gutRv` 改裁剪容器宽度与 margin」等方案，安卓「按住被横向滚动取消时松手过冲超画布」已由 `bounce = false` 修掉，但鸿蒙端静止时右侧仍会与其它区块不平行、按压时安全距也会消失。最终按「只要上下不被裁切、左右裁剪可接受」回退为双端最简单的 18dp 裁剪实现：安卓 `Box(Modifier.fillMaxWidth().padding(horizontal = 18.dp).clipToBounds())` + `Row(Modifier.fillMaxWidth().height(196.dp).horizontalScroll(scroll).padding(top = 6.dp, bottom = 6.dp), Arrangement.spacedBy(14.dp))`，`TileBox` 去掉 `onPress` 回调与相关状态；鸿蒙删除 `gutLv / gutRv / tileScroller / tileIdx / tileScreenX`，`TILE_ROW_W = 4×TILE_W+3×TILE_GAP`，裁剪区为 `Column { Scroll { Row }.width('100%').height(196).padding({top:6,bottom:6}) }.width('100%').padding({left:18,right:18}).clip(true)`，`touchTile` 只维护 `downKey`。
- 瓷砖按压 `pressScale(pressed, bounce = false)`：去掉松手 1.095 的过冲（按住后被横向 / 纵向滚动取消时也会触发过冲，缩放超过 1.05 会顶出 196dp 画布），最大只到按下尺寸 1.05，与点按放大一致、不再超出画布。

### 半窗衔接与高度过渡动画

- 安卓：`SheetPanel` 增加 `.animateContentSize(animationSpec = sheetInSpec())`，任何半窗内容增删（回收站删 / 恢复 / 清空、列表增删项等）高度变化都平滑过渡；`TrashSheet` 整体包进 `SheetSwap(targetState = sage)`，回收站 ↔ 反贤者模式切换走与其它半窗一致的衔接动画。
- 鸿蒙：`TrashSheet` 的 `clearAndHide` / `restoreOne` / `openSage` 用 `animateTo(SHEET_IN_MS, slideCurve())` 包裹状态变更（高度变化平滑），「再想想」用 `SHEET_OUT_MS` 动画退回；表头与底部视图按 `sage` 切换并挂 `sheetSwapTransition()`。

### 编辑 / 添加起飞路线半窗

- 标题「编辑起飞路线 / 添加起飞路线」移入固定表头，与 × 一起不随内容滚动；删除标题下说明与「跳转软件」下方的小字说明；保留「跳转软件」设置与应用胶囊；网址输入框随长网址自动换行增高，外层行 `heightIn(min = 46dp)` 跟随变高。
- 修订：固定表头底部统一留 18dp（与 `SheetPanel` 表头 `padding bottom 18dp`、鸿蒙 `GenderSheet` / `AvatarSheet` 表头一致），修复标题到第一个输入框之间空隙过小；鸿蒙跳转软件里「系统选择（可选中卓易通里的 VPN）」文案精简为「系统选择」。

### 验证

- 版本 2.1.35 / 245；安卓 `testDebugUnitTest`（15 项）+ `assembleRelease` 通过；鸿蒙 `build-hap.sh` 通过。
- MuMu 模拟器实测：性别半窗四选项与保存、头像半窗选 Lv.5 后首页右上角与「我的」资料卡同步变为鹿头、感想把框撑到 4 行且无字数上限、添加路线半窗固定标题与长网址换行增高、删除路线进回收站 → 回收站展示 `example.com` → 恢复后列表与高度平滑变化 → 清空后出现「反贤者模式」并正常切换衔接动画。

## [2.1.34] - 2026-12-28

### 安卓动画流畅度优化（对齐鸿蒙的声明式动画手感）

- 现象：安卓端点按按钮、开关半窗、切页、拖 Dock / 涂装滑条时感觉「有点卡卡的」，帧率不平顺；鸿蒙端同一套参数却更顺。
- 原因一（主因）：动画状态在**组合阶段**被读取。`pressScale` 返回 `Float`、大量地方用 `by animateFloatAsState` 解包，随后 `graphicsLayer { scaleX = scale }` 闭包捕获的是组合期读到的值 —— 每次动画帧都会触发整块组件（按钮 / 卡片 / 整页锁屏）重组，动画越长重组越多，掉帧就出现了。
- 原因二：`MainStage` 用 `Crossfade(tween(220))` 切页，切换期间新旧两页同时组合、测量、绘制，首页 / 日志页结构重，切页首帧偏慢；鸿蒙版是 `HdsTabs` 直接 `changeIndex` 切页。
- 原因三：`PickSlider` 进度条用 `width(trackPx * posF)`，拖动与松手回弹每帧重新布局；`SwipeCard` / 路线 `SiteRow` 在组合期读 `dragX ?: x.value`，拖动与回弹每帧重组整行；`pressScale` 按下用 `snapTo` 硬跳，观感上像「一顿」。
- 修复：
  - `pressScale` 改为返回 `State<Float>`（`Animatable.asState()`），按下由 `snapTo` 改为 70ms `EaseOut` 缓出放大（前段快，60ms 短按仍可见连续放大，松手弹起逻辑保持不变）；`pressTint` 改为返回 `State<Color>`，新增 `Modifier.pressTintBg(color, radius)` 在 `drawBehind` 中读取绘制。
  - 全部 35 处 `pressScale` 调用点（首页大卡 / 瓷砖 / 查看成就、口令与计算器键、GhostBtn / AmberBtn / Chip / SheetHead、路线页 FAB / 回收站 / 应用胶囊 / 行按钮、日历格与翻月钮、日志卡片删除钮 / 本周航迹卡、记录 / 结果 / 报告 / 涂装 / 数据 / 隐私 / 回收站 / 添加路线 / 收集半窗按钮、网页层关闭 / 快记 / 重试）与 3 处 `pressTint`（日志卡片、我的页信息行、路线行）改为在 `graphicsLayer` / `drawBehind` 中读 `.value`；`Dock`（拖动放大、选中缩放）、`SwipeCard` / `SiteRow`（armed 放大与按压放大）、`LockScreen`（解锁淡出）、`PickSlider`（滑钮放大）、`AchBanner` / `ToastLayer`（淡入滑出）、`HomeScreen` 成就行 / `SitesScreen` 应用胶囊底色等 `animateFloatAsState` / `animateColorAsState` 全部改为持有 `State` 并在绘制阶段读取。
  - `SwipeCard` 的复位遮罩、`AchBanner` / `ToastLayer` 的挂载条件改用 `derivedStateOf` 把逐帧数值收敛成布尔翻转，避免每帧重组。
  - `PickSlider` 进度条改为固定宽度轨道 + `drawBehind` 按 `posF` 画圆角填充，顶部文字胶囊与滑钮位置在 `offset {}` 中读取，拖动与回弹不再重新布局 / 重组（仅跨档位换文字时重组）。
  - `MainStage` 去掉 `Crossfade`，与鸿蒙 `HdsTabs` 一样直接按 `tab` 组合当前页；切页动感由 Dock 滑块的弹簧滑动承担。
- 双端动画函数对照：曲线与时长本来就一致 —— `Motion.kt` 的 `SheetSlideCurve(0.32, 0.72, 0, 1)` = 鸿蒙 `slideCurve()`，`SHEET_IN_MS 360` / `SHEET_OUT_MS 240` 双端同值，半窗位移 36dp、网页层 30dp、成就横幅 -150dp、Toast 14dp 也一致；差异在机制与个别参数：鸿蒙是声明式 `.scale(pressScale(down)).animation({ curve: pressCurve() })` + `onTouch` 直接切布尔（`pressCurve = springMotion(0.3, 0.42)`，按下缩放 1.035 / 1.065），安卓是命令式 `Animatable` + `pressClickable` 交互源 + `graphicsLayer`（按下 1.05 / 1.08、松手峰值 1.095 / 1.15、`spring(0.42, 430)` 回落）。本次保留安卓已验证的按压手感参数，只把读取时机与切页方式改成等效于鸿蒙声明式动画的低开销路径。

### 验证

- 版本 2.1.34 / 244；安卓 `testDebugUnitTest`（15 项）与 `assembleRelease` 通过；鸿蒙仅升版本号并重新构建 HAP。
- MuMu 模拟器同一套操作脚本（打开 / 关闭记录半窗、Dock 点按切四页、Dock 按住拖动切页）对比 `dumpsys gfxinfo`：优化前 Total 464 / Janky 7（1.51%）/ legacy janky 115（24.78%）/ 50th 17ms / 99th 38ms；优化后 Total 474 / Janky 4（0.84%）/ legacy janky 15（3.16%）/ 50th 16ms / 99th 30ms / Missed Vsync 0。
- 录屏逐帧验证 60ms 短按首页大卡：按下后第 3–5 帧卡片连续放大（70ms 缓出，不再一闪到位），半窗进场约 20 帧（≈360ms，60fps）滑入停稳；保存记录后半窗衔接 `SheetSwap` 正常生成登机牌；日志卡片左滑一次露出删除、二次滑出确认框；记录半窗滑条拖动到「尽兴」、文字胶囊与进度条跟随正常；我的页信息行按压打开输入半窗、Dock 切页与拖动、路线页均回归正常。

## [2.1.33] - 2026-12-28

> **⚠️ 后续修订**：本条「保留 `pressScale` 按下 `snapTo` 瞬间到位」在 v2.1.34 被 70ms `EaseOut` 缓出取代（并改为绘制阶段读取消除掉帧）；按压反馈最终以 v2.1.33 的 `pressClickable` 根因修复 + v2.1.34 的最终手感为准。

### 安卓短按（点按）无按压反馈的根因修复

- 现象：除路线页右下角 ＋ 外，其它按钮短按点下去看不到按键被按下 / 弹起，直接打开半窗或切页；长按才看得到放大。
- 根因：Compose `clickable` 在**可滚动容器**（首页、日志、我的、以及带滚动的半窗内容）里会通过 `AbstractClickableNode.delayPressInteraction()` 把 `PressInteraction` 延迟 `getTapIndicationDelay()`（约 100ms）才发出，用于和滚动区分；而短按通常只有 60–90ms，于是 `collectIsPressedAsState()` 根本没变 true，`pressScale` / `pressTint` 完全没启动，松手后 `onClick` 立即执行直接打开。路线页右下角 ＋ 不在滚动容器里，Press 立即发出，所以只有它是正常的。
- 修复：新增 `Modifier.pressClickable`，用 `detectTapGestures(onPress = ...)` 在手指按下瞬间直接向 `MutableInteractionSource` 发送 `PressInteraction.Press`，抬手发 `Release`，被滚动 / 拖动取消发 `Cancel`；`onTap` 负责点击回调，`semantics` 补上 `role` / `onClick` 无障碍语义。所有带按压反馈的按钮（含口令 / 计算器键、路线 FAB、各半窗与列表行）统一改用它；撤销 v2.1.32–33 里额外加的 120ms 延迟与 Dock 切页延迟，点击回调即时执行，整体表现与鸿蒙 `onTouch(Down/Up)` + 路线页 ＋ 一致。
- 保留：`pressScale` 的按下 `snapTo` 瞬间到位 + 松手 60ms 弹到峰值、停留 90ms 再欠阻尼回落；`pressTint` 按下 35ms 变深、松手保留 110ms 再 180ms 淡出。遮罩、应用选择列表项、外部链接、滑动卡片复位层等无按压反馈的点击仍用 `clickable`。

### 验证

- 版本号保持 2.1.33 / 243（按用户要求修复确认前不升版本）；安卓 `testDebugUnitTest`（15 项）与 `assembleRelease` 通过。
- MuMu 模拟器正常速度 60fps 录屏逐帧验证（60ms 短按首页「记录起飞」大卡）：按下当帧（第 3–5 帧）卡片外框即由 666px 放大到 699px（1.05 倍），松手后 711 → 718px 弹起，随后「记录起飞」半窗才淡入，确认先看到按压反馈再打开；路线页左滑删除、Dock 切页、日志翻月、我的页昵称行变色后打开输入半窗、半窗保存 / 关闭、首页滚动均回归正常。

## [2.1.32] - 2026-12-28

> **⚠️ 未彻底修复**：`snapTo` 瞬间到位只是绕过「弹簧过慢」的表象；真正根因（可滚动容器内 `clickable` 延迟约 100ms 才上报 `PressInteraction`）在 v2.1.33 定位并修复，`snapTo` 也在 v2.1.34 改为 70ms `EaseOut`。按压反馈以 v2.1.33 + v2.1.34 为准。

### 安卓短按（点按）按键反馈修复

- 现象：快速点按按钮时看不到按键本身被按下 / 弹起，只有长按才能看到放大，短按直接进入下一步（打开半窗 / 切页）。
- 原因：`pressScale` 按下阶段用弹簧动画从 1 缓慢放大，短按只持续 1–2 帧，缩放来不及产生可见变化，随后 `onClick` 打开的半窗 / 新页面就盖住了按键；只变色的控件按下过渡 70ms 同样偏慢。
- 修复：`pressScale` 按下改为 `snapTo` 瞬间到位（按下当帧即达到 1.05，小控件 1.08），松手保持 60ms 弹到峰值 1.095 / 1.15、停留 90ms 再欠阻尼回落，长按与短按的按下反馈一致，松手还有完整弹起；`pressTint` 按下过渡缩短到 35ms，松手保留 110ms 按压色后再 180ms 淡出，保证半窗打开前也能看到按下痕迹。
- 30 余处 `pressScale` 按钮（首页卡片 / 瓷砖 / 查看成就、路线页 FAB / 回收站 / 应用胶囊、Dock tab、口令与计算器键、GhostBtn / AmberBtn / Chip / SheetHead、各半窗按钮、日历按钮与格子、我的页功能钮等）与 3 处 `pressTint` 变色控件（我的页信息行、日志卡片、路线行）自动生效。

### 验证

- 版本号 2.1.32 / 242；安卓 `testDebugUnitTest`（15 项）与 `assembleRelease` 通过；鸿蒙仅升版本号，`build-hap.sh` 编译通过。
- MuMu 模拟器 raw 逐帧实测：日志页日历右翻按钮按住 300ms，按下后的连续两帧按钮外框稳定在 55px（基线约 51px，正好 1.08 倍），第一帧即完全到位，不再需要长按等弹簧；短按 Dock「日志」tab 70ms，按下帧图标即有放大反馈，松手切换页面。

## [2.1.31] - 2026-12-28

> **⚠️ 后续修订**：本条「按下弹簧放大 → 松手弹起」的按压反馈随后被 v2.1.32 / v2.1.33 / v2.1.34 连续改写，最终以 v2.1.33 + v2.1.34 为准；「我的」页变色闪动、路线 / 日志卡片二次滑动两项修复仍有效。

### 安卓「我的」页按住变色闪动修复

- 现象：在「我的」页按住昵称 / 年龄 / 性别 / 涂装 / 隐私信息行时，背景高亮会先闪一下更深的灰色再稳定到按压色。
- 原因：`MeScreen.kt` 的 `InfoRow` 在按下与未按下之间用 `Color.Transparent` 与 `DeerColors.CardDown` 做颜色插值；透明色的 RGB 是纯黑，Oklab 插值中间帧同时降低亮度与透明度，合成后比最终按压色更暗，视觉上就是「闪一下」。
- 修复：起始色改为 `DeerColors.CardDown.copy(alpha = 0f)`，起止同色只渐显透明度，按下去与抬起都单调过渡；引导页姓名输入框聚焦描边同样改为 `accentColor(0f)` 起止。

### 安卓起飞路线 / 日志卡片左右二次滑动修复

- 现象：起飞路线卡片左滑露出删除、右滑露出编辑后，第二次再往同方向滑动没有按钮放大 / 图标摆动（armed）动画，松手也不会删除或进入编辑，卡片还停在越界位置；日志页通用卡片同理。
- 原因：`SitesScreen.kt` 的 `SiteRow` 在 `pointerInput(item.site)` 手势协程里直接读取 `openSite` / `openEdit` 这两个组合参数，协程只创建一次，闭包一直持有首次组合时的 `false`，导致 armed 判定与松手分支全部失效（删除按钮缩放、摆动动画不触发，松手走了 `onOpenRow()` 的空操作）。
- 修复：用 `rememberUpdatedState(openSite)` / `rememberUpdatedState(openEdit)` 在拖动、松手、取消回调里读取最新展开状态，并同步修正取消回弹目标位置；armed 放大 / 摆动动画与「二次左滑删除、二次右滑编辑」恢复生效。
- 露出的编辑 / 删除圆钮同时接入 `pressScale` 点按回弹（与 armed 放大相乘叠加），日志卡片删除小 × 也补齐点按反馈。

### 安卓按钮点按（松手）回弹反馈

- 旧实现 `pressScale(pressed)` 用 `animateFloatAsState` 只做「按住放大、松手回到 1」，快速点按几乎看不到按键变化。
- 现改为 `Animatable` 序列：按下弹簧放大到 1.035（小控件 1.065）；松手（无论点按还是长按抬起）先 70ms 弹到 1.07（小控件 1.12），再用欠阻尼弹簧回落到 1，产生按下 → 弹起 → 落位的完整点击反馈。
- 该函数为全局统一按压实现，首页卡片 / 瓷砖 / 查看成就、路线页 FAB / 回收站 / 应用胶囊、Dock tab、口令与计算器按键、GhostBtn / AmberBtn / Chip / SheetHead、各半窗按钮、日历按钮与格子、我的页功能钮等 30 余处调用点自动生效。
- 记录半窗图片移除 ×、添加图片虚线框补上 `pressScale` 点按反馈。

### 验证

- 版本号 2.1.31 / 241；安卓 `testDebugUnitTest`（15 项）与 `assembleRelease` 通过；鸿蒙仅升版本号，`build-hap.sh` 编译通过。
- MuMu 模拟器实测：按住「我的」页年龄行逐帧采样背景色 255 → 236 → 229 单调过渡，不再出现低于 229 的暗闪；路线页添加路线后左滑展开 → 再左滑（按住时删除圆钮由 78px 放大到 88px，松手删除并提示「已移到回收站」）、右滑展开 → 再右滑（编辑圆钮放大，松手打开「编辑起飞路线」并预填网址）；左滑后直接点删除圆钮正常删除；慢速动画下点按记录半窗「粘贴」按钮逐帧测得 60px → 68px（约 1.12 倍）→ 回落 60px 的回弹。

## [2.1.30] - 2026-12-28

### 安卓 Dock 滑块按住拖动跟手

- `ui/components/Dock.kt` 接管整个 Dock 的指针手势（`awaitEachGesture` + `drag`）：按下时只记录落点并给按压反馈，不移动滑块；手指移动超过触摸阈值（`touchSlop`）后才进入拖动，滑块实时跟手（`graphicsLayer` 直接读拖动位置，不触发重组），拖动中滑块放大到 1.05，悬停到的 tab 图标 / 文字同步高亮预览。
- 松手后用原弹簧（`dampingRatio 0.48 / stiffness 360`）吸附到最近 tab 的槽位并切换页面；若松手仍在当前 tab 则原地弹回。**点按其他按钮**不走拖动逻辑：滑块保持在原位，页面切换后由弹簧从旧槽位滑到新槽位（与之前的效果一致，不再瞬移）。
- 鸿蒙端 Dock 仍为系统 `HdsTabs`，本次未改动（版本号不变，仍为 2.1.30 / 240）。

### 安卓显示模式滑条对齐修复

- 涂装页「显示模式（白天 / 黑夜 / 跟随系统）」的 `PickSlider` 旧实现里：白色滑钮按 19dp 内缩定位、上方文字胶囊与下方档位标签按各自半宽贴边裁切，导致首尾两个档位（白天、跟随系统）胶囊与滑钮横向错位约 13dp。
- 现统一为中心线布局：左右留白取 `max(pillW, labelW) / 2`，滑钮、文字胶囊、档位标签、轨道端点与刻度全部按 `sidePad + posF * trackPx` 同一中心坐标定位，三档都严格居中对齐；记录半窗的心情档位上同样生效。

### 验证

- 版本号保持 2.1.30 / 240；安卓 `testDebugUnitTest`（15 项）与 `assembleRelease` 通过；鸿蒙构建产物不变。
- MuMu 模拟器实测：点按「路线」切换成功（日志确认点按不产生 move 事件，不进入拖动）、从「路线」拖回「首页」切换成功；日间模式下涂装页显示模式胶囊 / 滑钮 / 档位标签像素级对齐；无崩溃。

## [2.1.29] - 2026-12-28

### 安卓口令 / 计算器键盘阴影修复

- 现象：锁屏计算器外壳与数字口令键盘的圆形按键中央有一块八边形暗色块（左下角「0」胶囊键也能看到）。
- 原因：按键用 `Modifier.shadow(elevation, CircleShape, clip = false)` 画投影，RenderNode 会把圆形轮廓近似成多边形；键面是低透明度玻璃底（`overlay(0.11f)`），阴影的多边形轮廓透了出来。
- 修复：`Bits.kt` 新增 `glassKeyShadow()` 修饰符，用 `drawWithCache` + 原生 `Paint` 的 `BlurMaskFilter` 直接绘制模糊圆角矩形投影（圆角取 `sz / 2`，胶囊键自动贴合），替换 `PadKey` 与 `CalcKey` 的 `Modifier.shadow`；键面中心不再出现折线暗块，外圈投影更柔和。

### 验证

- 版本号 2.1.29 / 239；安卓 `testDebugUnitTest`（15 项）与 `assembleRelease` 通过；鸿蒙仅升版本号，`build-hap.sh` 编译通过。
- MuMu 模拟器实测：安装新包后锁屏计算器键盘 1–9、功能键与「0」胶囊键均无八边形暗块，投影平滑，无崩溃。

## [2.1.28] - 2026-12-28

### 安卓 Dock 滑块 q 弹效果

- `ui/components/Dock.kt` 的选中态由「每个 tab 各自绘制背景 / 描边」改为一个共享选中滑块：滑块按容器宽度与等分 tab 宽度计算位置，随当前 tab 用 `Animatable<Dp>` + 低阻尼弹簧（`dampingRatio 0.48 / stiffness 360`）滑到新位置并轻微过冲回弹。
- 选中 tab 的图标与文字轻微弹起（`0.92 → 1.0` 弹簧缩放），文字 / 图标颜色用 `animateColorAsState` 平滑过渡；保留按压 `pressScale(pressed, small = true)` 果冻反馈与日夜配色（滑块底色 / 描边随 `dayMode` 渐变）。

### 鸿蒙端性能优化

- `common/Data.ets` 新增按「修订号 `rev` + 当天日期」失效的派生统计记忆化：`weekInfo / growthInfo / flightDays / achievements / entriesWithPhotos / destinationStats / weeklyChallenges / siteStats / quickSites / streakDays` 统一缓存，页面 `build` 与辅助方法重复调用不再全量重扫记录（任何数据或主题变化都会经 `touch()` 抬高 `rev` 自动失效）。
- `view/LogView.ets` 的日历格、日历行、月度统计与搜索列表按「`rev` + 关键词 + 月份偏移」做脏检查缓存；`calInfo()` 两次全扫合并为一次并改用 `Set` 去重。

### 安卓端性能优化与清理

- `HomeScreen` 的 `StatsRow`（起飞天数 / 星尘 / 本周起飞）与 `TileArt`（当前等级）、`AchievementsSheet` 成就列表、`CollectionSheets`（成长 / 相册 / 目的地 / 挑战）、`ReportSheet` 周报、`ResultSheet` 频率文案、`SkinsSheet` 星尘数改用 `remember(rev)` 缓存，避免重组时重复计算。
- 删除 `RecordSheet.kt` 中自路线输入块移除后已无调用的 `DashedChip` 及对应无用导入。

### 验证

- 版本号 2.1.28 / 238；安卓 `testDebugUnitTest`（15 项）与 `assembleRelease` 通过；鸿蒙 `build-hap.sh` 编译通过。
- 在 MuMu 模拟器（Android 15）实测：解锁 → 首页 → 日志 → 路线 → 我的 来回切换，Dock 滑块准确跟随选中项、高亮与描边显示正常，无崩溃。

## [2.1.27] - 2026-12-28

### 安卓启动闪退修复

- 引导页 / 锁屏 `DeerMark` 之前用 `painterResource(R.mipmap.ic_launcher)`；API 26+ 上该资源解析为自适应图标 XML，Compose 抛 `IllegalArgumentException: Only VectorDrawables and rasterized asset types are supported`，导致安卓端启动到引导 / 锁屏即闪退。
- 改用独立的光栅图标资源 `res/drawable-nodpi/deer_mark.png`（由 `ic_launcher.png` 复制），`Bits.kt` 的 `DeerMark` 改读 `R.drawable.deer_mark`。

### 安卓记录半窗排版修复

- v2.1.23 改固定表头时，`RecordSheet.kt` 的「保存这次记录」按钮被留在 `SheetPanel` 外层，作为同级节点叠在半窗顶部遮住表头；现移回 `SheetPanel` 滚动内容末尾（与鸿蒙一致，留 16dp 上间距）。

### 验证

- 版本号 2.1.27 / 237；安卓 `testDebugUnitTest`（15 项）与 `assembleRelease` 通过；鸿蒙未改代码、`build-hap.sh` 编译通过。
- 在 MuMu 模拟器（Android 15）实测：引导页 → 设口令 → 锁屏（计算器外壳）解锁 → 首页 → 记录起飞半窗 → 我的 → 免责声明（仓库链接）→ 数据管理 → 鹿角成长 / 等级总览滚动 → 添加起飞路线，全程无崩溃。

## [2.1.26] - 2026-12-28

### 记录半窗图片排版

- 安卓 `RecordSheet.kt` / 鸿蒙 `RecordSheet.ets`：图片区由「标签在上、64 方块独占一行」改为单行布局——左侧为「图片」说明与提示文案（未选时「给这次起飞配张图（可选）」，已选时「已添加 1 张，点右上角可移除」），右侧为 60 方形缩略图（右上角 × 移除）或虚线添加钮，不再在右侧留下大片空白。

### 开源仓库链接移到免责声明

- 「我的」页底部撤掉仓库超链接（安卓 `MeScreen.kt` / 鸿蒙 `MeView.ets`），仅保留版本号。
- 「免责声明」正文第 6 条改为「作者：Humour　开源仓库：」，并在正文末尾显示下划线强调色的仓库链接（`github.com/Humour213/deerly`），点击仍用系统浏览器打开；安卓 `TxConfig` 新增 `link` 字段、鸿蒙 `TextSheet` 新增 `link` 属性，由 `openText` 传入 `REPO_URL`。

### 航线页按压反馈

- 安卓 `SitesScreen.kt` / 鸿蒙 `SitesView.ets`：航线卡片按下时背景变为 `CardDown`（140ms 过渡，与日志起飞记录一致）；右侧应用胶囊按下时强调色背景加深并保留放大反馈。

### 版本与验证

- 版本号 2.1.26 / 236；安卓 `testDebugUnitTest`（15 项）与 `assembleRelease` 通过；鸿蒙 `build-hap.sh` 编译通过。

## [2.1.25] - 2026-12-28

### 半窗标题间距与滚动修复（安卓 + 鸿蒙）

- **标题下空隙加大**：安卓 `SheetPanel` 固定表头底部内边距由 0 增加到 18dp；鸿蒙各半窗浮层表头底部内边距由 14 增加到 18vp（文本弹层短内容分支同样留出 18vp）。
- **鸿蒙半窗滚动修复**：v2.1.23 的「外层 Column + 表头 + Scroll(flexShrink(1))」在 `constraintSize(maxHeight)` 下 Scroll 未被压缩到剩余高度，导致内容超出时底部被裁切且无法滚动（成就半窗底部卡片显示不全）。全部半窗（成就、数据管理、某天日志、隐私、涂装、周报、登机牌、回收站、记录、文本弹层、鹿角成长、相册、目的地、每周挑战）改为 `Stack` 浮层表头：Scroll 占满高度，内部用与表头等高的占位把正文顶到表头下方，表头高度由 `onAreaChange` 实测回填；滚动时正文从表头下方穿过、表头始终固定。

### 版本与验证

- 版本号 2.1.25 / 235；安卓 `testDebugUnitTest`（15 项）与 `assembleRelease` 通过；鸿蒙 `build-hap.sh` 编译通过。

## [2.1.24] - 2026-12-28

### 性能优化

- **安卓图片内存缓存**：`Imgs.decode` 增加 `LruCache`（按路径 + 采样尺寸缓存 16 张已解码图片），删除图片时同步清理；日志列表、相册、登机牌、记录半窗复用同一张图时不再重复同步解码。
- **安卓派生数据记忆化**：日志页的搜索筛选列表、周统计、月历格子按（修订号 / 搜索词 / 月份）缓存；路线页列表、首页成长信息 / 周挑战 / 照片数 / 目的地数 / 成就行按数据修订号缓存；输入搜索或局部状态变化触发重组时不再重复扫描全部记录。
- **半窗衔接动画更顺滑**：`SheetSwap` 的高度过渡显式使用与进出场同一条滑动曲线（`sheetInSpec()`），避免默认弹簧造成高度回弹晃动。
- **鸿蒙成就半窗缓存**：成就列表在 `aboutToAppear` 与 `rev` 变化时计算一次，`build` 中读取缓存，避免一次渲染里多次调用 `achievements()` 扫描记录。

### 代码整理

- 清理安卓 `RecordSheet.kt` 中快捷起飞精简后遗留的 `pasteSite` 与未使用导入（`FlowRow` / `quickSites` / `siteLabel` / `Clip`）。

### 版本与验证

- 版本号 2.1.24 / 234；安卓 `testDebugUnitTest`（15 项）与 `assembleRelease` 通过；鸿蒙 `build-hap.sh` 编译通过。

## [2.1.23] - 2026-12-28

> **⚠️ 后续修订**：鸿蒙端「`Column` + 表头 + `Scroll(flexShrink(1))`」在内容超高时 Scroll 未被压缩、底部被截断无法滚动，已在 v2.1.25 改为浮层表头 + 等高占位；回收站 ↔ 反贤者模式衔接与半窗高度变化动画在 v2.1.35 补齐；编辑 / 新增路线固定表头底距在 v2.1.35 修订中补齐 18dp。

### 半窗表头固定（安卓 + 鸿蒙）

- 全部半窗（记录、登机牌、某天日志、周报、涂装、鹿角成长、鹿相册、目的地收集、每周挑战、回收站、数据管理、隐私、免责声明 / 文本弹层、添加路线）改为「固定表头 + 独立滚动区」：抓手、kicker、关闭 / 帮助钮与大标题始终停在半窗顶部，内容超过高度时只有下方 body 滚动。
- 安卓 `SheetPanel` 新增 `header` 槽位（固定表头），仅 `content` 区域滚动；鸿蒙各半窗由外层 `Scroll` 包裹全部内容改为 `Column`（表头固定，`Scroll` 用 `flexShrink(1)` 自适应剩余高度）。

### 半窗衔接动画（可复用）

- 安卓新增 `SheetSwap` 组合项（`AnimatedContent`：旧内容淡出并微上移，新内容自下淡入，`SizeTransform(clip = false)` 让不同高度的半窗平滑过渡）；`MainStage.swapOv` 在已有半窗时不再先收回再弹出，而是原地换内容由 `SheetSwap` 播放衔接动画。
- 鸿蒙新增 `sheetSwapTransition()`（对称 transition：旧内容淡出微上移、新内容自下淡入），半窗内切换视图时用 `animateTo` 驱动；`Index.ets` 半窗层由 `if / else if` 链改为独立 `if` 分支，切换半窗时新旧节点同时播放进退场转场。
- 已接入：鹿角成长「等级总览 ↔ 等级大图（peek）↔ 主视图」的表头与正文同步换场，以及记录保存 → 登机牌、相册 / 目的地 → 登机牌等半窗间切换。

### 快捷起飞精简与链接调整

- 网页快捷起飞 / 退出网页后「鹿了记一笔」的记录半窗隐藏 v2.1.22 新增的路线输入、标签与图片，只保留时间、感想与心情滑条；数据保存逻辑保持不变。
- 撤掉首页页脚新加的免责声明、作者署名与仓库信息（「我的 → 免责声明」正文仍保留第 6 条作者与仓库）。
- 「我的」页版本号下方新增仓库超链接 `github.com/Humour213/deerly`（下划线强调色），点击通过系统浏览器打开（安卓 `Intent.ACTION_VIEW`；鸿蒙 `Want action.viewData` / `openLink`），不经过应用内网页层。

### 版本与验证

- 版本号 2.1.23 / 233；安卓 `testDebugUnitTest`（15 项）与 `assembleRelease` 通过；鸿蒙 `build-hap.sh` 编译通过。

## [2.1.22] - 2026-12-28

### 记录半窗恢复标签 / 路线 / 图片（安卓 + 鸿蒙）

- 首页记录半窗重新支持三项补充信息，并按「时间 → 感想 → 心情 → 路线 → 标签 → 图片」重排：路线输入框（粘贴 / 3 个快捷路线 / ＋ 添加路线，网页快捷起飞仍锁定为当前页面网址只读展示）；6 个预设标签按 3 列 × 2 行排列；图片可添加、预览、移除（未保存时清理本次新导入的图片，保存失败回滚原字段）。
- 安卓 `RecordSheet.kt` 与鸿蒙 `RecordSheet.ets` 同步恢复保存 / 编辑 / 回滚逻辑；双端主框架重新传入「添加路线」回调。

### 交互与显示细节修复

- **鸿蒙冷启动异常缩放入场**：显示模式改由 `EntryAbility.onCreate` 在 `loadContent` 之前同步读取持久化配置并通过 `applyStartupColorMode` 下发 `setColorMode`，`boot()` 里的 `applyAppColorMode` 对同值跳过；避免页面显示后再触发配置变化导致主界面重排 / 重新入场。`auto` 模式下应用默认跟随系统，启动时不再调用 `setColorMode`。
- **鸿蒙首次切到日志页自动弹出搜索栏**：日志页搜索框 `TextInput` 增加 `defaultFocus(false)` 与 `enableKeyboardOnFocus(false)`，非点击获焦时不再自动弹出键盘。
- **涂装页显示模式**：删除滑条下方「白天模式 · 明亮清爽 / 跟随系统 · 由系统深浅色决定 / 黑夜模式 · 沉浸护眼」说明文案，滑条间距略微收紧。
- **首页页脚免责声明**：首页底部新增免责声明（仅供自我记录与娱乐、不构成医疗或健康建议、18+），并显示作者 `Humour` 与仓库 `github.com/Humour213/deerly`；「我的 → 免责声明」正文同步补充第 6 条作者与仓库信息。
- **「我的」页信息行按压反馈**：昵称 / 年龄 / 性别 / 涂装 / 隐私行改为背景变色按压反馈（同日志行），不再做整行放大缩放；卡片左右内边距与行内边距相应调整以保持文字对齐。

### 版本与验证

- 版本号 2.1.22 / 232；安卓 `testDebugUnitTest`（15 项）与 `assembleRelease` 通过；鸿蒙 `build-hap.sh` 编译通过。

## [2.1.21] - 2026-12-28

### 全应用按键反馈统一（安卓 + 鸿蒙）

- 新增统一按压反馈 `pressScale`：按下轻微放大并带果冻弹簧回弹（常规 1.035、小控件 1.065，安卓 `spring(0.32, 520)` / 鸿蒙 `springMotion(0.3, 0.42)`），替换原先各处 0.88–0.97 的缩小 / 变暗过渡。
- 接入范围：口令与计算器按键、`AmberBtn` / `GhostBtn` / `Chip`、半窗标题栏 × 与帮助钮、Dock 页签、首页封面 / 瓷砖 / 查看成就行、本周航迹卡、月历格与翻月钮、我的页信息行与按钮、路线页回收站胶囊 / 添加钮 / 跳转软件钮、网页层 × / 飞机 / 重新加载、添加路线粘贴 / 清除 / 应用选择按钮、回收站恢复钮、涂装卡、等级总览行、相册与目的地卡片、登机牌金色胶囊与「参考依据」、周报「参考依据」、数据管理行、隐私页修改口令行、某天日志行。
- 补齐双端遗漏：安卓登机牌金色胶囊 / 「参考依据」/ 数据管理行 / 修改口令行 / 等级总览行 / 相册与目的地卡片，鸿蒙网页失败页「重新加载」。

### 档位滑条抽取与显示模式三档（安卓 + 鸿蒙）

- 新增通用档位滑条 `PickSlider`（安卓 `ui/components/PickSlider.kt`、鸿蒙 `view/Bits.ets`）：按住滑钮放大 1.18、拖动阻尼跟随、松手弹簧吸附档位、跨档触发 `select` 触感；记录半窗的心情档位与涂装页的显示模式共用。
- 涂装页「显示模式」由「黑夜 / 白天」分段开关改为「白天 / 黑夜 / 跟随系统」三档滑条，副标题随模式变化。
- 数据层新增 `dayMode`（`day` / `night` / `auto`）并持久化；旧数据缺省时按原 `day` 字段迁移为固定白天 / 黑夜。安卓启动与系统深浅色变化时同步 `isSystemInDarkTheme()`；鸿蒙移除 `EntryAbility` 强制深色，改为 `on('environment')` 监听并在页面前台 / 启动时校准，固定模式通过应用级 `setColorMode` 让系统控件一起切换。

### 半窗转场与成就半窗（安卓 + 鸿蒙）

- 鸿蒙 `Index.ets`：半窗层改为常驻（无半窗时 `HitTestMode.None`，不遮挡主界面点击），各半窗节点使用 `TransitionEffect` 统一曲线转场（入场 360ms / 退场 240ms）；`swapOv` 直接切换状态，旧半窗退场与新半窗入场各自播放，移除 `ovIn` / `ovSeq` 定时器编排。
- 安卓 `MainStage.kt`：`closeOv` 递增令牌修复过期回调；`swapOv` 无半窗时直接驱动 `ovIn = true`，切换时旧半窗收回后同帧换上并入场。
- 成就半窗去掉底部「完成」按钮，改为右上角关闭 ×（双端）；内容底部留白同步收紧。

### 版本与验证

- 版本号 2.1.21 / 231；安卓 `testDebugUnitTest`（15 项）与 `assembleRelease` 通过；鸿蒙 `build-hap.sh` 编译通过。

## [2.1.20] - 2026-12-28

### 半窗只在内容超高时才滚动（安卓 + 鸿蒙）

- 鸿蒙 `RecordSheet`：记录内容高度（内层 Column）与视口高度（Scroll），仅当 `contentH > viewH` 时才 `enableScrollInteraction(true)` 并启用 `EdgeEffect.Spring`，否则关闭滚动交互与边缘回弹，整个面板与文字为静态一体，不再出现内容短时拖动回弹。
- 安卓 `SheetPanel` 统一处理：`verticalScroll(state, enabled = state.maxValue > 0)`，内容没超出上限时 `maxValue` 为 0，禁用滚动；内容变高后再自动启用。

### 版本与验证

- 版本号 2.1.20 / 230；安卓 `testDebugUnitTest` 与 `assembleRelease` 通过；鸿蒙 `build-hap.sh` 编译通过。

## [2.1.19] - 2026-12-28

### 记录半窗手感与高度修正（安卓 + 鸿蒙）

- 半窗高度改为内容自适应：鸿蒙端 `RecordSheet` 根节点由固定 `height('94%')` 改为 `Scroll + constraintSize({ maxHeight: '94%' })`，保存按钮收进滚动内容底部，内容短时贴合内容、超屏时才滚动；安卓端沿用 `SheetPanel` 自适应上限，不再出现底部大片空白。
- 滑条增加阻尼与回弹：拖动时滑钮以缓动插值跟随手指（`posF` 连续位置），档位由手指目标位置判定；松手用弹簧曲线吸附到档位刻度，明显回弹；按住滑钮时放大到 1.18 并带弹性（安卓 `spring(0.34, 520)`、鸿蒙 `springMotion`），轨道填充、档位词胶囊和滑钮同步跟随连续位置。
- 保存按钮等 `AmberBtn` 按下反馈改为果冻弹性：按下放大到 1.06 并带弹簧过冲回弹（安卓 `spring(0.32, 520)`、鸿蒙 `curves.springMotion(0.3, 0.42)`），移除了原先的变暗过渡。
- 滚轮选中数字由 56 缩小到 48（相邻 20 不变，行距 40 不变），双端同步。

### 版本与验证

- 版本号 2.1.19 / 229；安卓 `testDebugUnitTest` 与 `assembleRelease` 通过；鸿蒙 `build-hap.sh` 编译通过。

## [2.1.18] - 2026-12-28

> **⚠️ 后续变化**：本条去掉的标签 / 路线 / 图片在 v2.1.22 恢复（图片排版在 v2.1.26 改为左说明右缩略图），记录半窗的最终字段以 v2.1.22 + v2.1.26 为准；时长滚轮与心情滑条保留。

### 记录半窗简化（安卓 + 鸿蒙）

- 标题统一为「记录起飞」，去掉时间行 / 修改入口、图片选择、标签区与路线显示；编辑已有记录时只改时长、感觉与感想，原有标签与图片保持不变，新建记录不再写入路线与标签（标签后续在日志里补）。
- 主页起飞：时长改为「时 : 分」双列滚轮（左小时 0–23，右分钟 0–59），选中 56 / 相邻 20、行距 40dp，拖动连续插值并吸附到整数，跨档时轻触感；拖动滚轮期间暂停半窗滚动，避免与面板滚动冲突。
- 网页快捷起飞 / 退出网页后记一笔：时长只读，显示为「分 : 秒」大字（数字 70 / 冒号 48），不写提示文案；数据层仍按停留时长换算分钟并记录页面地址。
- 感想输入框改为 86dp 高、16dp 圆角，与时长卡间距放大到 20dp。
- 感觉改为「空虚 ↔ 尽兴」五档滑条：扁胶囊钮 38×22、五档刻度、轨道上方档位词胶囊、两端文字标签，点击或横拖吸附到最近档位，对应原有 `MOODS[1..5]`。
- 颜色全部走主题 token：强调色、渐变、滑条、胶囊与投影随涂装（苔藓 / 极光 / 汤圆 / 霓虹）与昼夜切换；新增面板内嵌卡片底色 `cRaised` / `Raised`（夜 `#262628` / 日 `#FFFFFF`）。
- 保存按钮所在 `AmberBtn` 改为按下放大（1.04，弹回曲线，阴影加强），替代原来的缩小反馈。
- 清理 `RecordSheet` 中解释性注释；`RecordSheet` 去掉不再使用的 `onAddSite` 回调。

### 版本与验证

- 版本号 2.1.18 / 228；安卓 `testDebugUnitTest` 与 `assembleRelease` 通过，`aapt` 228 / 2.1.18；鸿蒙 `build-hap.sh` 编译通过（未签名 HAP，`pack.info` 228 / 2.1.18）。

## [2.1.17] - 2026-12-27

### 全部弹窗 / 半窗统一滑动曲率（双端 + Web 预览）

- 新增统一动效规格：`SheetSlideCurve = cubic-bezier(0.32, 0.72, 0, 1)`（对齐 iOS 半窗/抽屉曲线：起步轻盈、快速滑入后缓慢停稳），进入 360ms、收回 240ms。
  - 安卓：`ui/components/Motion.kt` 提供 `SheetSlideCurve` / `SHEET_IN_MS` / `SHEET_OUT_MS` / `sheetInSpec()` / `sheetOutSpec()`；`Sheet.kt`（底部半窗、文本/确认弹层、添加路线、应用内网页层）、`AddSiteSheet.kt`、`WebLayer.kt`、`AchBanner.kt`（成就顶部弹窗）全部改用同一组规格；`MainStage.kt` 删除旧的 `EaseSlide(0.22, 0.9, 0.28, 1)`，入场与收起时长同步到 360 / 240，半窗切换、口令输入接力等延时按新时长重新对齐。
  - 鸿蒙：`common/Data.ets` 导出 `slideCurve()` / `SHEET_IN_MS` / `SHEET_OUT_MS`；`pages/Index.ets` 的 `swapOv` / `closeOv` / `openTx` / `closeTx` / `showAddSite` / `closeAddSite` / `openWeb` / `closeWeb` / `enterMain` / `onPageShow` / 成就弹层与主界面淡入全部改用统一曲线与时长，收回不再用 `Curve.EaseIn`。
  - Web 预览：`style.css` 的 `.ov-card` 滑入与 `.page.enter` 页面入场同步该曲线。
- 成就弹出伴随强震动：新增 `achieve` 触感档位（三连重震 45ms / 70ms / 110ms，间隔 70ms / 160ms），成就横幅出现时触发；仍受「提示音与震动」开关控制。安卓 `UiFeedback.haptic("achieve")`、鸿蒙 `haptic('achieve')` 对齐；成就收回等待时长与 `SHEET_OUT_MS` 对齐。

### 鹿角成长：等级总览可点开等级看大图（双端）

- 等级总览的每一阶都可以点击，进入该等级的大图页：228dp 主题渐变圆角块上放 184dp 鹿头图标（`levelArt(level, day)`，白天 / 黑夜随主题切换）、解锁状态胶囊（当前等级 / 已解锁 / 尚未解锁）、等级名与台词、累计起飞天数（未解锁时显示还差多少天），底部「返回」或右上角关闭回到总览。
- 安卓：`CollectionSheets.kt` 新增 `LevelPeek`，`LevelRow` 增加点击回调（无涟漪，保持自定义按压风格），切换用 `Crossfade + sheetInSpec()`；`SheetPanel` 新增可传入 `ScrollState`，`SheetScroll` 支持 `scrollKey`，进入 / 退出大图自动回到面板顶部。
- 鸿蒙：`CollectionSheets.ets` 新增 `peekView()` 与 `peekLevel` 状态，`Scroller` 在切换时 `scrollEdge(Edge.Top)` 回顶，出现带 `SHEET_IN_MS + slideCurve()` 的透明度过渡。
- 等级总览副标题更新为「按累计起飞天数晋升，点击任意等级可查看大图」。

### 版本与验证

- 版本号 2.1.17 / 227；安卓 `testDebugUnitTest` 与 `assembleRelease` 通过，验签 SHA-256 `c007b47a…`，`aapt` 227 / 2.1.17；鸿蒙 `build-hap.sh` 编译通过（未签名 HAP，`pack.info` 227 / 2.1.17）。

## [2.1.16] - 2026-12-27

### 功能图标按苹果 SF Symbols 风格重新设计（双端 + Web 预览）

- 问题：上一版 10 张线条插画内元素偏多、盒内留白不足（「每周挑战」的剪贴板外框 + 顶部夹子 + 三行对勾挤在 212px 内，看起来「逼仄」），和 Apple 风格界面不搭。
- 统一规范：384 画布、16px 圆头描边（4× 超采样）、统一的视觉大小与约 60px 外边距、更大圆角（28–46px）、内部元素间距不小于 2 倍线宽。
- 逐张精简：
  - **每周挑战 `ill_checklist`**：去掉剪贴板外框与顶部夹子，只留三行「对勾 + 横线」，行距 84px，最简洁、不再拥挤。
  - **相册 `ill_album`**：圆角方框（r=46）+ 太阳 + 双峰山，山峰转角更柔和。
  - **日历 `ill_calendar`**：两个挂环 + 页眉分隔线，6 颗日期点减为一排 3 颗。
  - **纸飞机 `ill_plane`**：去掉虚线轨迹，只留干净的折纸轮廓与机翼折痕（折痕终点收进机头内）。
  - **定位针 `ill_pin`**：水滴轮廓 + 内圈，整体上移居中。
  - **文件夹 `ill_folder`**：更大的圆角与更柔和的标签页。
  - **票券 `ill_ticket`**：左右半圆缺口 + 三道等长撕口虚线，去掉多余文字线与圆点。
  - **相机 `ill_camera`**：机身与顶部取景凸起连成一条轮廓，镜头只留一圈一芯 + 闪光点。
  - **指南针 `ill_compass`**：去掉四个刻度，细长菱形指针 + 中心镂空。
  - **吊牌 `ill_tag`**：改为斜放价格标签 + 圆孔，去掉短横线。
- 鹿等级鹿头图标（`lv01d..lv11d` / `lv01n..lv11n`）保持不变。
- 资源：10 张透明底纯白线稿 webp 更新到安卓 `drawable-nodpi`、鸿蒙 `resources/base/media`；Web 预览 `deerly/web/img/` 同步 `ill_album / ill_pin / ill_checklist`。

### 版本与验证

- 版本号 2.1.16 / 226；安卓 `assembleRelease` 通过，`apksigner` 校验 SHA-256 `c007b47a…`，`aapt` 226 / 2.1.16；鸿蒙 `build-hap.sh` 编译通过（未签名 HAP，内嵌图标哈希与源文件一致）。

## [2.1.15] - 2026-12-27

> **说明**：本条是鸿蒙白屏问题的最终修复（v2.1.12 只覆盖了冷启动路径）。

### 关闭口令后返回前台仍只剩背景板（鸿蒙）

- 现象：关闭解锁口令后按 Home 退到后台（不杀进程），再从最近任务切回，主界面看不见，只剩一层背景板，仍可点击。
- 根因：`Index.ets` 的 `onPageHide()` 在开头无条件执行 `this.mainIn = false`，而只有 `lockEnabled()` 为真时才把 `stage` 切到 `'lock'`。关闭口令后 `stage` 留在 `'main'`、`mainIn` 却已被置假，`onPageShow()` 又没有恢复它，导致主界面 `HdsTabs` 的 `.opacity(this.mainIn ? 1 : 0)` 一直为 0，只剩 `DeerBg` 背景。与 v2.1.12 冷启动白屏同一根因的另一条路径。
- 同时修掉两处同源问题：从外部软件（应用内跳转）返回、以及登机牌半窗（`ov === 'result'`）时退到后台，`mainIn` 也会被误置假。
- 修复：
  1. `onPageHide()` 不再无条件重置 `mainIn`，仅在实际切到 `'lock'` 的分支里置 `mainIn = false`；
  2. `onPageShow()` 增加兜底：`stage === 'main' && !mainIn` 时 16ms 后 260ms 淡入恢复 `mainIn = true`（同样带 `stage` 二次校验，避免切锁后误显示）。
- 安卓 `DeerlyApp` 的 `ON_STOP` 仅在 `lockEnabled()` 为真时切锁，无 `mainIn` 机制，不受影响；本次仅鸿蒙改动。

### 版本与验证

- 版本号 2.1.15 / 225；鸿蒙 `build-hap.sh` 编译通过，安卓 `assembleRelease` 通过（225 / 2.1.15），`apksigner` SHA-256 `c007b47a…`。

## [2.1.14] - 2026-12-27

### 线条图标逐张精修（双端同步资源）

- **日历**：分隔线两端原来比外框多伸出约 5px（圆头端点外露），收进外框内（x 90→294）；顶部两个挂环与三列圆点对齐到同一网格（138 / 193 / 248），中点归中。
- **定位针**：原来“圆 + 两条斜线”在切点处有肩部台阶，改为一条连续水滴形闭合轮廓（切线角算出切点，绕顶部到右侧切点再收针尖）+ 内圆，整体上移居中（原中心 y=213 → 197）。
- **指南针**：原指针菱形垂直摆放，上下尖端与 0°/180° 刻度线粘连成“长杆”；指针改为东北—西南向 45° 摆放并保留中心镂空，四个正方向刻度保持独立；线圈、刻度、指针不再互相接触。
- **纸飞机**：飞行轨迹虚线改为沿二次贝塞尔曲线按弧长等分切 3 段（等长、间距一致），不再长短不一。
- **文件夹**：整体上移居中（原中心 y=207 → 195），与其余图标视觉重心对齐。
- **吊牌**：由原来偏“盾牌/尖底”的形状改为圆角矩形 + 顶部孔 + 一条短横线，水平居中（原中心 x=204 → 192），尺寸由 145×189 放大到约 161×207，与其他图标视觉分量一致。
- 其余（相册 / 票券 / 清单 / 相机）复核无出头、无错位，保持原样；10 张图标的墨迹中心统一在 (192, 192~198) 附近。

### 版本与验证

- 版本号 2.1.14 / 224；资源仅更新 10 张 `ill_*.webp`（透明底白色线稿，双端各一份），代码无改动。
- 安卓 `testDebugUnitTest`、`assembleRelease` 通过，验签 SHA-256 `c007b47a…`，`aapt` 224 / 2.1.14；鸿蒙 `build-hap.sh` 编译通过。

## [2.1.13] - 2026-12-27

### 图标适配全部主题（双端）

- 10 张线条插画改为**透明底 + 纯白单色线稿**（去掉固定米白底与米色点缀），运行时按当前主题着色：白天取当前涂装的 `l1` 深色、黑夜取白色。安卓用 `ColorFilter.tint(tileInkColor())`，鸿蒙用 `Image.colorFilter(tintFilter(rev))` 4×5 颜色矩阵（白色线稿 → 主题色）。
- 瓷砖底色改用当前涂装调色板 `art` 渐变（白天取 art 前两段浅底配深线，黑夜保留完整 art 亮→深配白线），随「苔藓 / 极光 / 汤圆 / 霓虹」四套涂装与日夜模式切换。
- 11 张等级鹿头改为透明底、日夜两版：`lv01d/lv01n … lv11d/lv11n`（白天深墨鹿 `#0E3B2E` + 米色飘带，黑夜米白鹿 `#FAF6EF` + 暖米飘带），叠在主题 `art` 渐变上。
  - 首页「鹿角成长」瓷砖：art 渐变 + 112dp 当前等级鹿头；其余三块瓷砖：art 渐变 + 102dp 着色线稿（相册 / 定位 / 清单）。
  - 成长半窗英雄卡：62dp art 渐变圆角块 + 50dp 鹿头；等级总览行：34dp art 渐变圆角块 + 28dp 鹿头（未解锁仍 0.62 透明）。
- 安卓新增 `tileArtStops()` / `tileInkColor()`（`Theme.kt`），`levelArtRes(level, day)`（`Bits.kt`）；鸿蒙新增 `tileStops(rev)` / `tintFilter(rev)` 与 `levelArt(level, day)`（`Data.ets`）。

### 纸飞机图标修复

- 第 3 张纸飞机折痕线终点原为 `(314,72)`，比轮廓圆角后的机头略长，视觉上从图标里「出头」；改为收在轮廓线内侧 `(303,88)`，机头不再穿出。同时统一 10 张图标的边距与线条粗细（14px / 384 画布，圆头圆角，4× 超采样）。

### 版本与验证

- 版本号 2.1.13 / 223（安卓 `build.gradle.kts`、鸿蒙 `app.json5`、`build-hap.sh`、双端 `APP_VERSION`）。
- 安卓 `testDebugUnitTest`、`assembleRelease` 通过，`apksigner` 校验 SHA-256 `c007b47a…`，`aapt` 223 / 2.1.13；鸿蒙 `build-hap.sh` 编译通过。资源重新导出为透明底 webp（`ill_*.webp` 线稿、`lv*d/lv*n` 鹿头）。

## [2.1.12] - 2026-12-27

> **⚠️ 修复不完整**：本条只修了冷启动白屏；v2.1.15 发现同一根因（`onPageHide()` 无条件重置 `mainIn`）还影响关闭口令后返回前台、从外部软件返回、登机牌半窗等路径，已一并修复。白屏问题以 v2.1.15 为准。

### 隐私板块精简（双端）

- 去掉隐私半窗内所有说明性注释与副标题：`PrivacySwitchRow` / `PrivacyLinkRow`（安卓）与 `PrivacySwitchRow` / `linkRow`（鸿蒙）只保留行标题，行高收紧；「我的」页「隐私」行也去掉 `口令 · 计算器外壳 · 提示音与震动` 副标题。
- 行标题精简为「解锁口令」「修改口令 / 设置口令」「启动计算器外壳」「提示音与震动」，标题下不再有说明段落。

### 关闭口令后冷启动白屏修复（鸿蒙）

- 根因：`Index.ets` 主界面 `HdsTabs` 带 `.opacity(this.mainIn ? 1 : 0)`，`mainIn` 只在 `enterMain()` 里由 `setTimeout(16ms)` + `animateTo` 置真；未开启口令时 `boot()` 直接把 `stage` 设成 `'main'` 却从未调用 `enterMain()`，导致整页透明（可点、白屏）。
- 修复：`boot()` 末尾 `if (this.stage === 'main') { this.enterMain(); }`。安卓原有 `lockEnabled()` 分支无此问题。

### 触感重排（双端）

- 去掉导航 / 轻触类震动：Dock 切页、返回首页 BackHandler、日历翻月与点日期、打开路线、站点列表点击 / 打开网页 / 启动应用 / 拖拽松手、各半窗 FAB 与表单交互（标签、时长、心情、图片选择、时间选择、剪贴板粘贴、应用选择、快捷路线、添加路线、换图、删除单条入口）、回收站入口、引导页 AmberBtn 点击、`SwipeCard` 拖拽松手。
- 保留并分级（`haptic(kind)`）：解锁成功 / 失败 `success` / `error`、引导完成 `success` / 口令不一致 `error`、记录保存 `success`（新增，编辑与新增两分支）、删除记录 / 清空 / 清路线 `delete`、确认弹窗 `warn`、二次滑动到位 `armed`、路线保存与登机牌保存 `success`、回收站恢复 / 忏悔 `success`、口令错误 `error`、开关切换与换涂装 / 日夜切换 `select`；记录按钮保留 `vibrate(14)`，锁屏与引导数字键盘保留轻震。
- 修掉鸿蒙 `addSite` / `RecordSheet` / `SkinsSheet` / `TrashSheet` 的 `vibrate` 导入，统一改用 `haptic`。

### 锁屏 / 引导页新图标（双端）

- 安卓 `DeerMark`（`Bits.kt`）不再用「渐变圆角方块 + 鹿字」，改为直接显示 `R.mipmap.ic_launcher`（圆角裁切 + 阴影）；鸿蒙 `LockView.ets` 与 `OnboardView.ets` 的 `mark` / `Logo` 同样改用 `$r('app.media.app_icon')`。
- 已无调用者的 `markArt()`（安卓 `Theme.kt`、鸿蒙 `Data.ets`）一并删除。

### 等级鹿头图与简化线条插画接入（双端）

- 新增 11 张等级鹿头图 `lv01..lv11`（源图 1536² 去除右下角「豆包AI生成」水印、底色统一为米白 `#FAF6EF`、缩放到 288²，webp 编码）：
  - 安卓 `res/drawable-nodpi/lv01..lv11.webp` + `Bits.kt` 的 `levelArtRes(level)`；
  - 鸿蒙 `resources/base/media/lv01..lv11.webp` + `Data.ets` 的 `levelArt(level)`。
  - 接入：成长半窗英雄卡（替换「鹿」字渐变块，62dp）、等级总览每行图标（替换圆形数字，34dp，未解锁仍按 0.62 透明度）；首页「鹿角成长」瓷砖改为当前等级鹿头。
- 新增 10 张统一风格线条插画 `ill_album / ill_calendar / ill_plane / ill_pin / ill_folder / ill_ticket / ill_checklist / ill_camera / ill_compass / ill_tag`（米白圆角方块底 `#FAF6EF` + 深绿 `#0E3B2E` 14px 圆头线条 + 少量米色 `#C6A87A` 点缀，384²，脚本 `.workbuddy/tmp/simple_icons.py` 超采样 4× 绘制）。去掉原素材里的鹿皮斑点、鹿蹄、飘带、雪山相纸等复杂纹理。
  - 首页瓷砖替换为图片卡：鹿相册 → `ill_album`、目的地收集 → `ill_pin`、每周挑战 → `ill_checklist`；鹿角成长 → 当前等级鹿头（安卓 `HomeScreen.TileArt`、鸿蒙 `HomeView.tileArt*`，旧的 `AntlerEmblem` / `drawAntler` 瓷砖绘制不再使用）。
  - 其余 6 张（日历 / 纸飞机 / 文件夹 / 票券 / 相机 / 指南针 / 吊牌）已入库备用。

### 版本与验证

- 版本号 2.1.12 / 222（安卓 `build.gradle.kts`、鸿蒙 `app.json5`、`build-hap.sh`、双端 `APP_VERSION`）。
- 安卓 `testDebugUnitTest` 通过，`assembleRelease` 通过，`apksigner` 校验 SHA-256 `c007b47a…`，`aapt` 版本 222 / 2.1.12；鸿蒙 `build-hap.sh` 编译通过。

## [2.1.11] - 2026-12-27

### 网页与快捷起飞（双端）

- **网页内快捷起飞后退出不再追问「鹿了没」**：记录数据新增 `Entry.url`，网页层的 `WebView` / `Web` 持续记录当前页面地址；快捷起飞保存成功后在会话内标记 `webRecorded`，退出网页时不再弹「鹿了没」半窗。仅当网页确实加载成功且本会话未通过快捷起飞记录过，退出时才询问。
- **快捷起飞 / 退出记录起飞固定时长**：由网页停留时长换算（向上取整到分钟，至少 1 分钟），记录半窗内「飞了多久」只读展示「停留 X 分钟 · 已固定」，不再给时长 Chip 选择。
- **快捷起飞记录具体网址**：`RecordSheet` 新增 `initUrl / fixedDur`，路线区固定展示当前页面完整网址（两行省略）与站点域名，不再显示路线输入框与快捷 Chip；`site` 仍取域名以兼容路线统计 / 图标 / 目的地推荐，`url` 保存完整地址（截断 240 字）。
- **日志与登机牌展示网址**：日志卡路线胶囊优先显示完整网址（单行省略、最大宽度限制），日志搜索同时匹配 `url`；登机牌详情新增「网址」块（两行省略）。编辑已有记录或手动改路线时清空 `url`，避免旧网址残留。
- 旧数据兼容：安卓 `@Serializable` 默认值、鸿蒙 `normalize()` 补 `url = ''`。

### 应用内网页加载失败提示（双端）

- 安卓 `WebLayer` 重写 `WebViewClient` 主框架错误回调（`onReceivedError` / `onReceivedHttpError` ≥400），鸿蒙 `Web` 绑定 `onErrorReceive` / `onHttpErrorReceive`（仅主框架）。
- 失败时覆盖黑色占位层（淡入 + 缩放进入）：`paperplane` 纸飞机图标（与右上角实心 `airplane` 区分；安卓 `MiniIcon` 新增 `paperplane` 描边路径，鸿蒙用系统符号 `sys.symbol.paperplane`）+ 「飞机迷失方向了」+ 说明文案 + 「重新加载」按钮（重试当前 URL / `refresh`）。
- `onPageFinished` / `onPageEnd` 仅在未失败时置 `webLoaded`，失败退出不误弹「鹿了没」。

### 隐私板块整合（双端）

- 新增 `PrivacySheet.kt` / `PrivacySheet.ets`：口令开关（`Profile.passOn` + 新 `lockEnabled()`）、设置 / 修改口令、启动计算器外壳、提示音与震动四项集中管理；首次开启口令但尚未设置时自动走「设一个口令」流程，成功后顺带打开。
- 「我的」页移除「解锁口令」行、计算器外壳与提示音开关，新增「隐私 · 口令 · 计算器外壳 · 提示音与震动」入口。
- 安卓 `MainActivity` 与鸿蒙 `boot()` / `onPageHide` 改用 `lockEnabled()` 决定是否进入 / 返回锁屏，关闭口令开关后不再验证。

### 二次滑动按钮动画（双端）

- 安卓 `SwipeCard`、`SitesScreen.SiteRow`：已展开后再次滑到位（armed）时，对应编辑 / 删除按钮弹簧放大到 1.14，图标 ±12° 来回摆动两轮后回正；鸿蒙 `LogView.LogRow`、`SitesView.SiteRow` 用 `animateTo` 逐帧摆动 + 按钮 `scale` 1.14，语义一致。
- 二次到位震动由 `vibrate(12)` 改为 `haptic('armed')`（短促双段），收起 / 取消时复位 armed 状态与旋转角度。

### 新应用图标（双端）

- 按新素材（深绿鹿头 + 米色飘带，源图 1404×1517）重新居中排版：抠除米白底、按主体包围盒居中，圆角底保持 20% 圆角。
- 安卓：`mipmap-*` 各密度 `ic_launcher.png`（米白底 `#FFFBF8` + 居中鹿头，主体高约 76%）、`ic_launcher_fg.png`（透明底，主体高约 58.5% 居中）、四套涂装位图改为渐变底 + 浅色鹿（新增 `ic_launcher_<skin>_fg.png` 并更新 `mipmap-anydpi-v26` 涂装 XML 引用）；默认自适应背景 `ic_launcher_bg.xml` 改纯色 `#FFFBF8`。
- 鸿蒙：`AppScope` 与 `entry` 两处 `app_icon.webp`（512 圆角米白底）、`background.webp`（1024 纯色 `#FFFBF8`）、`foreground.webp`（1024 透明底居中主体）全部替换，`layered_image.json` 不变。

### 触感反馈体系（双端）

- `Profile.sound`（界面标签改为「提示音与震动」）统一控制提示音与全部震动：开关关闭时 `vibrate` / `haptic` 直接返回。
- 新增分级震动 `haptic(kind)`（安卓 `UiFeedback.kt`、鸿蒙 `Data.ets`）：`tap`、`select`、`armed`、`success`、`warn`、`error`、`delete`；多段震动 Android 用 `Handler.postDelayed`、鸿蒙用 `setTimeout` 拼接。
- 接入点：解锁成功 / 失败、新手指引完成 / 口令不一致、记录保存、删除记录 / 清空数据 / 删除路线、确认弹窗（warn）、开关切换、登机牌点亮、隐私页操作。

### 登机牌精简（双端）

- 删除「显示时间」「换个登机口」两个 Chip 及 `hideTime` / `reroll` 相关状态与逻辑；登机牌固定显示记录时间与保存的目的地 / 登机口。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 通过（14/14，补 `passOn` / `url` 往返与旧数据迁移断言，并修复成就测试对运行当天是否为工作日的隐含依赖）。
- `assembleRelease` 成功：`dist/deerly-v2.1.11.apk`（versionCode 221 / versionName 2.1.11，MD5 `430d3d95…`），签名证书 SHA-256 `c007b47a…` 与旧版一致。
- `bash deerly/build-hap.sh` ArkTS 编译通过：`dist/deerly-harmony-v2.1.11-unsigned.hap`（MD5 `7e7686b7…`，versionName 2.1.11 / versionCode 221）；`dist/` 中 2.1.10 产物未被覆盖。
- 无真机连接（`adb devices` 为空），网页失败页、触感节奏、图标在桌面上的实际观感需真机确认。

## [2.1.10] - 2026-12-24

### 半窗弹出 / 收回动画自检与补齐（双端）

逐个核对了双端 15 类浮层（`record / trip / trash / growth / gallery / destinations / challenges / result / day / skins / data / achievements / report`、`tx` 文本确认输入层、`addSite` 路线编辑、`web` 网页层）的打开、× 关闭、遮罩、系统返回、底部按钮与内部跳转路径，补齐此前缺失或不对称的动画：

- **半窗之间直接切换**（记录保存 → 登机牌、日历 / 相册 / 目的地 → 登机牌、鹿了没 → 记录、网页飞机 → 记录）：双端新增 `swapOv(name, before)`——旧半窗先完整收回（安卓 220ms / 鸿蒙 200ms）再弹出新半窗（340ms）；`before` 中的状态写入延后到旧半窗收回后执行，避免旧半窗退场时内容闪变。安卓此前 `SheetLayer` 的 `Animatable` 不随半窗切换重置，这类跳转新旧半窗都没有动画；鸿蒙此前旧半窗瞬间消失。
- **添加 / 编辑路线半窗 `addSite`**：进出场动画上移到 `MainStage` / `Index.ets` 统一驱动（安卓 `addSiteIn` + `LaunchedEffect(inAnim)`，鸿蒙 `@State addSiteIn` + `animateTo`）。此前系统返回键直接 `addSiteOpen = false` 没有收回动画（只有 × 有），现在 ×、遮罩、保存、返回键全部走同一套 `closeAddSite()` 动画。
- **网页层（`web`）**：安卓 `closeWeb()` 卸载延时 200 → 220ms，避免早于退场动画结束；双端右上角 × 与飞机按钮补上按压缩放反馈（0.88 / 0.92，120ms），与 `SheetHead` 一致。
- **文本 / 输入层（`tx`）**：口令修改的三步切换（`passOld → passNew → passAgain`）双端由 `closeTxNow()` 立即关改为 `closeTx()` 带动画收回、间隔 140 → 250/260ms 后再弹出下一步输入；`openTx` 的入场延时回调加序号保护。
- **收回时序与竞态**：安卓 `closeOv / closeTx` 卸载延时 220 → 240ms（略长于 220ms 退场动画，保证播完再卸载）；鸿蒙为 `ov / tx / addSite` 增加切换序号（`ovSeq / txSeq / addSiteSeq`），动画或延时回调回来时若已切换目标则放弃，避免误关 / 误开新半窗；安卓 `swapOv / openTx / openAddSite` 同样按 token 校验。
- **鸿蒙此前缺入场动画的两处**：网页飞机直接叠记录半窗（`quickRecordFromWeb`）与日志页编辑记录（`openRecEdit`）此前直接置 `ovIn = true`，新建节点无入场动画；改为 `ovIn = false` 后下一帧 `animateTo` 入场，与安卓一致。
- **退场内容闪变**：`trip` 半窗「还没鹿 / 鹿了没 → 记录」不再在收回前清空 `tripSite`，改为收回完成（或切换后）再清，退场过程中标题不再闪空。
- 其余半窗（`trash / growth / gallery / destinations / challenges / result / day / skins / data / achievements / report / tx / web`）的 × / 遮罩 / 返回键原本就共用同一个带动画的关闭函数，核对后保持不动。

### 安卓口令界面浅色瑕疵修复与观感对齐鸿蒙

- **数字键背后的「正八边形块」**：`Bits.kt` `PadKey` 原用 `drawBehind + drawRoundRect` 手绘描边，圆角半径取 `size.minDimension / 2f`（整键一半），而路径已内缩 1dp、尺寸小于整键，圆角半径超出路径一半，浅色下描边在圆角处呈现多边形块；同时阴影硬编码 `Color.Black.copy(alpha = 0.42f)`，浅色背景上黑得突兀（鸿蒙用 `cShadow(0.42)` 白天自动减淡为 16%）。现改为 `drawCircle` + `radius = 半键宽 - 半个描边` 画正圆细边（保留上亮下暗渐变 0.22 / 0.09 / 0.07），阴影改用 `DeerColors.shadow(0.42f)`，与鸿蒙白天 / 黑夜强度一致。
- **口令圆点点亮动画**：`PinDots` 补上每颗圆点 180ms `EaseOut` 的点亮光晕放大 + 淡入（对应鸿蒙 `Circle.animation(180)`），此前安卓是瞬间出现。
- 其余键帽尺寸 / 间距 / 按压缩放（0.93，90ms）、退格键 ghost 样式原本已与鸿蒙一致，未改。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 通过（14/14）；`assembleRelease` 成功；`dist/deerly-v2.1.10.apk`（versionCode 220 / versionName 2.1.10，MD5 `2f30de4e…`）签名证书 SHA-256 `c007b47a…` 与旧版一致。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 `dist/deerly-harmony-v2.1.10-unsigned.hap`（MD5 `cfe38830…`）；`dist/deerly-harmony-v2.1.9-unsigned.hap`（`7604299c…`）与 `dist/deerly-v2.1.9.apk` 未被覆盖。
- 无真机连接（`adb devices` 为空），半窗动画与口令界面的实际观感需真机确认。

### 版本

- Android versionCode 220 / versionName 2.1.10；鸿蒙 versionCode 220 / versionName 2.1.10（双端同号）。

## [2.1.9] - 2026-12-24

### 代码结构整理（双端，不改变功能与视觉）

- **安卓 · 未使用 import**：清理 19 个文件里已无引用的导入（`LockScreen` 12 处、`TripSheet` 6 处、`TextSheet` 4 处，及其余 `Bits / Sheet / HomeScreen / LogScreen / MeScreen / SitesScreen / WebLayer / AchBanner 相关 / AddSiteSheet / CollectionSheets / DataSheet / DaySheet / RecordSheet / ReportSheet / ResultSheet / MainActivity`），删除整段死导入 `C_CARD / C_CARD2 / C_SHEET` 等。
- **安卓 · 死代码**：`Data.kt` 删除已无任何引用的旧主题常量 `C_CARD / C_CARD2 / C_TXT2 / C_TXT3 / C_SEP / C_RED / C_RED_INK / C_INPUT_BG / C_SHEET`（保留仍在用的 `C_DANGER`）、无调用者的 `accent() / accentInk() / accentSoft() / accentDeep() / accentA()` 与 `faviconUrl`（界面统一走 `Theme.kt` 的 `accentColor()` 等与各自 URL 拼接）。
- **安卓 · 去重**：目的地收集卡片的日夜渐变表 `DEST_ART_DAY / DEST_ART` 从 `CollectionSheets.kt` 移入 `Data.kt`（与 `LOG_ART` 同处统一管理）；成就图标映射 `achIcon` 从 `AchievementsSheet.kt` 与 `AchBanner.kt` 的两份副本合并为 `Bits.kt` 一份。
- **鸿蒙 · 未使用 import**：清理 `Index`（`SKINS`）、`CollectionSheets`（`flightDays`）、`LockView`（`cInputBg / palette / accent / accentA`）、`LogView`（`accentSoft / cGold`）、`MeView`（`toast`）、`OnboardView`（`palette`）、`ReportSheet`（`cTxt3`）；清理后全仓无未使用导入。
- **鸿蒙 · 死代码**：`Data.ets` 删除同批无引用的 `C_*` 常量（保留 `C_DANGER`）与 `faviconUrl`。
- **鸿蒙 · 去重**：`Bg.ets / HomeView.ets / SkinsSheet.ets` 三份完全相同的 `#RRGGBB → rgba(...,0)` 透明渐变辅助函数统一为 `Data.ets` 导出的 `fadeOf(hex)`；`DestinationsSheet.colors()` 的日夜渐变字面量收归 `Data.ets` 的 `DEST_ART_DAY / DEST_ART`；`Bits.ets` 新增共用 `DragBar` 抓手组件，`AchievementsSheet / DataSheet / DaySheet / ReportSheet / ResultSheet / SkinsSheet / TextSheet / TrashSheet / TripSheet` 9 个底部弹层统一复用，删掉 9 份重复的抓手代码（外观声明完全一致）。
- 无交互逻辑、布局与配色变化：仅删除无引用代码、合并重复实现、色板常量集中定义；ArkUI 手势/动画/主题刷新逻辑未动。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 通过（14/14）；`assembleRelease` 成功；`dist/deerly-v2.1.9.apk`（versionCode 219 / versionName 2.1.9，MD5 `33c75022…`）签名证书 SHA-256 `c007b47a…` 与旧版一致。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 `dist/deerly-harmony-v2.1.9-unsigned.hap`（MD5 `7604299c…`）；`dist/deerly-harmony-v2.1.8-unsigned.hap` 未被覆盖。
- 复扫双端 `.kt / .ets` 无未使用 import、无残留重复的 `fade` 函数与抓手代码；真机观感仍待确认（本次未改视觉，预期与 2.1.8 一致）。

### 版本

- Android versionCode 219 / versionName 2.1.9；鸿蒙 versionCode 219 / versionName 2.1.9（双端同号）。

## [2.1.8] - 2026-12-24

### 键盘弹出时 Dock 不再跟着上移（双端）

- **安卓**：`MainStage.kt` 主容器去掉整体 `.imePadding()`（此前它同时包住页面与 `Dock`，搜索框聚焦时 Dock 被输入法一起顶起）。改为只在日志页 `LogScreen` 外层按需加 `imePadding`（且仅当 `ov / txOpen / addSiteOpen / webOpen` 均关闭时，避免弹层输入时背景页面在遮罩下跳动）；`Dock` 保持在屏幕底部（被输入法覆盖），各弹层、锁屏、引导页原有 IME 避让逻辑不变。
- **鸿蒙**：`Index.ets` 主内容容器不再对 `stage === 'main'` 使用 `kbHeight` 收底，只保留 `safeBottom`，含 `HdsTabs` Dock 的主界面不再被顶起；`LogView.ets` 绑定 `kbHeight`，滚动区底部留白改为 `Math.max(100, kbHeight + 16)`，搜索时列表仍可滚到键盘上方。未解锁页与引导页保持原有 `Math.max(safeBottom, kbHeight)` 避让，弹层 / 网页层不受影响。

### 配色重设计（学习 Apple HIG 系统色与配色逻辑，双端同步）

- **主题令牌**：双端 `DeerColors` / `Data.ets` 令牌整体换成 iOS 系统灰阶与标签色——黑夜 `#1C1C1E` / `#2C2C2E` / `#3A3A3C` 卡片、`secondaryLabel` 60% / `tertiaryLabel` 30% 文字、`separator`；白天 `#FFFFFF` / `#F2F2F7` / `#E5E5EA` 卡片、`rgba(60,60,67,0.6)` 文字、`#F5F5F7` 弹层；`OnArt / OnArt2 / overlay / shadow` 白天改为中性近黑，去掉此前的墨绿 / 米黄偏色。
- **涂装调色板**：4 套皮肤（苔藓 / 极光 / 汤圆 / 霓虹）× 日夜共 8 套 `PALETTES` / `DAY_PALETTES` 重写。背景改为近纯黑（夜）/ 近白（日）只带一层极轻的涂装色晕，涂装区分交给 Apple 系统色强调色（green / blue / orange / purple / pink / cyan / yellow / indigo）与 hero / art 渐变；日间 hero 改为低饱和粉彩。
- **背景**：`Bg.ets` / `Bg.kt` 去掉黑夜渐变末端叠 `l1` 的彩色收尾，色块透明度整体下调（夜 0.22–0.26、日 0.17–0.20），背景更克制。
- **首页与瓷砖**：首页 hero 水印 / 药丸 / 播放按钮、统计卡图标与徽章、四块瓷砖（鹿角成长 / 鹿相册 / 目的地 / 每周挑战）、路线瓷砖、登机牌瓷砖阴影、鹿角徽章配色统一换成系统色系；安卓统计卡底色统一为 `Card2` 与鸿蒙对齐；`LOG_ART` / `LOG_ART_DAY`（日志缩略图）、目的地收集卡、挑战完成态进度与卡片、日历热力点（红 / 橙 / 绿）、站点蓝标签、搜索框填充、周航迹卡渐变全部对齐新色板。
- **清理**：`SkinsSheet.ets` 涂装预览高光改从 `paletteById` 取色，删掉硬编码；`ReportSheet / TrashSheet` 信息卡渐变改用主题强调色；`Index` 占位 / 小组件粉红统一为 systemPink `#FF375F`。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 通过；`assembleRelease` 成功；`dist/deerly-v2.1.8.apk`（versionCode 218 / versionName 2.1.8，MD5 `eb709272…`）签名证书 SHA-256 `c007b47a…` 与旧版一致。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 `dist/deerly-harmony-v2.1.8-unsigned.hap`（MD5 `0cb6130d…`）。
- 已用无头浏览器按新色板渲染四套涂装日夜预览确认整体观感；本机无连接设备，真机仍需确认：双端日志页搜索框聚焦弹出输入法时 Dock 留在原地不随键盘上移；四套涂装在白天 / 黑夜下的实际观感。

### 版本

- Android versionCode 218 / versionName 2.1.8；鸿蒙 versionCode 218 / versionName 2.1.8（双端同号）。

## [2.1.7] - 2026-12-23

### 鸿蒙端修复

- **点击「提示音 / 启动计算器外壳」时 Dock 从顶部闪到底部**：v2.1.6 的 `dockStyle()` 内部读取 `isDay(this.rev)`，让 `barFloatingStyle` 属性依赖了每次保存都会自增的 `rev`。切换这两个开关会调用 `save() → touch() → rev++`，导致整个悬浮栏样式被重新设置，HDS 重放悬浮栏定位动画。修复：`Index.ets` 新增 `@State dockDay`（启动读档后与 `onRev()` 中同步 `isDay()`），把白天 / 黑夜两套 `HdsTabsFloatingStyle` 缓存为 `dockStyleDay` / `dockStyleNight`，`dockStyle()` 只读取 `dockDay`；这样普通保存不再让 `barFloatingStyle` 变脏，只有真正切换白天 / 黑夜时才更新 `gradientMask`，Dock 不再闪动。

### 安卓端排查结论（无需改动）

- 逐项检查了 `MeScreen.kt` 的 `SwitchRow` → `db().profile.shell/sound` → `save()` → `syncRev()` 链路与 `MainStage.kt` / `Dock.kt`：安卓端保存后仅递增 `uiRev` 触发 Compose 重组，`Dock` 节点与 `remember` 状态保持，入场动画只在 `LaunchedEffect(Unit)` 执行一次，`DockTab` 的按压缩放只跟随 `isPressed`，不会因重组重播；开关本身只有 Material3 `Switch` 的滑块动画。未发现与鸿蒙端同类的 Dock 闪动 / 跳位问题。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 通过；`assembleRelease` 成功；`dist/deerly-v2.1.7.apk`（versionCode 217 / versionName 2.1.7，MD5 `53eaf694…`）签名证书 SHA-256 `c007b47a…` 与旧版一致（安卓端代码无改动，仅同步版本号）。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 `dist/deerly-harmony-v2.1.7-unsigned.hap`（MD5 `3c78244f…`）。
- 本机无连接设备，真机仍需确认：鸿蒙「我的」页连续点击「提示音」「启动计算器外壳」时 Dock 不再闪动；切换涂装页白天 / 黑夜时 Dock 底部蒙层仍立即随主题更新。

### 版本

- Android versionCode 217 / versionName 2.1.7；鸿蒙 versionCode 217 / versionName 2.1.7（双端同号）。

## [2.1.6] - 2026-12-23

### 鸿蒙端修复

- **Dock 风格还原为 v2.0.0 的液态玻璃悬浮栏**：v2.1.4 把 `barFloatingStyle` 改成了 `MaterialType.NONE` + 自定义纯色胶囊 + `barBackgroundColor` / `barBackgroundBlurStyle`，导致胶囊失去 v2.0.0 的 HDS 自适应玻璃质感与手指触碰光效，并且整条底部栏被额外染色。现在恢复 v2.0.0 的 `systemMaterialEffect: { materialType: ADAPTIVE, materialLevel: ADAPTIVE }`，移除 `barBackgroundColor`、`barBackgroundBlurStyle` 与自定义 `lightColor`，白天 / 黑夜统一保持同一套玻璃胶囊与触碰光效。
- **屏幕最底部导航条区域出现黑色横带**：`EntryAbility` 固定为系统深色模式，HDS 悬浮栏默认的背板蒙层（`gradientMask`）在深色模式下是 `#99000000`，黑夜背景上不明显，切到白天浅色背景后就在底部形成一整条黑带。现在按应用内主题设置 `gradientMask`：白天使用全透明蒙层 `#00000000`（高度 92），黑夜保持默认 `#99000000`，不再出现黑色横带，夜间观感与 v2.0.0 一致。
- 移除 v2.1.4 引入、现已不再使用的 `Data.ets` 令牌 `cDockBg` / `cDockLight`。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 通过；`assembleRelease` 成功；`dist/deerly-v2.1.6.apk`（versionCode 216 / versionName 2.1.6，MD5 `d325c0ea…`）签名证书 SHA-256 `c007b47a…` 与旧版一致（安卓端本版仅同步版本号，Dock 白天去阴影等 v2.1.5 改动保持不变）。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 `dist/deerly-harmony-v2.1.6-unsigned.hap`（MD5 `66187148…`）。
- 本机无连接设备，真机仍需确认：鸿蒙白天 / 黑夜下 Dock 胶囊均为 v2.0.0 的玻璃质感且手指按下有光效；白天模式屏幕最底部导航条区域不再有黑色横带；夜间底部与 v2.0.0 一致。

### 版本

- Android versionCode 216 / versionName 2.1.6；鸿蒙 versionCode 216 / versionName 2.1.6（双端同号）。

## [2.1.5] - 2026-12-23

### 安卓端修复

- **白天模式 Dock 栏底部阴影**：`Dock.kt` 原来无条件调用 `.shadow(22.dp, ...)`，白天模式下白色胶囊下方仍有一圈投影。改为仅在黑夜模式绘制阴影（`dayMode == false` 时保留原 22dp 深色投影），白天模式跳过 `.shadow`，胶囊位置、高度、圆角、描边、内边距与点击 / 缩放动效均保持不变。

### 代码清理与优化

- **安卓 `Dock.kt`**：`RoundedCornerShape` 提为文件级常量 `DOCK_SHAPE` / `DOCK_TAB_SHAPE` 复用；阴影颜色只取一次 `DeerColors.shadow(0.72f)`；`DockTab` 选中 / 未选中的文字、底色、描边由多层嵌套三元表达式改为 `when` 分支，可读性更好且逻辑等价。
- **鸿蒙 `PinPad` 公用组件**：`OnboardView.ets` 与 `LockView.ets` 各自维护一份相同的 4×3 口令键盘构建代码与行数据，抽取为 `Bits.ets` 的 `PinPad`（参数 `padWidth` / `keySize` / `onTap`），两处改为直接复用，尺寸计算保持原值、视觉与交互不变；顺带删除两处不再使用的 `PadKey` 导入与 `padRows` 字段。
- **鸿蒙 `OnboardView.ets` 滚动位置修复**：口令步骤禁用滚动交互后，若从上一步继承了非零滚动偏移将无法划回顶部；新增 `Scroller` 并在 `goStep()` 切换步骤时 `scrollEdge(Edge.Top)` 回到顶部。
- **鸿蒙 Dock 主题令牌收归 `Data.ets`**：新增 `cDockBg(_rev?)` / `cDockLight(_rev?)`，`Index.ets` 移除本地 `dockBg()` 与 `isDay` 导入，统一通过主题令牌取值；修正 `cGold` 上方错放在 `cOverlay` 的注释。
- **移除死代码**：删除 `Bits.ets` 中自接入 HDS Dock 后已不再被引用的旧 `TabItem` 组件（41 行）。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 通过；`assembleRelease` 成功；`dist/deerly-v2.1.5.apk`（versionCode 215 / versionName 2.1.5，MD5 `e8341f14…`）签名证书 SHA-256 `c007b47a…` 与旧版一致。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 `dist/deerly-harmony-v2.1.5-unsigned.hap`（MD5 `8b27740d…`）。
- 本机无连接设备，真机仍需确认：安卓白天模式 Dock 胶囊下方无投影、夜间仍有原投影；鸿蒙引导设口令页与解锁页键盘尺寸 / 点击 / 按下态与之前一致，切换引导步骤后页面从顶部开始显示。

### 版本

- Android versionCode 215 / versionName 2.1.5；鸿蒙 versionCode 215 / versionName 2.1.5（双端同号）。

## [2.1.4] - 2026-12-23

> **⚠️ 已被取代**：Dock 关闭系统材质改纯色胶囊的方案丢失了 HDS 液态玻璃质感，v2.1.6 已撤回并还原 v2.0.0 的 ADAPTIVE 材质；v2.1.7 修复由此暴露的 Dock 闪动。鸿蒙 Dock 以 v2.1.6 + v2.1.7 为准；本条的口令页禁滑修复仍有效。

### 鸿蒙端修复

- **鸿蒙 Dock 栏在白天模式下变成黑夜**：`EntryAbility.onCreate` 固定调用 `setColorMode(COLOR_MODE_DARK)`，而底部悬浮 Dock（`HdsTabs.barFloatingStyle`）使用的是跟随系统深浅色的 HDS 自适应材质（`MaterialType.ADAPTIVE`），因此无论应用内切到白天还是黑夜，系统材质始终渲染成深色玻璃胶囊，白天模式下看起来就是一条黑底。改为在 `Index.ets` 关闭系统材质（`MaterialType.NONE`），用应用内主题令牌 `isDay(this.rev)` 控制胶囊底色（白天暖白半透明 `rgba(255,253,248,0.72)`、黑夜深色玻璃 `rgba(44,44,48,0.62)`），配合 `barBackgroundBlurStyle(BlurStyle.Thin)` 轻磨砂与随主题变化的 `lightColor` 光效色，切日夜后 Dock 立即跟随刷新，始终保持透明玻璃观感。
- **鸿蒙口令界面（引导流程「设一个 4 位口令」）可以上下滑动**：`OnboardView.ets` 的整个引导页包在 `Scroll` 里并开启了 `EdgeEffect.Spring`，口令步骤的数字键盘占满整屏，手指在键盘上拖动或误触时整页会跟着回弹滑动。改为口令步骤（`step === 2`）禁用滚动交互（`enableScrollInteraction(this.step !== 2)`）并关闭回弹（`EdgeEffect.None`），第 1 步（18+ 说明）与第 3 步（称呼输入）仍可正常滚动。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 通过；`assembleRelease` 成功；`dist/deerly-v2.1.4.apk`（versionCode 214 / versionName 2.1.4，MD5 `18ea03f9…`）签名证书 SHA-256 `c007b47a…` 与旧版一致（安卓端本版仅同步版本号）。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 `dist/deerly-harmony-v2.1.4-unsigned.hap`（MD5 `db297bb2…`）。
- 本机无连接设备，真机仍需确认：鸿蒙白天 / 黑夜模式及系统深浅色下 Dock 胶囊始终为半透明玻璃质感、不再出现黑底；引导流程设口令页在键盘区域拖动不再整页滑动，其他引导步骤仍可滚动；Dock 选中态图标 / 文字在两种主题下清晰可辨。

### 版本

- Android versionCode 214 / versionName 2.1.4；鸿蒙 versionCode 214 / versionName 2.1.4（双端同号）。

## [2.1.3] - 2026-12-23

### 主题显示修复（双端）

- **安卓「启动计算器外壳 / 提示音」开关白天仍为黑色**：`Widgets.kt` 的 `AppSwitch` 原来写死夜间配色（关闭态轨道 `#39393D`、圆点 `#E5E5EA`，开启态轨道用深色 `accent`）。改为读取 `dayMode` 动态配色：白天开启态轨道用明亮 `accentSoft`、关闭态用浅墨轨道 `DeerColors.overlay(0.28f)` + 白色圆点；夜间保持原样。
- **安卓冷启动白天模式仍出现夜间深色元素**：`DeerStore.init` 读档后没有回调 `onSaved()`，`Theme.dayMode` 停留在默认 `false`，导致 `DeerColors` 全部返回夜间值（卡片 `#1C1C1E` 等），直到下一次 `save()` 才恢复。改为读档后立即同步一次（`syncRev → syncDayMode`），并让 `Bg.kt`、`Bits.kt`（`DeerMark`）、`LogScreen.kt` 直接订阅 `dayMode` 状态，切换主题后背景色块 / 徽标 / 站点标签立即重绘。
- **鸿蒙开关未启用时看不到圆点**：`MeView.ets` 的 `MeSwitchRow` 只设了 `selectedColor`，关闭态圆点与轨道走系统默认，在白色卡片上白点几乎不可见。补上 `switchStyle({ pointColor: '#FFFFFF', unselectedColor: cOverlay(0.28, this.rev) })`，开启态白天用 `accentSoft`、夜间用 `accent`。
- **切换白天 / 黑夜后色块不立即随主题更新（鸿蒙为主，双端检查）**：ArkUI 属性更新按元素追踪状态依赖，`isDay()` / `cTxt()` 等令牌读取的是普通全局 `store.day`，`@Builder` 按值传入的颜色也不会随 `rev` 刷新，导致背景四颗环境色块、首页四张瓷砖、统计卡底色与图标徽章、各页静态文字在切主题后停在旧配色。修复：
  - `Data.ets` 全部主题令牌（`isDay / cTxt / cTxt2 / cTxt3 / cTxtA / cCard / cCard2 / cCardDown / cSheet / cSep / cInputBg / cGold / cOverlay / cOnArt / cOnArt2 / cShadow / markArt / logArtOf`）增加可选 `_rev` 参数；
  - 全部视图 / 页面中的令牌调用统一传入 `this.rev`（让每个属性表达式直接依赖 `rev` 状态），并给 `PadKey / GhostBtn / SiteIcon / GallerySheet / DestinationsSheet / CalcKey / ResultSheet / TripSheet` 补上 `@StorageLink('rev')`；
  - `Bg.ets` 色块改为在 `@Builder` 内按序号读取 `palette(this.rev)` / `isDay(this.rev)`；`HomeView.ets` 统计卡改为在 Builder 内按图标现算数值、配色与徽章（顺带修复数据变化后统计卡文字不刷新），瓷砖副标题同样内部现取；`SkinsSheet.artOf` 读取 `rev` 让涂装预览随日夜刷新。

### 验证场景与预期表现

| 端 | 场景 | 预期 |
| --- | --- | --- |
| 安卓 | 白天模式，「启动计算器外壳 / 提示音」均开启 | 两个开关轨道为明亮强调色（随涂装），白色圆点清晰，不再黑轨道 |
| 安卓 | 白天模式，两个开关均关闭 | 轨道为浅灰、白色圆点清晰；夜间切回深灰轨道 + 浅灰圆点 |
| 安卓 | 白天模式杀进程重开 | 首页 / 我的 / 锁屏计算器等卡片为白色、文字深墨，不出现夜间黑卡片 |
| 安卓 | 任意页面从涂装页切白天 ↔ 黑夜 | 背景渐变与四颗色块、首页瓷砖、统计卡、Dock、开关立即变色，无需重进页面 |
| 鸿蒙 | 白天模式，两个开关均关闭 | 浅灰轨道 + 白色圆点清晰可见；开启后轨道变为明亮强调色 |
| 鸿蒙 | 黑夜模式，两个开关均关闭 / 开启 | 深灰轨道 + 白色圆点可见；开启后轨道为夜间强调色 |
| 鸿蒙 | 任意页面从涂装页切白天 ↔ 黑夜 | 背景四颗环境色块、首页 hero / 瓷砖 / 统计卡 / 徽章、各半窗与文字立即切换，不残留旧主题色块 |
| 双端 | 切换后不重启直接操作记录 / 开关 / 锁屏 | 功能与数据正常，颜色保持当前主题 |

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 14/14 通过；`assembleRelease` 成功；`dist/deerly-v2.1.3.apk`（versionCode 213 / versionName 2.1.3，MD5 `80e790ae…`）签名证书 SHA-256 `c007b47a…` 与旧版一致。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 `dist/deerly-harmony-v2.1.3-unsigned.hap`（MD5 `1f527597…`）。
- 本机无连接设备，真机仍需确认：安卓 / 鸿蒙开关在白天与黑夜下的开启 / 关闭对比度；冷启动白天模式无夜间深色残留；涂装页切换日夜后各页面色块立即更新。

### 版本

- Android versionCode 213 / versionName 2.1.3；鸿蒙 versionCode 213 / versionName 2.1.3（双端同号）。

## [2.1.2] - 2026-12-23

### 界面优化（安卓原生版）

- **白天模式 Dock 栏**：底部悬浮胶囊原来固定为深色玻璃底（`rgba(44,44,48,0.88)`），白天模式下与浅色界面割裂、未选中页签的深色文字几乎看不清。改为日间暖白磨砂胶囊（`rgba(255,253,248,0.92)`）+ 淡墨描边 + 柔和投影，选中页签改用强调色浅底药丸与强调墨色图标 / 文字，未选中页签用深墨次级色；夜间保持原样。
- **首页「鹿」字水印**：白天模式原来只有 12% 透明度的深绿，几乎看不见；提高到约 84% 不透明度的深墨绿（`#102E23`），与粉彩登机牌形成清晰对比；夜间仍为 95% 白色。
- **全局字体（白天 / 黑夜统一）**：参考远古 WebView 版的 `--serif`（宋体 / Noto Serif）风格，安卓原生端全局切换为 `FontFamily.Serif`（`Theme.AppFont`），通过根部 `LocalTextStyle` 注入，`DeerInput` 与引导页昵称输入框同步；数据导出等原本显式指定等宽字体的位置保持不变。字形更苍劲有力，两套模式一致。
- **「鹿角成长」图标重绘**：原细线鹿角 + 扁圆鹿头改为浅色圆形徽章 + 细描边，中央为实心鹿头剪影（双耳上挑、收窄吻部、镂空眼睛）与加粗对称鹿角主梁；Lv.2 / 4 / 7 各长出一支向上弯的角枝，Lv.10 顶部点亮四角星芒；白天深墨绿线条 + 白色徽章底，夜间亮白线条 + 半透明徽章底。
- **首页统计卡日间配色**：白天模式下「起飞天数 / 星尘 / 本周起飞」原来用偏暗的深绿与深金，显得发闷。改为与上方登机牌粉彩一致的明快色：起飞天数鲜绿 `#0FA36B`、星尘暖金 `#E08A0B`、本周起飞随涂装强调色（`accentSoft`）；卡片底色由米灰换成纯白，图标徽章底色同步提亮。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 14/14 通过；`assembleRelease` 成功；`dist/deerly-v2.1.2.apk`（versionCode 212 / versionName 2.1.2，MD5 `7140f6a0…`）签名证书 SHA-256 `c007b47a…` 与旧版一致。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 `dist/deerly-harmony-v2.1.2-unsigned.hap`（MD5 `56596d83…`；鸿蒙端代码本版未改动，仅同步版本号）。
- 本机无连接设备，真机仍需确认：白天模式 Dock 栏与选中 / 未选中页签的对比度；首页「鹿」字水印与统计卡配色观感；全局宋体风格在各页面的排版与换行；鹿角徽章各等级角枝数量与观感。

### 版本

- Android versionCode 212 / versionName 2.1.2；鸿蒙 versionCode 212 / versionName 2.1.2（双端同号）。

## [2.1.1] - 2026-12-23

### 修复与重做

- **鸿蒙涂装页「黑夜 / 白天」开关点不动**：与 v2.0.8 同源问题——`SkinsSheet.ets` 的 `@Builder modeOption(label, on, tap)` 按值传 `boolean`，点击后 `rev` 递增触发重绘，但 `on` 仍是首次构建时的旧值被立刻改回。改为独立子组件 `ModeOption`（`@Prop on` 接收状态），开关现在可以来回切换并立即整屏生效。
- **成长半窗去掉重复入口（双端）**：右上角只保留 ⓘ（点开等级总览），移除 × 关闭按钮；删除成长进度下方「查看全部 11 阶称号与条件」入口行（与 ⓘ 重复）。等级总览页内仍保留 × 返回成长半窗。
- **首页「鹿角成长」图标重做（双端）**：原白色鹿角 + 鹿头圆角块改为 Canvas 手绘徽章——柔和圆底 + 左右鹿角主梁 + 鹿头剪影，随等级在 Lv.2 / 4 / 7 各长出一对角枝、Lv.10 顶部加四角星芒；白天深墨绿线条 + 浅色圆底，黑夜亮白线条 + 半透明白圆底（鸿蒙 `HomeView.drawAntler` 与安卓 `HomeScreen.AntlerEmblem` 共用同一套 138×138 坐标）。
- **白天模式整套重新设计（双端）**：重写四套日间调色板（`DAY_PALETTES`）——底色改为暖米白 / 冰蓝 / 奶油杏 / 糖果紫的浅色纸感，`hero` / `art` / `l1–l4` 全部换成明亮粉彩渐变（不再出现深色块），强调色与 `accentInk` 改为浅底可读的深色；新增日间令牌 `cOnArt / cOnArt2 / cShadow`（安卓 `DeerColors.OnArt / OnArt2 / shadow`），以及 `markArt()`（品牌徽标 / 头像渐变）、`logArtOf()` + `LOG_ART_DAY`（日志缩略图亮色渐变）。
- **日间适配覆盖全部页面（双端）**：首页登机牌 hero（粉彩底 + 底部浅色提亮 + 深墨文字 / 浅色胶囊 / 深色播放按钮，去掉黑色压暗与重投影）、头像与品牌徽标、统计卡色调、四张「为你准备」瓷砖（鹿角成长 / 相册 / 目的地 / 挑战全部换日间亮色渐变 + 深色图标）；目的地收集卡片、每周挑战进度条、日志缩略图与日历热力字色、站点 / 路线标签蓝色、站点列表卡片底色、粘贴按钮、图片占位底色、登机牌星尘金色、涂装预览光晕、成就横幅投影等全部按日间令牌调整，修复白天模式下多处深色块与白字白底的问题。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 14/14 通过；`assembleRelease` 成功；`dist/deerly-v2.1.1.apk`（versionCode 211 / versionName 2.1.1，MD5 `09e1e8f9…`）签名证书 SHA-256 `c007b47a…` 与旧版一致。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 `dist/deerly-harmony-v2.1.1-unsigned.hap`（MD5 `2003097f…`）。
- 本机无连接设备，真机仍需确认：涂装页「黑夜 / 白天」开关可以来回点动并整屏立即切换；白天模式下首页 hero / 四张瓷砖 / 目的地卡片 / 日志与路线页无深色块、文字清晰；成长半窗右上角只有 ⓘ、无底部重复入口；首页鹿角徽章各等级角枝数量与观感。

### 版本

- Android versionCode 211 / versionName 2.1.1；鸿蒙 versionCode 211 / versionName 2.1.1（双端同号）。

## [2.1.0] - 2026-12-23

### 新增与优化

- **鹿角成长 · 11 阶等级系统（双端）**：称号套用斗破风 11 阶——鹿之气 / 鹿者 / 鹿师 / 大鹿师 / 鹿灵 / 鹿王 / 鹿皇 / 鹿宗 / 鹿尊 / 鹿圣 / 鹿帝，按累计起飞天数 0 / 3 / 7 / 14 / 30 / 60 / 100 / 150 / 220 / 300 / 365 晋升，每阶配一句原文微改梗句（如「鹿宗强者，恐怖如斯！」「鹿尊强者，竟然恐怖如斯！」「三十年河东，三十年河西，莫欺少年鹿穷！」）。`Data.ets` / `Data.kt` 新增 `GROWTH_LEVELS`，`growthInfo()` 增加 `quote` 与 `days`。成长半窗英雄卡展示当前称号、台词与距下一阶天数；右上角新增 ⓘ 按钮，卡片下方新增「查看全部 11 阶称号与条件」入口，点开等级总览：当前阶高亮、已解锁正常显示、未解锁置灰并标注「需 N 天」。
- **首页「鹿角成长」瓷砖换新图标（双端）**：原来的绿叶图标换成鹿角徽章——白色鹿角主角 + 鹿头，随等级在 Lv.2 / 4 / 7 / 10 各长出一对鹿角枝（`HomeView.tileArtGrowth` / `HomeScreen.AntlerEmblem`，两端坐标与配色一致）。
- **成就扩充到 42 个（双端）**：保留原 14 个，新增 28 个——不灭之握（单日 5 次）、贪狼之握（近 7 天 5 天有记录）、致命节奏（1 小时内 3 次）、芜湖起飞（累计 20 次）、身体被掏空（单日 4 次）、我真的一滴都没有了（单日 6 次）、一夜七次郎（单日 7 次，隐藏）、强撸灰飞烟灭（≤10 分钟累计 10 次）、贤者时间（目的地「贤者时间」3 次）、下次一定（目的地「明天再说」5 次）、月亮不睡我不睡（00:00–03:00 累计 10 次）、秃头小宝贝（00:00–05:00 累计 20 次）、早八人早八魂（05:00–08:00 累计 3 次）、时间管理大师（同日覆盖 3 个时段）、打工人打工魂（工作日 09:00–18:00 累计 5 次）、老司机（累计 30 次）、秋名山车神（收藏 20 个路线）、人在美国刚下飞机（添加 5 个路线）、我全都要（拥有 4 套涂装）、真香（恢复 1 个路线）、逐鹿中原（20 个不同目的地）、我命由我不由天（连续 30 天）、恐怖如斯（20 次 1 小时以上）、小作文（单条留言 ≥100 字）、铁杵磨成针（累计 200 次），以及斗罗梗「你已有取死之道」（回收站同时有 3 个被删路线）、「没有废物的武魂，只有废物的魂师」（累计起飞 30 天）、「复活吧，我的爱人！」（累计恢复 5 个路线）。隐藏成就未达成前显示「？？？」与锁定图标。`DB` 新增 `restored`（累计从回收站 / 反贤者恢复的路线数，`restoreSite` 成功时累加）与 `achReady` / `achSeen`（成就弹窗基线），旧数据读入时自动补默认值。
- **成就达成顶部弹窗（双端统一风格）**：数据修订号变化时 `syncAchievements()` 计算新解锁成就（首次只建立基线，不补弹旧成就；弹过的 id 记入 `achSeen` 并随数据持久化）。鸿蒙在 `Index.ets` 根页面仿 `toastLayer()` 自绘 `achLayer`（系统无现成的顶部横幅接口），安卓在 `AchBanner.kt` 手搓 `AchBannerHost()` 挂在 `DeerlyApp` 顶层。弹窗从状态栏下方滑入：强调色图标方块 + 「ACHIEVEMENT UNLOCKED · 成就达成」kicker + 成就名 + 条件，卡片底色 / 文字 / 描边全部走日夜令牌；展示 2.8 秒后滑出，同时解锁多条时按队列依次弹出。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 14/14 通过（更新成长 / 成就断言，新增隐藏成就、恢复计数与 `syncAchievements` 去重测试）；`assembleRelease` 成功；`dist/deerly-v2.1.0.apk`（versionCode 210 / versionName 2.1.0，MD5 `c48959ce…`）签名证书 SHA-256 `c007b47a…` 与旧版一致。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 `dist/deerly-harmony-v2.1.0-unsigned.hap`（MD5 `145dc14a…`）。
- 本机无连接设备，真机仍需确认：等级总览与成长半窗在白天 / 黑夜下的对比度；首页鹿角徽章各等级角枝数量与位置；记录后新成就顶部弹窗滑入 / 排队 / 自动收起；升级安装后首次打开不应补弹旧成就，新达成一条只弹一次。

### 版本

- Android versionCode 210 / versionName 2.1.0；鸿蒙 versionCode 210 / versionName 2.1.0（双端同号）。

## [2.0.9] - 2026-12-23

### 新增与优化

- **白天 / 黑夜模式（双端）**：入口放在「涂装」半窗顶部——「显示模式」一行，右侧「黑夜 / 白天」分段开关，点一下立即整屏切换并记住偏好（`DB.day`，随本地数据持久化，旧数据读入时默认黑夜）。四套涂装各配一套日间调色板：苔藓号暖米白纸感、极光号清透冰蓝、汤圆号奶油杏色、霓虹号淡紫粉雾，同时把强调色换成在浅底上对比更好的深色系；装饰性渐变（首页登机牌 hero、涂装预览 art、头像 / 瓷砖的 l2–l4）保持不变，白字仍清晰。新增动态色令牌：鸿蒙 `Data.ets` 的 `cTxt / cTxtA / cTxt2 / cTxt3 / cCard / cCard2 / cCardDown / cSheet / cSep / cInputBg / cGold / cOverlay`，安卓 `DeerColors` 对应改为动态 getter（`Txt / Txt2 / Txt3 / Card / Card2 / CardDown / Sheet / Gold / overlay`，`White` 别名指向 `Txt`），并用 Compose State 镜像 `dayMode` 让读取颜色的组件自动重组；背景层白天降低色块浓度、渐变终点改用浅色底；锁屏 / 计算器按键、底部 Dock、半窗、输入框、列表、空态等全部颜色接入令牌。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 14/14 通过；`assembleRelease` 成功；`dist/deerly-v2.0.9.apk`（versionCode 209 / versionName 2.0.9，MD5 `1c946345…`）签名证书 SHA-256 `c007b47a…` 与旧版一致。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 `dist/deerly-harmony-v2.0.9-unsigned.hap`（MD5 `0c72c547…`）。
- 本机无连接设备，真机仍需确认：涂装页切换白天 / 黑夜后各页面（首页、日志、路线、我的、各半窗、锁屏与计算器）文字对比度与卡片层次；四套涂装在白天的观感；杀掉重开后模式保持；切换后桌面图标区域 / 状态栏仍为深色文字由系统决定，不随应用内模式变化。

### 版本

- Android versionCode 209 / versionName 2.0.9；鸿蒙 versionCode 209 / versionName 2.0.9（双端同号）。

## [2.0.8] - 2026-12-22

### 修复

- **鸿蒙「我的」页两个开关点不动**：「启动计算器外壳」与「提示音」原来写在 `@Builder switchRow(title, on, last, change)` 里按值传 `boolean`。在 ArkUI 中 `@Builder` 的按值参数不会随状态刷新：点一下 `Toggle` 触发 `onChange` 改了数据并 `save()`，修订号 `rev` 递增导致 `MeView` 重绘，但 `Toggle` 收到的 `isOn` 仍是首次构建时的旧值，于是被立刻改回、看起来完全点不动。改为独立子组件 `MeSwitchRow`（`@Prop on` 接收状态、`@StorageLink('rev')` 取强调色），改完数据重绘后 `@Prop` 能同步到新值；同一文件里同样按值传参的 `MeInfoRow`（昵称 / 年龄 / 性别 / 解锁口令 / 涂装）一并改为子组件，顺带修复切涂装、改昵称后行内副标题不即时刷新的隐患。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 14/14 通过；`assembleRelease` 成功；`dist/deerly-v2.0.8.apk`（versionCode 208 / versionName 2.0.8，MD5 `f20a9e07…`）签名证书 SHA-256 `c007b47a…` 与旧版一致。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 `dist/deerly-harmony-v2.0.8-unsigned.hap`（MD5 `6d796f24…`）。
- 本机无连接设备，真机仍需确认：「我的」页「启动计算器外壳」「提示音」可以来回拨动、状态即刻保留，关闭外壳后再次解锁进入口令键盘，重新打开提示音开关有「叮」声；切涂装返回「我的」页行内涂装名同步更新。

### 版本

- Android versionCode 208 / versionName 2.0.8；鸿蒙 versionCode 208 / versionName 2.0.8（双端同号）。

## [2.0.7] - 2026-12-22

### 新增与优化

- **状态栏区域铺满（双端）**：主内容画布向上延伸至状态栏后面，背景环境色块连续透出；各页标题按状态栏高度内缩，与底部 Dock 的沉浸式处理一致。安卓新增 `statusBarTop()` 并接入首页 / 日志 / 路线 / 我的顶部留白；鸿蒙未解锁页仍保留避让，进入主界面后去掉顶部安全区并由四页各自按 `safeTop` 内缩。
- **「数据管理」二级半窗（双端）**：「我的」页原先一长列「导出数据（JSON）/ 导出到文件 / 从文件恢复 / 恢复自动备份 / 清空全部航迹」收进「数据管理」二级菜单，功能卡只留「数据管理」与「免责声明」；导出、恢复、清空成功后会同时关闭确认弹层与数据半窗。
- **四套涂装重新配色（双端）**：拉开四套主题的色相与明暗特色——苔藓号为墨绿林间 + 暖金阳光（主色暖金），极光号为极夜深蓝 + 青绿极光 + 紫罗兰，汤圆号为暖棕红 + 奶油橙 + 珊瑚粉，霓虹号为暗紫夜 + 霓虹粉 + 电光青；同时加强整屏环境色块并同步涂装卡预览光晕。

### 修复

- **启动 / 更新后涂装背景回到默认苔藓号**：鸿蒙 `initStore` 异步读档完成后立即 `touch()` 递增修订号，背景与各页按已保存涂装重绘，不再停在默认苔藓号；安卓 `DeerBg` 订阅 `uiRev` 并在修订号变化时重新取调色板，换装后背景即时更新。
- **左滑删除 / 右滑编辑手势统一为两次确认（双端）**：第一次滑动只滑开露出按钮，再沿同方向滑一次（露出后再滑 26dp，带震动提示）或直接点按钮才触发删除 / 编辑；从展开态反向滑回可取消。超出展开位置（76dp）后加入弹性阻尼（最多再拉出 18dp 并逐步变沉），不再硬邦邦地撞墙；鸿蒙拖动期间关闭过渡动画跟手、松手才 180ms 回弹；安卓修复未过阈值松手时因 `revealed` 未变化导致 `LaunchedEffect` 不触发、卡片卡在半路的 bug（双端 `SwipeCard` / `LogRow` / `SiteRow` 同步处理）。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 14/14 通过；`assembleRelease` 成功；`dist/deerly-v2.0.7.apk`（versionCode 207 / versionName 2.0.7，MD5 `a4ea00f2…`）签名证书 SHA-256 `c007b47a…` 与旧版一致。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 `dist/deerly-harmony-v2.0.7-unsigned.hap`（MD5 `52cc36ab…`）。
- 本机无连接设备，真机仍需确认：双端状态栏区域内容是否连续、标题不被状态栏遮挡；四套涂装的观感差异与环境色块强度；启动 / 换装后背景是否持久生效；日志与路线行左滑删除、右滑编辑的两次确认、阻尼与回弹手感。

### 版本

- Android versionCode 207 / versionName 2.0.7；鸿蒙 versionCode 207 / versionName 2.0.7（双端同号）。

## [2.0.6] - 2026-12-22

### 修复

- **安卓半窗沉浸导航栏适配**：底部半窗背景改为一直铺到屏幕最底边（覆盖手势条 / 三键导航栏 / 输入法所在区域），内容按 `max(navigationBars, ime)` 内缩；不再整块抬到导航栏上方、在面板底部露出一条遮罩。涉及全部 `SheetPanel` 半窗与添加 / 编辑路线面板。
- **首页统计卡色块统一（双端）**：「起飞天数 / 星尘 / 本周起飞」三张卡改为同一不透明底色 `#2C2C2E`，去掉随卡片尺寸变化的白色半透明渐变，避免透出背景环境色块导致三张卡深浅、色调不一。
- **主内容画布延伸到悬浮 Dock 下方（双端）**：移除安卓 `pageModifier` 与鸿蒙四个页签 Builder 底部 `88` 的截断，页面滚动区域铺到屏幕底边、Dock 悬浮在内容之上；各页滚动内容底部留白与路线页悬浮按钮位置按 Dock 高度及系统导航栏重新计算，「为你准备」瓷砖不再在 Dock 上方被硬切断。
- **安卓口令锁屏略微上移**：口令圆点页整体下移量由 `44dp` 调整为 `28dp`。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 14/14 通过；`assembleDebug`、`assembleRelease` 成功；`dist/deerly-v2.0.6.apk`（versionCode 206 / versionName 2.0.6，MD5 `019aaa4a…`）签名证书 SHA-256 `c007b47a…` 与旧版一致。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 `dist/deerly-harmony-v2.0.6-unsigned.hap`。
- 本机无连接设备，真机仍需确认：安卓半窗在全面屏手势 / 三键导航下的底部铺满与键盘避让；首页三张统计卡底色一致；双端首页 / 日志 / 路线 / 我的滚到 Dock 处内容连续不被截断；安卓口令页位置。

### 版本

- Android versionCode 206 / versionName 2.0.6；鸿蒙 versionCode 206 / versionName 2.0.6（双端同号）。

## [2.0.5] - 2026-12-22

### 优化

- **半窗右上角 × 去冗余**：底部已有「完成 / 知道了 / 取消 / 再想想 / 关闭」等明确出口的半窗，不再显示右上角 ×。涉及成就、鹿角成长、鹿相册、目的地、每周挑战、周报、登机牌、文本 / 确认弹层（双端各 8 处）。保留 × 的半窗为：起飞记录、添加 / 编辑路线（保存类表单，× 当取消）、某天日志、回收站（危险操作安全出口）、涂装（兑换操作）、「鹿了没」（此前已去）。

### 自检

- `bash deerly/build-native.sh assembleDebug` 成功；`bash deerly/build-hap.sh` ArkTS 编译通过。
- 本机无连接设备，真机确认各半窗关闭路径（点「完成」/「知道了」、点遮罩、返回键）是否顺畅。

### 版本

- Android versionCode 205 / versionName 2.0.5；鸿蒙 versionCode 205 / versionName 2.0.5。

## [2.0.4] - 2026-12-22

### 修复

- **网页上快捷起飞改为半窗叠在网页上**：点击应用内网页右上角飞机后，记录半窗直接叠在网页上方弹出，不再先退出网页；返回键先关半窗再处理网页历史。安卓 `WebLayer` 移入主容器并按需让出返回键（`backEnabled`），记录弹层 `zIndex` 在网页打开时抬到 60；鸿蒙把 `sheetLayer` 提到与 `webLayer` 同级并同样按需抬高 `zIndex`，`onBackPress` 优先关弹层。
- **路线标号统一为第一名样式**：起飞路线每个网址前的名次圆标都使用与第一名相同的主题渐变 + 白字，不再按名次分色。
- **左滑删除双次滑动**：安卓 `SwipeCard` 与 `SitesScreen` 行在拖动结束时先把动画值 `snapTo` 手指位置再放手，消除「回跳再前滑」的双次滑动；`pointerInput` 键去掉 `openSite/openEdit`，避免展开瞬间重建手势把一次滑动拆成两次。鸿蒙 `LogRow` / `SiteRow` 在 `onOpenChange` 里增加 `dragging` 守卫，手势进行中不回弹。
- **鸿蒙搜索聚焦动画**：去掉搜索框 `TextInput` 上会连带动画布局属性的 `.animation()`，聚焦描边改为即时切换，消除点击后的异常缩放感。
- **安卓图标与日历色块**：Dock「日志」选中态横线改为 `BlendMode.Clear` 挖空，不再写死背景色 `Color(26,26,28)`；铅笔图标重绘为更清晰的笔身 + 笔尖分界；MiniIcon 线宽 1.8→2.0 提升小尺寸可读性。日历「起飞次数」色块改为 1 次绿 / 2 次黄 / 3 次+ 红，透明度提到 0.22，与文案一致。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 通过；`assembleDebug` 成功。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 HAP。
- 本机无连接设备 / 模拟器，真机仍需确认：网页上半窗叠放与返回键顺序、路线标号观感、左右滑动手感（是否还有回跳）、鸿蒙搜索聚焦、图标与日历色块观感。

### 版本

- Android versionCode 204 / versionName 2.0.4；鸿蒙 versionCode 204 / versionName 2.0.4（双端同号）。

## [2.0.3] - 2026-12-22

### 新增

- **双端数据备份 / 恢复闭环**：
  - 数据层新增 `parseDb(raw)`（只解析校验不改当前数据，`v != 1` 或解析失败返回 null）与 `importDb(raw)`（解析成功后覆盖并落盘，`save()` / `saveAsync()` 失败时回滚内存）。
  - **自动备份两代滚动**：每次 `save()` / `saveAsync()` 成功后写 `deerly_auto_backup.json`，旧份滚动到 `deerly_auto_backup_prev.json`；只在真正落盘成功后才写备份，避免脏数据覆盖干净备份。
  - **安卓导出 / 导入**：`platform/Backup.kt` 负责 `writeToUri` / `readFromUri` 与自动备份滚动；`MainStage` 注册 `CreateDocument` / `OpenDocument` 活动结果，导出文件名 `deerly-backup-<yyyyMMdd-HHmm>.json`；「我的」页新增「导出到文件」「从文件恢复」「恢复自动备份」。导入前经确认弹层（「将覆盖当前全部记录、路线与设置，此操作不可撤销。」），失败提示「恢复失败，数据未改动」并回滚。
  - **鸿蒙导出 / 导入**：`picker.DocumentViewPicker`（`save()` / `select()`）+ `fileIo` 读写；`onTxOk("import")` 分支 `await importDb(raw)` 校验结果并回滚；`MeView` 同步新增四个按钮。自动备份路径为 `abilityCtx.filesDir` 下的两个 JSON 文件。
  - **兜底**：恢复自动备份时优先读最新一份，损坏时回退上一份。

- **鸿蒙桌面小组件（2×2「记一笔」）**：
  - `RecordFormAbility`（`FormExtensionAbility`）+ `ets/widget/pages/RecordForm.ets`（ArkTS 卡片 UI）+ `resources/base/profile/form_config.json`（`uiSyntax: "arkts"`，`src` 带 `.ets` 后缀）。
  - 卡片点击 `postCardAction('router', { abilityName: 'EntryAbility', params: { openRecord: '1' } })`；`EntryAbility.onCreate` / `onNewWant` 解析 want 参数后 `setPendingOpenRecord(true)`，`Index` 在 `enterMain()`（解锁后）与 `onPageShow()`（热启动）分别 `consumePendingOpenRecord()` 并打开记录面板；锁屏时不消费 pending 标志，等解锁后再弹。
  - 安卓端不做小组件（用户明确指示）。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 14/14 通过（含新增 `parseDbAndImportDbRestoreBackup`：解析失败 / 版本不符返回 null、导入成功覆盖、解析失败不覆盖、`persist` 失败回滚）；`assembleDebug` / `assembleRelease` 成功。
- `bash deerly/build-hap.sh` ArkTS 编译通过（修正 `form_config.json` 的 `src` 需带 `.ets` 后缀、`postCardAction` 双参签名、`writeSync`/`closeSync` 替代 `writeTextSync`、`Want` 从 `@kit.AbilityKit` 导入、`onCastToNormalForm`/`onUpdateForm` 参数类型），产出未签名 HAP。
- 本机无连接设备 / 模拟器，真机仍需确认：导出 / 导入文件选择器流程、自动备份恢复、桌面小组件添加与点击跳转、冷启动解锁后记录面板弹出。

### 版本

- Android versionCode 203 / versionName 2.0.3；鸿蒙 versionCode 203 / versionName 2.0.3（自本版起双端版本号对齐；未签名 HAP 需本地 DevEco 签名）。

## [2.0.2] - 2026-12-22

### 修复

- **编辑起飞路线保存状态一致性**：安卓 `Data.save()` 改为返回 `Boolean`，`DeerStore` 从 `apply()` 改为同步 `commit()`；鸿蒙新增 `saveAsync(): Promise<boolean>` 并 `await put/flush`；`AddSiteSheet` 双端仅在落盘成功后提示「已保存」，失败提示「保存失败，请重试」且保持弹层打开。删除 / 清空 / 资料 / 口令 / 涂装等写入同样校验落盘结果，失败回滚内存状态，避免「提示成功但数据没变」。
- **编辑改址到回收站地址**：`editSite()` 在旧址不是回收站 / 反贤者路线时，像 `addSite()` 一样把新址从 `trash/sage` 中恢复，避免编辑成功后新地址仍被 `siteStats()` 过滤；旧址本身在回收站时仍保留原有的迁移语义。新增单测 `editSiteToPreviouslyTrashedAddressRestoresIt`。
- **应用内跳转 VPN 不重复验证口令**：安卓 `AppState.suppressRelock()` 改为带 15 秒有效期的时间窗，`MainActivity` 的 `ON_STOP` 用 `shouldSkipRelock()` 判断，路线打开、飞机直跳、网页内 scheme 跳转、系统选图均抑制重新上锁；真正切到后台仍正常锁定。鸿蒙 `openSiteWithApp()` 在 `launchExternalApp` 之前置位 `pendingJumpSite`（消除与 `onPageHide` 的竞态），`launchSiteApp()` 置位 `pendingExternalOnly`，`onPageHide()` 期间跳过锁屏，`onPageShow()` 复位。
- **起飞记录左滑删除 / 右滑编辑**：安卓新增通用 `ui/components/SwipeCard.kt` 并接入 `LogScreen`，鸿蒙 `LogView` 补齐记录列表与 `LogRow` 滑动手势，语义与路线页一致（左滑露出删除、再滑一次直接删除；右滑直接进入编辑）。`RecordSheet` 双端支持 `editEntryId` 编辑模式，加载既有记录、更新原对象、不重复发放星尘、图片移除与删除后的文件清理与落盘结果保持一致；编辑保存成功后提示「已保存」并关闭面板。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 13/13 通过；`assembleDebug` / `assembleRelease` 成功。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 HAP。
- 本机无连接设备 / 模拟器，真机仍需确认：左右滑动手势手感、外部 VPN 跳转返回流程、编辑记录与编辑路线后的持久化结果。

### 版本

- Android versionCode 202 / versionName 2.0.2；鸿蒙端保持 1.0.40（同步修复，未签名 HAP 需本地 DevEco 签名）。

## [2.0.1] - 2026-12-22

### 修复

- **移除生物识别解锁**（安卓原生 + 鸿蒙）：安卓端 `BiometricPrompt` 仅首次可正常调起人脸、之后打开锁屏不再弹出；鸿蒙端 `userAuth` 完全无法调起，且本机无真机可验证。按用户授权移除双端生物识别：删除 `platform/Bio.kt`、`FingerprintIcon`、`Profile.bio` 字段、`LockScreen.kt` 的 `bio` 模式与 `BioMode`、`MeScreen.kt` 的「指纹 / 人脸解锁」开关、Manifest 的 `USE_BIOMETRIC` 权限与 `androidx.biometric` 依赖；鸿蒙删除 `Data.ets` 的 `bioAvailable/bioAuth/bioTypeOk` 与 `userAuth` 引用、`LockView.ets` 的 `bio` 模式、`MeView.ets` 的开关、`module.json5` 的 `ACCESS_BIOMETRIC`。旧版 WebView / Web 预览不再随版本更新，保留不动。安卓锁屏默认走计算器外壳或 4 位口令圆点页。
- **应用内网页右上角飞机**：由「点一下直接创建记录并弹登机牌」改为「关闭网页后打开记录面板并预填路线与停留时长」，与首页记录流程一致（安卓 `MainStage.quickRecordFromWeb`、鸿蒙 `Index.quickRecordFromWeb`）。
- **安卓口令页下移**：`PinMode` 内容整体下移 44dp。
- **去重**：日志页头部右侧「飞机 + 总次数」胶囊与日历下方「飞机 + 当月天数」重复，双端删除右上角胶囊；「鹿了没？」弹层右上角 × 与「还没鹿」重复，双端 `SheetHead` 支持隐藏关闭按钮并在 `TripSheet` 中隐藏 ×。
- **底部半窗弹层滚动**：`SheetPanel` 改为自身可滚动、高度随内容自适应（上限 `maxH * fraction`），移除各弹层内部 `verticalScroll` 与 `RecordSheet` 的 `.weight(1f)`，消除嵌套滚动与固定全高面板，滑动内容时整个半窗面板一起滚动；`AddSiteSheet` 同样改为整体面板滚动。
- **跳转软件**：安卓已安装应用选择弹层增加名称 / 包名搜索框，便于快速找到 VPN；鸿蒙新增「系统选择」模式（`system://picker`，用 `ohos.want.action.viewData` 打开系统应用列表，可挑选卓易通里的 VPN / 浏览器），保留 scheme 链接输入并在找不到包名时提示改用系统选择或 scheme 链接（鸿蒙系统不开放枚举已安装应用，无法直接按安卓包名启动卓易通内应用）。

### 自检

- `bash deerly/build-native.sh testDebugUnitTest` 12/12 通过；`assembleDebug` / `assembleRelease` 成功，`lintVitalRelease` 无致命问题；`aapt2 dump badging` 确认 `com.deerly.app`、`versionCode 201 / versionName 2.0.1`、权限已不含 `USE_BIOMETRIC`/`USE_FINGERPRINT`；`apksigner verify` 确认 v2 + v3、证书 SHA-256 `c007b47a…` 与历史一致。
- `bash deerly/build-hap.sh` ArkTS 编译通过，产出未签名 HAP。
- 本机无连接设备 / 模拟器，真机仍需确认：半窗滚动手感、口令页位置、应用内网页飞机进入记录面板、鸿蒙「系统选择」能否列出卓易通内 VPN、外部软件跳转返回流程。

### 版本

- Android versionCode 201 / versionName 2.0.1；鸿蒙端保持 1.0.40（同步修复，未签名 HAP 需本地 DevEco 签名）。

## [2.0.0] - 2026-12-22

### 变更

- **安卓端原生重写**：不再套 WebView，改用 Kotlin 2.0.21 + Jetpack Compose（BOM 2024.10.01）/ AGP 8.7.3，工程位于 `deerly/android-native/`，以鸿蒙 `deerly/harmony/` 为模板逐项移植；开发期用 `com.deerly.app.native` 与旧版并存测试，发布版切回 `com.deerly.app`。旧 `deerly/android/` WebView 壳与 `deerly/web/` 保留作浏览器预览 / 测试台。
- **按「全新软件」写**：不做旧版 WebView `localStorage` 数据迁移；数据层 `data/Data.kt`（模型、默认数据、统计、文案、站点操作、序列化）与 `data/DeerStore.kt`（SharedPreferences `deerly_native` / 键 `db`）独立实现，落盘后通过 `ui/uiRev.kt` 的 `uiRev` 触发 Compose 全局刷新，换装、保存、删除、清空即时生效。
- **完整移植鸿蒙状态机**：`ui/screens/MainStage.kt` 对应 `pages/Index.ets`，持有 `ov/ovIn`、`txOpen/txIn` + `TxConfig`、`resId/resMode/resLit/resDust`、`dayKeyStr`、`addSiteOpen/editSiteKey`、`recInitSite/recInitDur`、`tripSite/tripMs`、`webOpen/webIn/webUrl/webTitle/webSub/webSite/webAt`、`pendingJumpSite/pendingJumpAt`、`passTmp` 等状态；`BackHandler` 按 web → addSite → tx → ov → 非首页回首页的顺序处理返回键；`ui/components/Sheet.kt` 统一遮罩 `rgba(0,0,0,0.55)`、340ms 上滑打开与 220ms 关闭。
- **页面与弹层**：引导页 / 计算器与指纹锁屏 / 悬浮胶囊 Dock + 四页签；`RecordSheet`（时间、图片、粘贴、标签 / 心情 / 时长 / 路线快选）、`ResultSheet`（登机牌、隐藏时间、换登机口 / 目的地、频率参考、保存登机牌到相册）、`LogScreen`（搜索、月度日历、本周航迹、筛选列表）、`DaySheet`、`ReportSheet`、`SitesScreen`（左滑删除 / 右滑编辑、跳转软件）、`AddSiteSheet`（从已安装应用列表选择）、`TrashSheet`（恢复 / 清空 / 反贤者模式）、`MeScreen`（资料、开关、导出、清空、涂装）、`TextSheet`（文本 / 确认 / 输入 / 导出 / 网址排行）、`TripSheet`、`SkinsSheet`、`AchievementsSheet`、`GrowthSheet` / `GallerySheet` / `DestinationsSheet` / `ChallengesSheet`、`WebLayer`（应用内 WebView 与飞机快捷记录）。
- **平台能力**：`platform/UiFeedback.kt`（toast / 震动 / 提示音，受 `profile.sound` 控制）、`Bio.kt`（`BiometricPrompt` 指纹 / 人脸）、`Clip.kt`（系统剪贴板）、`Imgs.kt`（图片导入 / 解码 / 删除 + `saveToGallery` 写 `Pictures/Deerly`）、`AppLaunch.kt`（拉起外部软件 / 枚举已安装应用）、`Favicons.kt`（favicon 内存缓存与失败回退首字）；`ui/AppState.kt` 的 `skipRelock` 在外部跳转 / 系统选图期间避免误上锁，回到前台 `ON_START` 恢复 `resumePendingJump` 流程。
- **图标系统**：`ui/components/Icons.kt` 全部用 Canvas 手绘，无图标包依赖；`ui/components/Widgets.kt` 提供 `GhostBtn` / `Chip` / `SheetHead` / `SiteIcon` / `RankBadge` / `DeerInput` / `AppSwitch` 等通用组件。
- **发布配置**：`versionCode 200 / versionName 2.0.0`，`APP_VERSION = "2.0.0"`；release 使用与旧版同一把 `deerly.keystore`（alias `deerly`）签名并启用 v2 + v3 签名方案，保证 `com.deerly.app` 可直接覆盖升级；Manifest 补 `WRITE_EXTERNAL_STORAGE`（`maxSdkVersion=28`）以支持 API 26–28 保存登机牌。

### 自检

- `bash deerly/build-native.sh assembleDebug` 成功；`bash deerly/build-native.sh testDebugUnitTest` 12/12 通过；`assembleRelease` 成功、`lintVitalRelease` 无致命问题。
- `aapt2 dump badging` 确认 `package=com.deerly.app`、`versionCode=200`、`versionName=2.0.0`、`minSdk 26 / targetSdk 34` 与全部权限；`apksigner verify` 确认 v2 + v3 签名、证书 SHA-256 `c007b47aada5f64b94e08162db4e7ac7eb722800ac785c9c873ef801f1edb8ae` 与历史版本一致；`dist/deerly-v2.0.0.apk` 与构建产物 MD5 相同。
- 本机无连接设备 / 模拟器（`adb devices` 为空），真机仍需确认：弹层动画与 `SheetPanel` 高度、多行输入与 IME、`detectHorizontalDragGestures` 手势、`BiometricPrompt` 弹窗、外部软件跳转返回流程、API 26–28 相册保存。

### 版本

- Android versionCode 200 / versionName 2.0.0（原生版）；鸿蒙端保持 1.0.40，旧 WebView 版不再随版本更新。

## [1.0.40] - 2026-12-22

> **⚠️ 后续变化**：指纹 / 人脸解锁（含「我的」页开关与 `USE_BIOMETRIC` / `ACCESS_BIOMETRIC` 权限）在 v2.0.1 因安卓仅首次可用、鸿蒙无法调起而整体移除；「跳转软件」功能保留并沿用至今。

### 变更

- 指纹 / 人脸解锁（双端）：
  - Web 锁屏新增指纹页：`profile.bio`（默认开启）且原生桥接报告设备可用时，锁屏自动展示指纹页并自动发起一次系统验证；验证成功直接解锁，取消 / 失败留在指纹页可轻触重试，或点「使用口令解锁」回退到计算器外壳 / 口令键盘；设备未录入生物特征时自动提示并回退原口令路径。原有 `#lockCalc` / `#lockPin` 与引导流程保持不变。
  - 安卓：`MainActivity` 接入 `android.hardware.biometrics.BiometricPrompt`（API 28+），标题「解锁鹿了吗」、副标题「使用指纹或人脸验证」、负按钮「使用口令」；`bioHardwareReady()` 校验锁屏安全、生物识别硬件与已录入状态（Android 10+ 通过反射调用 `BiometricManager` 以兼容人脸 / 屏下指纹，Android 9 用 `FingerprintManager`）；错误码映射为 `cancel / unavailable / locked / error` 并通过 `window.__deerlyBioResult` 回传。Manifest 新增 `USE_BIOMETRIC` 权限。
  - 鸿蒙：`Data.ets` 新增 `bioAvailable()` 与 `bioAuth()`（`@kit.UserAuthenticationKit`，`FACE + FINGERPRINT`，ATL2，`getUserAuthInstance` + `IAuthCallback`），`LockView` 新增 `bio` 模式页（鹿标、指纹图标、提示文案与「使用口令解锁」），进入时自动拉起系统认证弹窗，取消 / 失败可重试或回退 `calc / pin`；`module.json5` 声明 `ohos.permission.ACCESS_BIOMETRIC`。
  - 「我的」页双端新增「指纹 / 人脸解锁」开关：无原生桥接时禁用并提示「仅在 App 内可用」，设备未录入时提示「当前设备未录入指纹或人脸」。
- 起飞路线「跳转软件」（双端）：
  - 数据层新增 `siteApps` / `siteAppNames` 映射（值为包名 / 应用标识与显示名，清除写空串），`editSite` 改址时同步迁移，删除进回收站与恢复、清空与反贤者恢复均保留配置；`setSiteApp` / `siteAppId` / `siteAppName` 双端同语义并通过逻辑对拍。
  - Web：添加 / 编辑路线弹层新增「跳转软件（可选）」一行，安卓上通过 `DeerBridge.pickApp()` 弹出已安装应用列表（`window.__deerlyAppPicked` 回传），无桥接环境用输入框手填包名 / 标识；路线行右侧新增飞机胶囊按钮可直接拉起配置的软件；点路线本身时若有配置且桥接可用则先 `launchApp` 并记住 `pendingJump`，提示「返回后继续打开网站」，应用回到前台（`visibilitychange` / 解锁）后再写入待返回标记并打开网站；软件未安装时提示并直接打开网站。
  - 安卓：`MainActivity` 新增 `pickApp()`（后台线程查询 `ACTION_MAIN + CATEGORY_LAUNCHER` 应用、过滤自身并按名称排序，主线程 `AlertDialog` 列表选择）与 `launchApp(pkg)`（`getLaunchIntentForPackage` + `FLAG_ACTIVITY_NEW_TASK`）；Manifest 增加 `<queries>` 以在 Android 11+ 枚举桌面应用。
  - 鸿蒙：`AddSiteSheet` 新增「跳转软件（可选）」配置区（可填包名 / 标识 / 显示名，右侧显示名优先回退包名，支持清除，弹层改为可滚动以适配键盘）；`SitesView` 路线行新增飞机胶囊与 `onLaunchApp` 回调；`Index` 新增 `openSiteWithApp` / `launchSiteApp` / `resumePendingJump`，`onPageHide` 在跳转外部软件期间不锁屏、不清状态，`onPageShow`（及 `enterMain` 延时）回到应用后继续打开网站；`Data.ets` 的 `launchExternalApp` 支持 `scheme://` 链接、`https://` 链接、`包名/Ability` 显式启动、常见 Ability 名猜测与桌面入口兜底。

### 修复

- `deerly/build-apk.sh` 的 `javac` 步骤此前用管道吞掉了编译错误（编译失败仍会继续打出「APK built」），现改为先落日志、失败即 `exit 1`。
- 安卓 R8 / d8 8.2 对匿名内部类合成构造参数的 `MethodParameters` 空参数名会内部崩溃：生物识别回调改为命名静态内部类 `BioCallback`，避免产出匿名类。
- 鸿蒙 `userAuth` 结果回调改为实现 `IAuthCallback.onResult` 对象；锁屏指纹图标改用系统媒体资源 `sys.media.ohos_user_auth_icon_fingerprint`（该符号不在 `sys.symbol` 中）。

### 自检

- 无头 Edge 端到端断言扩到 192 项全部通过、0 条 JS 报错：新增无桥接时输入配置跳转软件、路线保存后行内显示飞机胶囊、编辑预填与改址迁移、回收站恢复保留、假 `DeerBridge.launchApp` 下点胶囊直接跳转与点路线先跳转后提示「返回后继续打开网站」；新增生物识别锁屏自动进入指纹页并自动发起验证、取消后留在指纹页提示重试、设备不可用自动回退口令、验证成功免口令解锁、我的页开关与状态文案、点「使用口令解锁」回退并可用口令解锁、关闭开关后重载直接走原计算器且不调用生物识别、重新开启恢复配置；静态核对双端指纹解锁与跳转软件接入。
- 双端纯逻辑对拍扩到 81 项全部通过（新增 `siteAppId` / `siteAppName` / `setSiteApp` 初始为空、设置与读取、无名回退包名、`editSite` 迁移、清除为空等用例）。
- 鸿蒙 HAP 编译成功（v1.0.40，`versionCode 41 / versionName 1.0.40`）；安卓 APK 版本 41 / 1.0.40，`aapt2 dump badging` 确认 `USE_BIOMETRIC` 与 `versionName='1.0.40'`，签名校验通过（SHA-256 `c007b47aada5f64b94e08162db4e7ac7eb722800ac785c9c873ef801f1edb8ae`）。本机无真机与模拟器，真机需确认：安卓指纹 / 人脸弹窗与负按钮回退、鸿蒙华为设备系统认证弹窗与「使用口令」导航按钮、两端拉起外部软件后返回继续打开路线，以及鸿蒙端需手动填写跳转软件包名 / 标识（系统不开放枚举已安装应用）。

### 版本

- Android versionCode 41 / versionName 1.0.40，鸿蒙 versionCode 41 / versionName 1.0.40。

## [1.0.39] - 2026-12-22

### 变更

- 路线手势优先级：鸿蒙 `HdsTabs` 关闭左右滑动切页（`.scrollable(false)`），`SiteRow` 横滑改用 `priorityGesture`，左滑删除 / 右滑编辑不再被切页手势抢走；Web 沿用左滑删除 / 右滑编辑并保持已展开方向锁定。
- 鸿蒙应用内网页：`webLayer` 顶部不再使用固定 `#151517` 灰黑底，整层使用与全应用相同的随涂装 `BgLayer` 背景，标题栏透明并延伸到状态栏安全区，随涂装变色且与状态栏融为一体；网页区域顶部圆角。
- 鸿蒙应用内网页右上角「应用内打开」改为飞机图标按钮：点击后按「打开网页 → 点击按钮」的停留时长（分钟）快捷记录一次起飞，目的地取网页名称（自定义名称优先，否则域名），并直接弹出登机牌。
- 登机牌 / 记录目的地：双端新增纯函数 `destFor(site, fallback)`，有网页时目的地取网页名称，未选网页才使用随机目的地；有网页的登机牌「换个目的地」改为「换个登机口」，只重随机登机口，目的地保持网页名称。
- 起飞记录图标：双端有网页的记录改为读取并显示网页 favicon，网页没有图标或加载失败时回退为网页名称首字；没有网页的记录保持原首字渐变图标；已上传照片的记录仍优先显示照片。
- 鸿蒙网页返回「鹿了 · 记一笔」打开记录面板时，按刚才的停留时长预选最接近的时长档位。

### 修复

- 鸿蒙记录面板（首页「今天，鹿了吗？」进入）里时长档位、标签、快选路线点选后没有选中反馈：`Chip` 的 `label` / `on` / `fontSize` / `padH` / `padV` / `full` 改为 `@Prop`，父组件状态变化时可正常刷新。

### 自检

- 无头 Edge 端到端断言扩到 168 项全部通过、0 条 JS 报错：新增选网站后目的地取网站名称、登机牌目的地一致、换个登机口只换登机口、带网站记录显示网页图标（含首字回退）等流程；静态核对鸿蒙 HdsTabs 关闭滑动、路线行优先手势、网页头部随涂装、飞机快捷记录、Chip 响应式、双端图标与目的地逻辑。
- 双端纯逻辑对拍扩到 71 项全部通过（新增 `destFor` 自定义名称 / 域名 / 未选网站回退等用例）。
- 鸿蒙 HAP 编译成功（v1.0.39）；安卓 APK 版本 40 / 1.0.39，签名校验通过（SHA-256 `c007b47aada5f64b94e08162db4e7ac7eb722800ac785c9c873ef801f1edb8ae`）。本机无真机与模拟器，鸿蒙网页头部观感、快捷记录与手势手感需真机确认。

### 版本

- Android versionCode 40 / versionName 1.0.39，鸿蒙 versionCode 40 / versionName 1.0.39。

## [1.0.38] - 2026-12-22

### 修复

- Web 启动阶段（锁屏 / 引导页）未同步主题：`init()` 读取本地数据后立即调用 `applyTheme(DB.skin || 'moss')`，不等进入首页才设置 `data-skin`、`theme-color`、favicon，并立即通过 `DeerBridge.setSkin()` 通知安卓校验桌面图标。
- 安卓涂装图标状态可能与本地记录不一致：`MainActivity.onCreate` 不再用 SharedPreferences 里的 `skin` 预填 `activeSkin`，改为每进程首次由 Web 调用时重新校验；`setAliasEnabled()` 先读取 `getComponentEnabledSetting` 跳过已处于目标状态的别名，并先启用目标别名再停用其余，避免桌面上出现短暂「没有入口」的空档（重装、清数据后也能自动纠正）。
- 鸿蒙切换涂装后部分视图不重绘：`palette()` / `accent()` / `accentInk()` / `accentSoft()` / `accentDeep()` / `accentA()` / `currentSkin()` 均增加 `_rev?` 可选参数并透传，所有视图调用改为传入 `this.rev`，并在对应 struct 补 `@StorageLink('rev') rev: number = 0;`，使嵌套组件里的取色也能随换装即时刷新。

### 自检

- 无头 Edge 端到端断言扩到 157 项全部通过、0 条 JS 报错；新增 Web 初始化即同步主题、安卓图标切换顺序与每进程校验、鸿蒙取色函数签名与 `this.rev` 透传的静态核对。
- 双端纯逻辑对拍 63 项全部通过。
- 鸿蒙 HAP 编译成功（v1.0.38）；安卓 APK 版本 39 / 1.0.38，签名校验通过（SHA-256 `c007b47aada5f64b94e08162db4e7ac7eb722800ac785c9c873ef801f1edb8ae`）。本机无真机与模拟器，鸿蒙换装重绘、安卓桌面图标切换刷新与沉浸手势手感仍需真机确认。

### 版本

- Android versionCode 39 / versionName 1.0.38，鸿蒙 versionCode 39 / versionName 1.0.38。

## [1.0.37] - 2026-12-22

### 变更

- 涂装主题色全面生效：
  - Web：四套 `body[data-skin]` 新增 `--red` / `--red2` / `--red-ink` / `--red-soft` / `--red-deep` / `--red-rgb` 主色变量，并把 CSS 中原本写死的红色 `rgba(250,45,72,…)`、按钮 / 开关 / 进度条 / 徽标渐变全部改用变量；切换涂装时 `applyTheme()` 同步更新 `data-skin`、`meta[theme-color]` 与 SVG favicon。
  - 鸿蒙：`SkinPalette` 增加 `accent / accentInk / accentSoft / accentDeep / accentRgb` 字段与 `accent()` / `accentInk()` / `accentSoft()` / `accentDeep()` / `accentA(alpha)` 辅助函数；全部视图（Bits / Home / Log / Me / Sites / Skins / 各弹层与 Index Dock）改用调色板取色，切换后由 `rev` 驱动即时重绘。
  - 背景不再固定黑底：每款涂装新增 `bg1` / `bg2`；Web `.bg` 改为 `radial-gradient(var(--bg2) → var(--bg1))` 并提高四颗环境色块不透明度；鸿蒙 `BgLayer` 改为 `bg2 → bg1 → l1` 的整屏配色渐变并增强色块。
- 应用图标随主题变化：
  - 安卓：Manifest 改为 4 个 `activity-alias`（苔藓 / 极光 / 汤圆 / 霓虹），分别指向 4 套自适应图标与 5 档密度传统 PNG；`MainActivity.setSkinIcon()` 用 `PackageManager.setComponentEnabledSetting(..., DONT_KILL_APP)` 切换并持久化，Web 通过 `DeerBridge.setSkin()` 在换装时立即调用。
  - Web：`applyTheme()` 动态生成当前涂装配色的「鹿」字 SVG favicon 并更新 `theme-color`。
  - 鸿蒙：系统不开放第三方应用运行时更换桌面图标，桌面图标保持安装时资源；应用内全部界面、背景、Dock 与状态栏配色随涂装即时切换。

### 自检

- 无头 Edge 端到端断言 155 项全部通过、0 条 JS 报错：新增兑换霓虹后主题色 / 背景变量 / meta / favicon 立即更新、切回苔藓无需重载即时生效，以及 Web 主题变量、安卓图标别名与桥接、鸿蒙调色板 / 背景 / Dock 取色的静态核对。
- 双端纯逻辑对拍 63 项全部通过。
- 鸿蒙 HAP 编译成功；安卓 APK 版本 38 / 1.0.37，签名校验通过（SHA-256 `c007b47aada5f64b94e08162db4e7ac7eb722800ac785c9c873ef801f1edb8ae`）。本机无真机与模拟器，涂装观感、鸿蒙即时切换与安卓桌面图标切换需真机确认。

### 版本

- Android versionCode 38 / versionName 1.0.37，鸿蒙 versionCode 38 / versionName 1.0.37。

## [1.0.36] - 2026-12-22

### 变更

- 鸿蒙恢复上一版的上下沉浸方案：`EntryAbility` 恢复 `setWindowLayoutFullScreen(true)` 与透明系统栏（状态栏/导航栏透明、白色图标）；`Index` 恢复 `safeTop` / `safeBottom` / `kbHeight`、`applySafeArea()`、`KeyboardAvoidMode.NONE` 与根容器安全区 padding，键盘弹出时底部弹层整体避让。
- 双端路线行手势改为「左滑删除、右滑编辑」：
  - Web：`.site-swipe` 左侧新增 `.site-edit`，右滑露出，样式与删除按钮一致（52px 圆形 + 图标 + 文字），改为琥珀色 + 铅笔图标；行展开状态增加 `.open-right`。
  - 鸿蒙：`SiteRow` 右滑露出左侧 52×52 圆形编辑按钮（`sys.symbol.square_and_pencil` + 「编辑」，琥珀色），`x` 范围按展开方向锁定；`openSite` / `openEdit` 两个展开态互斥。
  - 手势冲突处理：Web 首次位移超过 8px 时做方向锁（纵向位移更大则放弃本次滑动）；鸿蒙已展开删除时只能继续左滑、已展开编辑时只能继续右滑，并继续保留「已展开删除再左滑 >26px 直接删除」。
- 编辑复用添加弹层：Web `#ovAddSite` 切换标题/按钮/提示为编辑模式；鸿蒙 `AddSiteSheet` 新增 `@Prop editSite`，预填原名称与地址，标题改为「编辑起飞路线」。

### 新增

- 双端新增纯函数 `editSite(oldSite, newSite, name)`：可同时修改路线名称与地址；改地址时同步迁移 `sites`、历史记录 `entries[].site`、`trash` / `sage`，清空旧名称并拒绝与现有路线重名或非法地址；供逻辑对拍复用。

### 修复

- 鸿蒙 Dock 悬浮胶囊下方出现黑色横条：根 `Stack` 不再直接加安全区 padding，改为 `BgLayer()` 作为全屏兄弟层铺满状态栏/导航栏/键盘区域，内层 `Stack` 承担 `padding({ top: safeTop, bottom: max(safeBottom, kbHeight) })`，Dock 下方与系统栏区域现在透出背景色块而非黑条。

### 自检

- 无头 Edge 端到端断言 149 项全部通过、0 条 JS 报错：新增右滑露出编辑按钮且不误删、编辑按钮与删除同款圆形只换图标与配色、弹层预填、改名并迁移地址、再次编辑改回原路线等流程；更新鸿蒙沉浸布局、背景层全屏与静态核对断言。
- 双端纯逻辑对拍扩到 63 项：新增 `editSite` 仅改名 / 改地址 / 清空名称 / 重名拒绝 / 非法地址拒绝 / 归一化同址等用例全部一致。
- 鸿蒙端通过 `build-hap.sh` 编译校验；安卓 APK 构建与签名校验通过（SHA-256 `c007b47aada5f64b94e08162db4e7ac7eb722800ac785c9c873ef801f1edb8ae`）。本机无鸿蒙真机与安卓模拟器，沉浸布局、Dock 下方观感与滑动手势手感需真机确认。

### 版本

- Android versionCode 37 / versionName 1.0.36，鸿蒙 versionCode 37 / versionName 1.0.36。

## [1.0.35] - 2026-12-22

### 变更

- 文案统一：双端与文档中「起飞网址」改为「起飞路线」、「网址」改为「路线」（含记录页字段、添加/删除弹层、回收站/反贤者文案、空态、成就名与条件、免责声明等）。
- 鸿蒙状态栏与底部避让改用官方方案：
  - `EntryAbility` 取消 `setWindowLayoutFullScreen(true)`（改为 `false`），由系统默认布局自动避让状态栏与导航栏；系统栏设为不透明纯黑 `#000000`、白色图标。
  - `Index` 删除手搓的 `applySafeArea` / `safeTop` / `safeBottom` / `kbHeight` 与根容器 padding；键盘避让改为官方 `KeyboardAvoidMode.RESIZE`，页面整体缩到键盘上方。
  - `HdsTabs.barFloatingStyle` 移除 `gradientMask`，去掉 Dock 下方那层黑色渐变蒙版。
- 安卓沉浸式窗口的 `OnApplyWindowInsetsListener` 扩展为同时处理系统栏与输入法：顶部留状态栏高度、底部取导航条与 IME 的较大值，页面不再顶进状态栏。

### 新增

- 后门账号：昵称（`profile.name`，忽略大小写与首尾空格）为 `Humour` 时拥有无限星尘——首页与涂装页余额显示 `∞`，兑换涂装不扣星尘，双端行为一致。
- 双端逻辑新增 `infiniteDust()` / `dustText()`。

### 修复

- 鸿蒙鹿角成长进度条（及每周挑战、成就进度条）此前 `Stack` 默认居中导致填充条从中间开始；改为 `Stack({ alignContent: Alignment.Start })` 后从左向右填充。
- 鸿蒙首页星尘图标不在正方形正中：`Text('✦')` 改为系统 `SymbolGlyph($r('sys.symbol.star_fill'))`，`statIcon` 显式 `Alignment.Center` 居中。

### 自检

- 无头 Edge 端到端断言由 128 项扩到 139 项全部通过、0 条 JS 报错：新增 Humour 昵称首页/涂装页显示 `∞`、用 1 星尘兑换 260 星尘的霓虹号后仍保留 ∞ 且不扣费；同时更新文案断言与「起飞路线」、进度条、状态栏、Dock 蒙版、星尘图标等静态核对。
- 双端纯逻辑对拍扩到 46 项：新增 `infiniteDust` / `dustText`（普通昵称、Humour、大小写/空格、相似昵称边界）比对。
- 鸿蒙端通过 `build-hap.sh` 编译校验；安卓 APK 构建与签名校验通过。本机无鸿蒙真机与安卓模拟器，状态栏/Dock/进度条的实际观感需真机确认。

### 版本

- Android versionCode 36 / versionName 1.0.35，鸿蒙 versionCode 36 / versionName 1.0.35。

## [1.0.34] - 2026-12-22

### 变更

- 左滑删除按钮改为圆形：Web `.site-del` 由 76px 满高红条改为 52px 圆形红底按钮（右侧留 12px 间距，图标 + 「删除」居中），鸿蒙 `SitesView` 同步改为 52×52 `borderRadius(26)` 的圆形按钮。
- 回收站「清空」改为只清前端显示、不真删数据：
  - 数据新增 `sage` 列表（Web 与鸿蒙 `DB.sage`）。`clearTrash()` 把 `trash` 全部移入 `sage` 并清空 `trash`；`inTrash()` 同时检查 `trash` 与 `sage`，清空后网址继续从网址页、排行、快选中隐藏。
  - 清空后回收站显示空态与「清空的 N 个网址还留在本地，可用反贤者模式找回」提示，底部原「清空回收站」按钮替换为「反贤者模式」；点开后手打「我错了，我不该删掉网址」，`restoreSage()` 把 `sage` 里的网址全部加回列表并清空 `sage`。
  - 重新添加同一网址（`addSite`）或单个恢复（`restoreSite`）会同步从 `sage` 移除，避免之后重复恢复。

### 自检

- 无头 Edge 端到端断言由 125 项扩到 128 项全部通过、0 条 JS 报错：新增圆形删除按钮尺寸/圆角断言、清空后 `trash` 为 0 / `sage` 留在本地 / 按钮切换 / 站点仍隐藏 / 忏悔后恢复断言；版本断言更新为 1.0.34。
- 双端纯逻辑对拍由 29 项扩到 39 项全部通过：新增 `clearTrash` / `restoreSage` 的返回数量、清空后隐藏、忏悔后恢复与 `siteStats` / `quickSites` 一致性比对。
- 鸿蒙端通过 `build-hap.sh` 编译校验；安卓 APK 构建与签名校验通过。本机无安卓模拟器与鸿蒙真机，弹层与圆形按钮未做真机截图。

### 版本

- Android versionCode 35 / versionName 1.0.34，鸿蒙 versionCode 35 / versionName 1.0.34。

## [1.0.33] - 2026-12-22

### 修复

- 添加起飞网址弹层被输入法遮挡（输入框 / 「添加」按钮看不到）：
  - 安卓：沉浸式布局（`setDecorFitsSystemWindows(false)`）下系统不会因键盘缩小窗口；`MainActivity` 为 WebView 挂 `OnApplyWindowInsetsListener`，取 `WindowInsets.Type.ime()`（API 30+，旧版用 `systemWindowInsetBottom - stableInsetBottom`）并设置底部 padding，键盘弹起时网页视口随之上移。
  - Web：`viewport` 加 `interactive-widget=resizes-content`；`.ov` 底部按 `--kb` 留白；`app.js` 监听 `visualViewport` 的 resize / scroll 计算键盘高度写入 `--kb`（阈值 80px），聚焦输入框后调用 `keepFieldVisible()` 把输入框滚进弹层可视区。
  - 鸿蒙：`Index` 关闭系统自动键盘避让（`KeyboardAvoidMode.NONE`），监听 `avoidAreaChange` 的 `TYPE_KEYBOARD` 把键盘高度写入 `kbHeight`，根容器底部 padding 取 `Math.max(safeBottom, kbHeight)`，所有底部弹层整体停在键盘上方。

### 自检

- 无头 Edge 端到端断言由 120 项扩到 125 项全部通过、0 条 JS 报错：新增 `--kb` 动态上移断言（设置 280px 后弹层底部同步上移 280px 并复原），以及 Web CSS / visualViewport 逻辑、安卓 IME insets、鸿蒙键盘避让的源码核对；版本断言更新为 1.0.33。
- 双端纯逻辑对拍保持 29 项通过；鸿蒙端通过 `build-hap.sh` 编译校验（本机无真机，键盘避让需真机确认）；安卓 APK 构建与签名校验通过。
- 本机仍无可用安卓模拟器（MuMu 启动崩溃），键盘弹起效果未做实机截图。

### 版本

- Android versionCode 34 / versionName 1.0.33，鸿蒙 versionCode 34 / versionName 1.0.33。

## [1.0.32] - 2026-12-22

### 修复

- 鸿蒙记录页「起飞时间」无法调整：`RecordSheet.openTimePick()` 原先调用已废弃的全局 `DatePickerDialog.show` / `TimePickerDialog.show`，在 Stage 模型下无法定位到当前 UI 实例；改用 `this.getUIContext().showDatePickerDialog`（`onDateAccept` 回调 `Date`）→ `showTimePickerDialog`（24 小时制），日期确认后延迟 80ms 再弹时间框；时间行上下热区各加 5px，更容易点中。

### 变更

- 成就入口从「我的」移到首页：双端首页底部原来的「查看起飞记录」改为「查看成就」，右侧显示已完成 / 总数（与成就弹层标题计数一致），点击直接打开成就弹层；「我的」页不再保留「成就」行。
  - Web / 安卓：`#btnHomeLog` → `#btnHomeAch`，`renderHome()` 填充 `#homeAchCount`；移除 `#rowAchievements` 及 `renderMe()` 的 `#achCount` 更新。
  - 鸿蒙：`HomeView.onLog` → `onAch`，新增 `achText()`；`Index` 接 `onAch: () => openOv('achievements')`；`MeView` 删除成就行、`onAchievements` 与 `achCount()`。

### 自检

- 无头 Edge 端到端断言由 114 项扩到 120 项全部通过、0 条 JS 报错：新增首页「查看成就」入口与计数、首页打开成就弹层 14 项、首页与弹层计数一致、「我的」页不再有成就入口，以及鸿蒙时间选择改用 UIContext API、双端入口迁移的源码核对；版本断言更新为 1.0.32。
- 双端纯逻辑对拍保持 29 项通过；鸿蒙端通过 `build-hap.sh` 编译校验（本机无真机，时间弹窗与首页入口只做 UIContext / 源码核对，需真机确认）。
- 本机仍无可用安卓模拟器（MuMu 启动崩溃），未做实机截图；Web / 安卓页面已用无头 Edge 手机视口核对。

### 版本

- Android versionCode 33 / versionName 1.0.32，鸿蒙 versionCode 33 / versionName 1.0.32。

## [1.0.31] - 2026-12-22

### 修复

- 鸿蒙端「我的」页排版对齐安卓 / Web：底部操作按钮（导出数据 / 免责声明 / 清空全部航迹）改为图标与文字整体水平居中；列表箭头改为 16 号 `#FF7B90`；每个卡片末行不再残留多余分隔线；开关行上下内边距与开关尺寸改为 50×30，与安卓开关行等高；信息卡 / 操作卡统一为 16px 左右内边距、去掉上下 2px 内边距、22px 圆角，头像与文字间距 14px，页脚上边距 16px。

### 新增

- 从收录的网址返回后询问「鹿了没？」（双端）：打开网址前写入待返回记录，回到应用时弹出底部询问卡，显示「刚从 <网站名> 回来 · 待了 N 分钟」，提供「鹿了 · 记一笔」（打开已预填该网址的记录页，快选同步高亮）与「还没鹿」。未作答前保留待处理标记，若中途锁屏或切后台，解锁后会再次询问；超过 6 小时自动作废。
  - Web / 安卓 / 鸿蒙文案与时长规则一致：`tripDurationText`（不到 1 分钟 / N 分钟 / N 小时 M 分钟）。
  - Web / 安卓：`openSite` 先写入 `deerly_trip_v1` 再跳转；安卓在拉起外部浏览器时记录来源与时刻，`onResume` 调用 `window.__deerlyReturnFromWeb(site, ms)`；应用内 WebView 回退时在返回应用页后由本地标记触发；Web 端在解锁、`pageshow` 与原生回调时检查。
  - 鸿蒙：关闭应用内 `Web` 页后弹出 `TripSheet`，点「鹿了 · 记一笔」直接切换到预填该网址的 `RecordSheet`（新增 `initSite`），点「还没鹿」或关闭仅收起询问。

### 自检

- 无头 Edge 端到端断言由 101 项扩到 114 项全部通过、0 条 JS 报错：新增返回询问文案 / 标记保留 / 预填记录 / 快选高亮 / 「还没鹿」关闭、Web 打开前写入待返回标记、安卓 `onResume` 回调、鸿蒙 `TripSheet`、`initSite` 与「我的」排版源码核对；演示数据相关断言改为按当前时间窗口计算，跨零点运行不再误报。
- 双端纯逻辑对拍由 28 项扩到 29 项全部通过：新增 `tripDurationText` 边界样例比对。
- 本机 MuMu 安卓模拟器启动时 shell 渲染进程崩溃（MSVCP140.dll / code 900），未能安装 APK 做实机截图；安卓 / Web 页面已用无头 Edge 手机视口截图与布局度量核对，鸿蒙端通过 `build-hap.sh` 编译校验（无真机）。

### 版本

- Android versionCode 32 / versionName 1.0.31，鸿蒙 versionCode 32 / versionName 1.0.31。

## [1.0.30] - 2026-12-21

### 修复

- 鸿蒙锁屏 / 设置口令页圆点背后的黑色正方形：`PinDots` 点亮态原先给 13px 圆点叠加 `Circle().shadow(radius: 18)`，部分机型把阴影渲染成方块；改为用 21px / 17px 两层半透明粉色光圈（不再使用阴影）。
- 记录页按钮尺寸：Web 时长 / 标签 chip 统一为等宽等高的网格按钮（时长 5 列高 34px、标签 3 列高 34px，窄屏字号降到 11px）；鸿蒙 `Chip` 新增 `full` 属性让时长与标签按钮撑满各自栅格并单行省略，记录弹层改为可滚动内容 + 底部固定「保存这次记录」，不会再被裁切。
- 记录页「起飞时间」现在可选：Web / 安卓点击时间行打开日期 + 时间选择弹层（附「现在 / 1 小时前 / 昨晚此刻」快捷项，不允许未来时间），保存时使用所选时间；鸿蒙点击时间行依次弹出系统 `DatePickerDialog` 与 `TimePickerDialog`，保存时写入所选时间。

### 新增

- 起飞网址支持名称与图标：添加弹层新增「名称（可选）」输入框；列表与记录页快选优先显示名称，并自动读取 `https://<域名>/favicon.ico` 作为图标（加载失败回退为首字母圆角图标）。网站名称 / 回收站数据纳入双端存储与旧数据兼容，隐私说明同步注明仅读取 favicon 时会请求对应网站。
- 记录页快捷选择与添加入口：快选网址显示名称，并在末尾固定提供「＋ 添加网址」，点开添加弹层时不丢失当前记录草稿；保存后快选列表自动刷新。
- 没有可用浏览器时的打开方案：鸿蒙改用应用内 `Web` 页面（顶部显示名称 / 域名与关闭按钮、支持返回键先在网页内后退），并申请 `ohos.permission.INTERNET`；安卓在外部浏览器无法启动时自动回退到应用内 WebView 打开并可返回应用，同时申请 `INTERNET` 权限以加载图标与网页。
- 网址左滑删除：Web / 安卓在网址行上左滑露出红色垃圾桶按钮，再向左滑一次（或点垃圾桶）移入回收站；鸿蒙用 `PanGesture` 实现同样的左滑露出与再滑删除。
- 回收站与反贤者模式（双端）：网址页右上角改为「回收站」入口并显示数量；回收站内可逐个「恢复」；点「清空回收站」不会立刻清空，而是进入「反贤者模式」弹层，要求用户手打「我错了，我不该删掉网址」（空格与中英文逗号自动归一），输对后把回收站里的网址全部恢复到列表并提示「已忏悔 · 网址都回来了」，输错则提示继续忏悔。回收站中的网址不会出现在排行与快选中，但历史记录仍保留。

### 自检

- Web / 安卓端无头 Edge 端到端断言由 77 项扩到 101 项，全部通过、0 条 JS 报错：新增网址名称与 favicon 地址、回收站入口与计数、记录页快选与跳转添加、点击快选填入、时间选择、按钮等宽等高、左滑露出 / 再滑删除、垃圾桶点击、回收站恢复、反贤者模式错误 / 正确忏悔、鸿蒙与安卓源码静态核对（圆点无 shadow、内嵌 Web、权限声明等）。
- 双端纯逻辑对拍由 24 项扩到 28 项全部通过：新增 `inTrash` / `siteName` / `siteLabel` / `faviconUrl` 与 `addSite` / `deleteSite` / `restoreSite` 的增删恢复状态、回收站过滤后的 `siteStats` / `quickSites` 比对。
- 鸿蒙端通过 `build-hap.sh` 编译校验（本机无真机 / 模拟器，未做真机界面截图）；已知平台差异（保留）：登机牌保存路径与提示文案、选图 / 剪贴板失败提示、隐私说明存储介质措辞（localStorage / 设备本地）不同。

### 版本

- Android versionCode 31 / versionName 1.0.30，鸿蒙 versionCode 31 / versionName 1.0.30。

## [1.0.29] - 2026-12-21

### 修复

- 鸿蒙端补齐与安卓 / Web 的界面与交互差异（逐文件对照 + 纯逻辑对拍后修正）：
  - 数据层：`quickSites()` 最多返回 3 条（原先 6 条）；`weekInfo()` 的最常心情在并列时按插入顺序选取（原先按 Map 数字键升序，与 Web 不一致）；`growthInfo()` 增加 `nextName` 供成长页显示下一级名称；「我的」页页脚版本号改读 `APP_VERSION`（原先写死 `v1.0.24`）。
  - 日志页：搜索框移到页头下方、日历卡片之前（与 Web 顺序一致）；日历底部统计行在无数据时隐藏。
  - 当天日志弹层（`DaySheet`）：kicker 改为 `DAY LOG · N 次`，空态显示 `DAY LOG`（原先恒为 `DAY LOG · 0`）。
  - 本周航迹（`ReportSheet`）：「知道了」按钮改用统一的红色渐变主按钮（原先为绿色）；柱状图高度按 100% 比例换算（原先 96%），顶部内边距相应下调。
  - 鹿角成长（`GrowthSheet`）：升级提示改为「再起飞 N 天，长成{下一级名}」；卡片底色改为绿→金渐变叠加卡片色；底部「完成」按钮补 14px 上边距。
  - 相册（`GallerySheet`）：改为双列正方形卡片，时间以半透明胶囊叠在图片左下角；空态改为图标。
  - 目的地收集（`DestinationsSheet`）：空态改为图标；卡片宽度与间距对齐双列栅格。
  - 每周挑战（`ChallengesSheet`）：列表与底部按钮补足间距。
  - 成就（`AchievementsSheet`）：改为与 Web 一致的双列竖向卡片（图标在上、名称 / 条件 / 进度值 / 进度条依次向下），「完成」按钮改为红色渐变主按钮（原先为绿色）。
  - 涂装（`SkinsSheet`）：kicker 补全为 `THEMES · 星尘兑换`。
  - 网址（`SitesView`）：页头补上数量胶囊「N 个」；添加弹层补 `NEW DESTINATION` 标题与关闭按钮。
  - 记录弹层（`RecordSheet`）：标题与时间改为上下两行（原先左右同排），保存按钮上边距 8px。
  - 登机牌（`ResultSheet`）：回顾模式下副标题去掉多余的「航班 」前缀；今日首飞的震动改为与 Web 一致的「18ms + 停顿 40ms + 24ms」两段节奏。
  - 首次引导（`OnboardView`）：第 3 步自动聚焦昵称输入框（与 Web 一致）。
  - 全局：Toast 显示时长由 1900ms 调整为 2200ms（与 Web 一致）。

### 自检

- 新增双端纯逻辑对拍脚本：用 DevEco 自带 TypeScript 转译鸿蒙 `Data.ets`，与从 `deerly/web/app.js` AST 抽取的纯函数在空库、单条、演示库、边界组合与 4 个随机库共 7 组夹具上逐项比对（`weekInfo`、`growthInfo`、`destinationStats`、`weeklyChallenges`、`achievements`、`frequencyText`、`beatText`、`beatPercent`、`streakDays`、`flightDays`、`siteStats`、`quickSites` 及哈希 / 网址规范化 / 时间格式 / 时段 / 问候 / 频率参考 / 航班号 / 皮肤插画索引等辅助函数），24 项全部通过。
- 鸿蒙端本轮所有改动通过 `build-hap.sh` 编译校验（本机无真机 / 模拟器，界面只做源码对照，未做真机截图）；Web 端 77 项端到端断言重新跑通、控制台无报错。
- 已知平台差异（保留）：登机牌保存安卓走下载 / 提示「已保存登机牌」，鸿蒙走系统相册确认框（「已取消保存」「已保存到相册」「保存失败：…」）；图片选择失败提示分别为「图片读取失败」「选择图片失败」；鸿蒙打开网址失败提示「没有可用的浏览器」；数据库隐私说明中存储介质措辞不同（localStorage / 设备本地）；鸿蒙日志页保留了未挂载的列表 / 删除回调（与 Web 同样没有列表删除入口）。

### 版本

- Android versionCode 30 / versionName 1.0.29，鸿蒙 versionCode 30 / versionName 1.0.29。

## [1.0.28] - 2026-12-21

### 修复

- 鸿蒙端设置口令页与圆点锁屏对齐安卓 / Web 效果：
  - 口令圆点补齐点亮时的 4px 粉色外环（21px 底圈）与 18px 红色光晕；去掉错误时的粉色变色（安卓 / Web 错误态只晃动、不变色），改为 360ms 左右晃动 `-7px → 7px → 0` 动画（`.dots.shake`）。
  - 设置口令页去掉圆点行上方多余的 24px 外边距，标题与圆点间距改为与安卓 / Web 一致的 8px + 8px；标题「再输一次」改为首次输入完成 180ms 后切换；两次不一致时圆点保持点亮晃动 380ms 后再清空并提示「两次不一样」。
  - 圆点锁屏页去掉多套的外层 14px 内边距，改为与安卓 / Web `.pin` 一致的 `30px 26px` 内边距垂直居中；「鹿」标记字号 32 → 34，副标题下边距 4px。
  - 口令键盘按键改为 27px 字号（不再因屏宽缩小到 25px）、柔和投影与顶部 1px 高光边，退格键图标 18px；错误态点按时不再提前取消输入态。
- 鸿蒙端「鹿角成长」瓷砖的自绘鹿角 `Path` 改为鸿蒙官方符号库图标 `sys.symbol.leaf_fill`（66px 白色），卡片渐变与径向光晕保持不变。
- 鸿蒙端首页补齐安卓 / Web 的「查看起飞记录」入口，点击切换到日志页。

### 自检

- 对双端功能与文案做了逐项对照：皮肤、成就 14 项、鹿角成长 8 级、每周挑战 5 项、目的地统计、频率参考与参考依据等数据一致；修正了鸿蒙端口令圆点错误态颜色 / 缺失晃动、间距 32px 偏大、首页缺少记录入口等差异。鸿蒙端本次改动均通过 `build-hap.sh` 编译校验（本机无真机 / 模拟器，未能真机截图验证）。

### 版本

- Android versionCode 29 / versionName 1.0.28，鸿蒙 versionCode 29 / versionName 1.0.28。

## [1.0.27] - 2026-12-21

### 修复

- 以 0 开头的 4 位口令（如 `0123`、`0000`）在计算器外壳下无法解锁：计算器输入前导 0 时会把 0 替换掉，导致只能显示 3 位（甚至只剩 1 个 0）。安卓 / Web 与鸿蒙两端改为在 4 位以内保留前导 0（输入 0 后再按 5 显示 `05`，仍可正常参与计算），可完整输入 4 位并用 `=` 解锁。
- Web / 安卓登机牌结果页点击「换个目的地」后，下方用户信息区里的「目的地」仍停留在旧值；现在同步刷新（鸿蒙版本就以状态渲染，不受影响）。

### 自检

- 用无头 Edge 对 Web / 安卓前端跑了一遍端到端流程（首次引导、设置与修改口令、计算器与圆点两种锁屏、记录并上传图片生成登机牌、换目的地 / 隐藏时间、日历与当天日志、搜索、周报及两处参考依据、网址新增与排行、成就 / 涂装 / 导出、首页四个瓷砖、清空数据、320px 窄屏布局），共 77 项断言全部通过，控制台无报错。

### 版本

- Android versionCode 28 / versionName 1.0.27，鸿蒙 versionCode 28 / versionName 1.0.27。

## [1.0.26] - 2026-12-21

### 修复

- 安卓 / Web 设置 4 位口令页（`#obDots`）的 4 个口令圆点原来固定在左侧，与居中的标题、副标题和数字键盘不对齐；`.dots` 由 `margin: 8px 0 26px` 改为 `margin: 8px auto 26px`，圆点行按 152px 固定宽度水平居中，解锁页（`.pin`）保持一致。

### 版本

- Android versionCode 27 / versionName 1.0.26，鸿蒙 versionCode 27 / versionName 1.0.26。

## [1.0.25] - 2026-12-21

### 变更

- 鸿蒙底部 Dock 由标准 `Tabs` 改回官方 HDS `HdsTabs`，并通过 `systemMaterialEffect`（`hdsMaterial.MaterialType.ADAPTIVE` / `MaterialLevel.ADAPTIVE`）启用系统材质，实现 README 所述的「液态玻璃悬浮底栏」；`barFloatingStyle` 同时设置 `gradientMask: { maskColor: '#00000000', maskHeight: 0 }`，关闭默认渐变遮罩，避免 v1.0.23 的 Dock 背后黑色遮罩回归，悬浮胶囊位置保持 `barSideMargin: 24` / `barBottomMargin: 20`。
- 双端登机牌结果页补齐 README「频率参考」：在卡片信息区下方恢复「本周 N 次 · 低于 / 接近 / 高于 / 远高于参考（N 岁）」提示条与「参考依据」入口，说明数据来源、分档规则与局限；结果页不显示「打败同龄人百分比」。
- 「本周航迹」弹层继续保留 v1.0.24 的“约打败 XX% 同龄人”娱乐估算与对应「参考依据」；两处参考文案拆分为 `FREQ_REF_SOURCE`（频率分档）与 `FREQUENCY_SOURCE`（同龄估算）。

### 版本

- Android versionCode 26 / versionName 1.0.25，鸿蒙 versionCode 26 / versionName 1.0.25。

## [1.0.24] - 2026-12-21

> **⚠️ 后续修订**：周报的「约打败同龄人」娱乐估算保留；登机牌结果页在 v1.0.25 恢复「最近 7 天频率参考」与「参考依据」，不再显示打败百分比。

### 变更

- 彻底移除 Dock 背后的黑色遮挡：Web 端把「查看起飞记录」整体上移，胶囊 Dock 再上移 10px 并收紧阴影；鸿蒙端改用标准 `Tabs` 浮动样式，显式设置 `maskColor` 透明、`maskHeight` 为 0，避免默认黑色遮罩。
- 首页统计区重做为 Apple 摘要式「主卡 + 双小卡」：起飞天数使用左侧大卡承载大数字，星尘与本周起飞叠放为右侧两张紧凑卡，双端同步。
- 「本周航迹」不再显示星尘：改为“本周 N 次 · 约打败 XX% 同龄人”，保留 Twenge 等（2017）GSS 数据源，按泊松分布做娱乐估算，并在弹层内提供「参考依据」说明；频率 / 同龄参考同时从登机牌结果页移除。
- 登机牌结果页在卡片下方新增用户信息区：展示记录图片、昵称、性别、年龄、目的地、心情、时长、网址、标签与心得，内容全部来自用户填写；「我的」页新增性别设置（男 / 女 / 其他 / 保密）。
- 鸿蒙「鹿角成长」瓷砖由「鹿」字改为鹿角路径图标；解锁口令圆点改为与安卓端一致的 13px 圆点、16px 间距、152px 固定宽度与红色光晕。
- README 首页截图同步替换为 v1.0.24 版本。

### 版本

- Android versionCode 25 / versionName 1.0.24，鸿蒙 versionCode 25 / versionName 1.0.24。

## [1.0.23] - 2026-12-21

### 变更

- 底部 Dock 从接近通栏的深色条改为居中悬浮胶囊：Web 端收窄到 `min(360px, 100% - 40px)`，鸿蒙端通过 `barSideMargin` 留出两侧边距，降低 `barBottomMargin`；两端同时减少页面底部占位，消除 Dock 后面大块黑色。
- 安卓：状态栏 / 导航栏改为透明，启用沉浸式布局（`setDecorFitsSystemWindows(false)`），WebView 延伸到系统栏下方；页面通过 `env(safe-area-inset-*)` 避开刘海、状态栏和手势条，深色图标改为白色。
- 鸿蒙：主窗口启用全屏布局，系统栏透明且内容为白色；读取 `TYPE_SYSTEM` 避让区并写入 `safeTop` / `safeBottom`，根布局按安全区内边距排布，支持避让区变化监听。
- README 首页截图同步替换为悬浮 Dock 版本。

### 版本

- Android versionCode 24 / versionName 1.0.23，鸿蒙 versionCode 24 / versionName 1.0.23。

## [1.0.22] - 2026-12-21

### 变更

- 首页「起飞天数 / 星尘 / 本周起飞」统计区改为 Apple Health 摘要卡片风格：由一整块带竖线分隔的深色卡改为三张独立磨砂小卡，去掉分隔线，采用彩色图标徽章、白色大数字与灰色标签。
- 三张卡分别使用绿 / 金 / 红作为图标与光晕色，数字统一为白色等宽数字，强化层次且不再让星尘数字单独跳红。
- 双端同步更新，数据口径不变；README 首页截图同步替换。

### 版本

- Android versionCode 23 / versionName 1.0.22，鸿蒙 versionCode 23 / versionName 1.0.22。

## [1.0.21] - 2026-12-21

### 修复

- 鸿蒙口令圆点改为固定宽度、固定尺寸的四格布局，移除缩放、阴影与位移抖动动画；错误态改用颜色区分，不再拉伸或错位。引导页设置口令与锁屏解锁共用同一组件。
- 鸿蒙首页「为你准备」瓷砖区显式启用水平滚动，并给出瓷砖行的完整内容宽度与嵌套滚动策略，避免外层纵向滚动抢占手势导致只能上下滑动。
- 鸿蒙添加起飞网址的记录页粘贴按钮改为不透明深色背景与合规字号，避免安全组件因样式相似或字号过小授权失败；剪贴板读取改为在授权成功回调内同步执行，不再因异步丢失临时权限。记录弹层中的网址粘贴同步修复。

### 版本

- Android versionCode 22 / versionName 1.0.21，鸿蒙 versionCode 22 / versionName 1.0.21。

## [1.0.20] - 2026-12-21

### 修复

- 安卓 / 鸿蒙每次进入应用都回到首页，解锁后不再停留在上次离开的页签，方便直接记录。
- 安卓 / Web 添加起飞网址按钮移出带切页动画的页面容器，改为相对主界面定位，消除切页时闪烁。
- 日志页本周航迹与日历之间恢复 14px 间距，双端对齐。
- 「我的」页涂装、成就两行改为占满整行并左对齐，右侧箭头与其他设置行保持一致。
- 底部 Dock 文案统一为「我的」。
- 鸿蒙起飞网址列表改为与安卓一致：红色渐变序号、透明卡片、无右侧箭头。

### 版本

- Android versionCode 21 / versionName 1.0.20，鸿蒙 versionCode 21 / versionName 1.0.20。

## [1.0.19] - 2026-12-21

### 修复

- 安卓 / Web 底部 Dock 原按 3 列布局，但实际有 4 个页签，导致「我」换行并与下一行重叠；改为固定 4 列，并增加 `minmax(0,1fr)`、页签最小宽度和文字不换行约束。
- 在 320px 视口验证四个页签等宽、同一行且完整位于屏幕内。

### 版本

- Android versionCode 20 / versionName 1.0.19，鸿蒙 versionCode 20 / versionName 1.0.19。

## [1.0.18] - 2026-12-21

### 变更

- 首页「为你准备」四个瓷砖保留原有封面尺寸、间距与标题排版，内容改为由记录自然衍生的「鹿角成长」「鹿相册」「目的地收集」「每周挑战」，不再重复设置页入口。
- 双端新增四个内容页：按累计起飞天数展示鹿角等级与成长进度；汇总记录中的配图并回看登机牌；按目的地统计次数并回看最近记录；展示最近 7 天的记录挑战与完成进度。
- 四个首页瓷砖实时显示当前等级、照片数量、目的地数量与挑战完成数，全部基于现有本地记录，不新增权限、网络或后端。
- 构建脚本自动将 APK 与 HAP 复制到对应版本的 `dist/` 文件名。

### 修复

- 鸿蒙相册沿用日志的 `file://` 本地文件 URI 加载记录图片。
- 清理首页计算器快捷入口遗留的强制计算器状态。
- 修复每周挑战关闭按钮的属性引号。

### 版本

- Android versionCode 19 / versionName 1.0.18，鸿蒙 versionCode 19 / versionName 1.0.18。

## [1.0.16] - 2026-12-21

### 修复

- 鸿蒙口令圆点改为固定宽度并居中，每个输入位占位尺寸一致，修复输入密码时圆点被拉伸到屏幕两侧的问题；引导页与锁屏共用该组件。

### 变更

- 双端首页恢复「为你准备」横向瓷砖区，包含本周航迹、起飞网址、涂装与电子登机牌；主封面补回记录提示，保留新版四页签与统计卡。
- 登机牌结果页移除「打败了 XX% 的同龄人」，改为「本周 N 次 · 低于 / 接近 / 高于 / 远高于参考（年龄）」；未填年龄时不标注同龄人。
- 新增「参考依据」说明页：引用 Twenge, Sherman & Wells（2017）及 GSS 1989–2014（N = 26,620），公开 DOI、插值方式、自定义分档阈值与文化年代局限；明确不是同龄人百分位、正常范围或健康建议。

### 版本

- Android versionCode 17 / versionName 1.0.16，鸿蒙 versionCode 17 / versionName 1.0.16。

## [1.0.15] - 2026-12-21

### 变更

- 双端首页统计放大重排：图标、数字、名称分层展示，提升本周起飞、星尘与起飞天数的可读性。
- 双端记录页改为单屏紧凑布局，取消上下滚动，缩小配图与留言区，保留完整记录流程。
- 双端网址页新增右下角添加按钮，以及输入框、粘贴、保存的添加弹层；自定义网址与记录网址统一统计。
- 双端点击网址记录通过系统浏览器打开；安卓 WebView 仅拦截外部 HTTP/HTTPS 地址，本地页面仍留在应用内。
- 日志页调整为搜索、日历、本周航迹，移除搜索下方重复记录列表；搜索用于筛选日历中的记录日期。
- 成就更名为「初尝起飞」「十日飞行员」「半百机长」等 14 项趣味名称，入口合并到「我的」资料卡；网址成就改为按不同网址数量计算。

### 修复

- 鸿蒙 HDS Dock 改用正常/选中双态 `SymbolGlyphModifier`，恢复四个页签图标并保留沉浸光感。
- 鸿蒙密码圆点强化尺寸、颜色、光晕和按压缩放反馈，使用稳定属性传递输入进度。
- 鸿蒙恢复锁屏解锁淡出缩放、主页进入动画和 HDS 页签切换动画。
- 删除网址空状态中的解释性句子。

### 版本

- Android versionCode 16 / versionName 1.0.15，鸿蒙 versionCode 16 / versionName 1.0.15。

## [1.0.14] - 2026-12-21

### 变更

- 双端删除整页星图与星图成就，保留星尘和涂装兑换；首页统计改为起飞天数、星尘、本周起飞。
- 首页重新排版：移除「为你准备」图标瓷砖；本周航迹并入日志页顶部，起飞网址移到原星图的 Dock 位置，涂装移到「我的」，电子登机牌从日志记录进入。
- 鸿蒙底部 Dock 改用官方 `HdsTabs` 悬浮页签，接入 `systemMaterialEffect` 的 `ADAPTIVE` 沉浸光感材质，修复点击后选中态不跟随。
- 记录网址输入框新增粘贴按钮：安卓使用系统剪贴板，鸿蒙使用官方 `PasteButton` 安全控件，无需申请受限剪贴板权限。

### 修复

- 鸿蒙口令输错后的错误反馈期间不再吞掉新输入，下一次按键会清空错误状态并正常显示红点。
- 成就改为 14 项，逐项显示与统计算法一致的解锁条件；移除星图相关成就。

### 版本

- Android versionCode 15 / versionName 1.0.14，鸿蒙 versionCode 15 / versionName 1.0.14。

## [1.0.13] - 2026-12-21

### 变更

- 双端彻底清理解释性文字：删除日历图例、空态句子、输入占位说明、确认弹层补充说明、票面与分享图底部小字、涂装副说明和周报总结段落；保留标题、必要数据与操作名称，提示统一改为图标。
- 首页与日志的数据展示改为图标加数字；鸿蒙使用 HarmonyOS Symbol，安卓使用内联 SVG。

### 新增

- 「我的」新增成就页（双端）：16 项记录向成就，仅显示图标、名称、数字进度与进度条；根据累计记录、连续天数、时段、留言、网址、图片、单日/周次数、时长与星图自动解锁，无说明文案。

### 版本

- Android versionCode 14 / versionName 1.0.13，鸿蒙 versionCode 14 / versionName 1.0.13。

## [1.0.12] - 2026-12-21

### 修复

- 鸿蒙版登机牌改用原生 ArkUI 组件重绘（不再用 Canvas 画字），修复票面文字完全不显示的问题；票面改为「DEERLY AIR / 此刻 → 目的地 / 航班·登机·登机口·座位 / 条码 / 登机牌 NO.」结构，保存登机牌改为截取原生票面生成 PNG 存入相册。

### 新增

- 每次起飞可添加一张图片（双端）：从相册选图，安卓复制压缩后随记录保存在本机、鸿蒙复制到应用私有目录；日志与当天记录的左侧封面显示图片缩略图，登机牌票面会嵌入图片并随分享图一起保存。
- 「我的」新增年龄（18–99，可不填），只保存在本机。
- 登机牌结果页新增「打败了 XX% 的人」：按单次时长、累计起飞次数与连续记录天数合成综合评分，对比离线预置分布（纯娱乐，非真实统计）；填写年龄后显示「打败了 XX% 的 XX 岁同龄人」。

### 版本

- Android versionCode 13 / versionName 1.0.12，鸿蒙 versionCode 13 / versionName 1.0.12。

## [1.0.11] - 2026-12-20

### 变更

- 首页「电子登机牌」瓷砖图重画（双端）：由米色虚线卡片改为迷你登机牌卡片（DEERLY AIR / 登机牌 / 条码 / NO.014 + 虚线副券与纸飞机图标，倾斜 -6°）；鸿蒙端图标改用 HarmonyOS Symbol `paperplane_fill`。
- 逐字清理多余的文案与提示（双端）：删除结果页「顺便说一句」与 `CARE` 文案库、周报「本周一句」与 `TOWER` 文案库、星图收集卡与《极夜航线》短篇（`STORY`）、记录弹层「自动填入」与各输入框副标小字、首页瓷砖「这周还没起飞 / 记录常去的网站 / 翻出最近一张」等改直白（本周 N 次 / 暂无记录 / 查看最近一张）。
- 各类 Toast、确认文案、占位符、导出与网址面板说明统一缩短为直白表述（如「口令不对」「已复制」「两次不一致」「本周小结：共 N 次…」「还没有记录过网址。」）。
- 登机牌底部小字改为「仅供娱乐 · 仅存本机」，结果页标题改为「登机牌已生成」，星图未点亮提示改「今日已点亮」。

### 版本

- Android versionCode 12 / versionName 1.0.11，鸿蒙 versionCode 12 / versionName 1.0.11。

## [1.0.10] - 2026-12-20

### 变更

- 日历点击改为始终进入当天记录（双端）：当天没有记录时打开「当天」二级弹层并显示空态「这天没有记录」，不再只弹一句提示；有记录时列出当天条目，点任意一条即可查看对应登机牌。
- 删除多余的操作提示：计算器锁屏下方「输入 4 位口令，按「=」解锁」、日志页标题「点日期看当天」、首页封面副标题「点一下，记录这次起飞」；日志空态、搜索无结果、日历本月空态、星图收集说明与 Toast 去掉啰嗦的补充句。

### 版本

- Android versionCode 11 / versionName 1.0.10，鸿蒙 versionCode 11 / versionName 1.0.10。

## [1.0.9] - 2026-12-20

### 修复

- 鸿蒙版「设置口令」引导页布局错位：步骤二 / 三内容改为水平居中，口令键盘按屏宽自适应（3 列、最大宽度 252vp、键径随屏宽缩放），步骤一、昵称输入框不再偏左。
- 鸿蒙版登录页口令键盘同步改为按屏宽自适应，错误时圆点左右抖动。

### 变更

- 鸿蒙原生版对照 APK（web 版）逐项补齐动效：全局 4 个模糊色块缓慢漂移（四种涂装各自取色）；按钮 / 瓷砖 / 封面 / 日志项 / 日历格 / 涂装卡 / 页签 / 计算器与口令按键均带按压缩放或变色反馈；引导页与页签切换淡入上移；弹层遮罩淡入、卡片自底部滑入滑出；提示改为自绘胶囊 Toast（底部弹出、缩放回弹）；输入框聚焦描边；评分圆点与选中 Chip 过渡；错误输入抖动。
- 鸿蒙原生版图标改用华为官方 HarmonyOS Symbol（`SymbolGlyph`）：底部页签（首页 / 日志 / 星图 / 我）、关闭按钮、删除键、计算器运算符与等号、搜索、日历翻月、播放按钮、瓷砖插画等；计算器运算符与 web 版保持一致为线条图标。
- 弹层细节对齐：记录弹层的时长改 5 列等宽、标签改 3 列网格、评分圆点加光晕；涂装卡补径向高光与白色高光斑；首页封面补径向高光层与底部渐暗层、瓷砖补渐变高光；星图卡片补紫 / 红径向光晕；底部页签栏改半透明毛玻璃与投影。
- 版本号：Android versionCode 10 / versionName 1.0.9，鸿蒙 versionCode 10 / versionName 1.0.9。

## [1.0.8] - 2026-12-20

### 变更

- 鸿蒙版重写为原生 ArkUI / ArkTS 实现，不再使用 WebView 壳与 rawfile 网页（`rawfile` 只保留提示音 `ding.wav` / `star.wav`）；界面、弹层、登机牌 Canvas、提示音、振动与相册保存全部原生实现，功能与安卓版对齐。
- 日历从星图页移到日志页，跟随日志一起展示；点具体日期弹出当天日志（`ovDay` 对应原生弹层），再点其中一条即可查看该次登机牌；星图页只保留 88 星图、四季进度与收集卡。
- 双端删除代码里多余的注释，界面上「小提示」一类文案重写为更轻松、幽默的说法（结果页「顺便说一句」、周报「本周一句」等），并移除早已不用的每日一签残留数组。

### 新增

- 鸿蒙原生工程新增 `common/Data.ets`（数据模型、Preferences 存储、文案、星图与周报算法）与 `view/` 下的原生视图：引导 `OnboardView`、计算器外壳 / 口令锁 `LockView`、首页 `HomeView`、日志 `LogView`、星图 `StarsView`、我的 `MeView`，以及记录 / 结果 / 当天日志 / 涂装 / 周报 / 文本弹层。
- 鸿蒙端登机牌用原生 Canvas 重绘，并通过系统相册确认框保存 PNG；提示音由 `deerly/make-sounds.py` 生成。
- `sync-web.sh` 只再同步到 `android/assets`；`build-hap.sh` 不再同步网页，默认版本号 1.0.8。

### 版本

- Android versionCode 9 / versionName 1.0.8，鸿蒙 versionCode 9 / versionName 1.0.8。

## [1.0.7] - 2026-12-20

### 新增

- 鸿蒙版（HarmonyOS，`deerly/harmony/`）：Stage 模型 ArkTS 工程，WebView 加载本地 rawfile 页面，与安卓版共用同一套 `deerly/web` 前端，功能与 v1.0.6 完全对齐（本月日历、88 星图、涂装弹层、起飞网址、本周航迹、口令计算器外壳、登机牌、导入导出）。
- 鸿蒙桥接 `window.DeerBridge` 与安卓端同名同签名：`vibrate(ms)` 走系统振动、`toast(msg)` 走系统提示、`saveImage(b64, name)` 把登机牌 PNG 解码后写入应用缓存，再经系统相册确认框保存到相册（无需申请相册写权限）。
- `deerly/build-hap.sh`：一键同步前端并调用 DevEco Studio 的 `hvigorw` 构建 HAP；`deerly/sync-web.sh`：把 `deerly/web` 同步到 Android `assets/` 与鸿蒙 `rawfile/`。
- `deerly/make-icons.py` 追加生成鸿蒙分层图标：`background.webp`（整幅苔藓渐变）、`foreground.webp`（透明底宋体「鹿」）、`app_icon.webp`（圆角方形备用）。
- 鸿蒙端仅申请 `ohos.permission.VIBRATE`，不申请网络权限，完全离线；开启系统备份/恢复扩展。

### 变更

- 双端版本号统一为 1.0.7（Android versionCode 8、鸿蒙 versionCode 8）。
- `vibrate()` 调原生桥前把数组节奏折算成单次时长（取第一段），修复点亮星星等带节奏的震动在安卓 / 鸿蒙原生端无效的问题；浏览器端仍使用 `navigator.vibrate` 的数组节奏。
- 新增 `window.__deerToast`，供原生桥异步完成（如鸿蒙相册确认框）后回调应用内提示；`saveImage` 同步返回前的占位提示改为「正在保存登机牌…」。
- README 增补鸿蒙版结构、双端同步约定与 HAP 构建 / 签名说明。

## [1.0.6] - 2026-12-20

### 新增

- 星图页顶部新增本月日历：有记录的日期会被点亮，并按当天起飞次数分色（1 次苔绿、2 次琥珀、3 次及以上红）；今天用白圈标出，未来日期置灰；图例与本月汇总显示在日历下方。
- 日历支持 `‹` `›` 切换月份；点有记录的日期，下方显示当天起飞次数、主要心情与最近一次记录时间。

### 变更

- 原 88 星图移到日历下方，保留四季进度与收集卡。
- 星图页顶部小标题改为 `CALENDAR · STAR MAP`。

## [1.0.5] - 2026-12-20

### 变更

- 涂装从星图页拆出为独立底部弹层：首页「涂装」瓷砖直接打开弹层，不再跳转到星图；星图页只保留星图与收集进度卡。
- 首页「涂装」瓷砖副标题显示当前使用的涂装。
- 文案全面直白化，去掉自造黑话：
  - 「塔台」不再出现在界面中，昵称、引导、提示均改为普通说法；周报与保存后的提示条改为「本周一句」「小提示」。
  - 「鹿角工坊」→「涂装」，「发射台」→「首页」，「我的舱位」→「我的」，「机长留言」→「起飞记录」，「登机口令」→「解锁口令」，「塔台称呼」→「昵称」。
  - 按钮改为「开始使用」「保存这次记录」「知道了」等明确表述。
- 星图页标题不再拼接涂装名，改为简洁的「星图」。

## [1.0.4] - 2026-12-20

### 修复

- 计算器等号键在旧版 WebView 上被压扁：`.calc-pad` 改用显式尺寸变量 `--k` 计算圆形按键宽高，不再依赖 `aspect-ratio` 的网格尺寸推导。
- 等号键样式类名由 `eq` 改为 `eqk`，尺寸与其它圆形按键一致。

## [1.0.3] - 2026-12-20

### 新增

- 全新自适应应用图标：苔藓绿渐变底 + 宋体「鹿」，含 `mipmap-anydpi-v26` 自适应图标与圆形图标。
- `deerly/make-icons.py`：一键生成各密度图标资源。

### 变更

- 计算器重写：按键改为内联 SVG 图标的圆形按钮；手写四则运算解析（先 ×÷ 后 +−，支持小数、`%` 后缀与前导负号，不使用 `eval`）。
- 口令外壳：输入口令后按 `=` 登机，按其它键重新开始。

## [1.0.2] - 2026-12-20

### 新增

- 起飞网址：记录时可选填网址，提供最近常用快捷选择、按次数排行弹层；网址只存本机，不显示在登机牌与分享图中。

### 变更

- 首页恢复 Apple Music 风格「为你准备」封面瓷砖（本周航迹 / 起飞网址 / 鹿角工坊 / 口令）。
- 移除「每日一签」入口。

## [1.0.1] - 2026-12-20

### 新增

- 页面切换过渡动画（`pageIn`，随切换方向滑入）。
- 起飞时长新增「1 小时+」选项。

### 变更

- 口令数字键盘加高，按键不再扁塌。
- 首页精简为整洁单列，移除杂乱模块。
- 标签改为 3×2 网格，每行填满。

### 修复

- 页面切换时入场动画偶发卡帧的问题。

## [1.0.0] - 2026-12-20

### 新增

- 首个可安装版本：Apple Music 风格界面（纯黑底、专辑封面式起飞主卡、红色强调色、玻璃悬浮底栏）。
- 起飞记录：时长、心情、标签、心得；保存后生成登机牌并可保存图片。
- 机长留言：日志列表、搜索、查看登机牌、删除。
- 星图：88 颗星分属四季，每次起飞点亮一颗；鹿角工坊涂装与星尘商店。
- 本周航迹周报、我的页面（昵称、口令、涂装、音效、导出 / 导入、清空）、口令计算器外壳。
- Android WebView 壳：包名 `com.deerly.app`，minSdk 26 / targetSdk 34，仅申请震动权限，完全离线。
