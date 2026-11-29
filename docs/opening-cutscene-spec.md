# Project TOWER 开局演出动画规格与分镜文稿

文稿对应版本 0.5.1 · 18 镜史诗开局（与王历132–142年新版世界观对齐）

本文档为 Project TOWER 开局背景故事演出动画的**唯一工程与美术执行蓝图**，供 Antigravity（分镜审校与原画生成）及 Codex CLI（像素烘焙、Godot 过场播放器与主流程接线）共同遵循。

---

## 一、概述与核心决策

- **实现方案（方案 D）**：引擎内 **16-bit 分层像素静画 + 同机位双帧关键帧切换 + 图层运镜/粒子**，并在末镜（`S18`）叠化衔接至实机 `TowerGrounds` 塔前营地。
- **总时长与节奏**：**82.0 秒**（18 个独立画面 `S01–S18`，其中 `S03`、`S04`、`S14` 配备同机位双帧 `a`/`b` 切换；`S01`、`S02`、`S18` 保持静态构图无镜头抖动）。
- **叙事策略（直演完整因果）**：
  - 完整交代：旧王国安宁与王都秩序 → 王历132年年迈国王命宫廷魔法师研制不死秘药 → 魔法师暗研禁忌黑魔法 → 王历133年黑魔法初成外泄引动边境魔物袭村 → 国王派遣领主埃德里克·沃恩率军镇守北境石塔防线 → 王历135年魔法师催动黑魔法阵召出魔物攻陷王都 → 白银骑士与王国精锐在宫门前与魔法师同归于尽 → 濒死魔法师发动禁术将残魂化作暗紫魔光射向北方，附身（侵占躯壳）北塔兵营的沃恩 → 被附身的沃恩召魔屠戮守军、兵营覆灭而他拄剑不倒 → 退入石塔案前日渐化作枯骨继续研究黑魔法 → 王历142年四人冒险小队踏入敞开的塔门从此音讯全无 → 数年后今日主角沿着断路走至塔门前。
- **文风规范**：严格对齐 [文本书写指导](writing-guide.md) 与 [本地化规范](localization.md)。
  - 中文采用**平实直白、去仙侠词（禁用“夺舍”“紫气”）**的表述，统一使用 `暗紫魔光`、`附身/侵占躯壳`、`魔物`、`紫水晶`；`S17` 明确包含「从此音讯全无」。
  - 英文采用**平实美式英语意译（Plain American English）**，统一 `Old Kingdom`、`Tower Gate`、`dark magic`、`monsters`，撇号统一使用 ASCII 直撇号 `'`。
- **交互与可访问性**：
  - 全程自动推进时间轴；
  - 右下角常驻跳过按钮（复用 `UI_END_SKIP` 样式，新增 `UI_OPENING_SKIP`），支持直接结束开场进入 `State.GROUNDS`；
  - 按确认键（`next`）支持**逐镜快进**至下一镜起点（不直接丢失剧情）；
  - 按返回/菜单键（`close`）正常弹出暂停菜单，同步暂停时间轴与音频；
  - 低画质模式（`not loc.high_quality`）自动关闭镜头震动、视差与粒子飘散，保留干净的画面切换与淡入淡出。

---

## 二、美术风格圣经（Style Bible）

### 1. 风格与画幅基准
- **风格参考母图**：
  - [title.png](../assets/edition/title.png)：暗灰玄武岩古塔轮廓、深普鲁士蓝与铅灰云层、暖琥珀门灯与窗缝紫光。
  - [tower_cutaway.png](../assets/upgrade/props/tower_cutaway.png)：16-bit PC-98 / SNES 暗黑奇幻手绘像素质感，聚类色块、阶梯状硬边轮廓、克制的抖动过渡（dithering）、左上受光逻辑。
- **输出规格**：统一 **`640 × 360` PNG**（16:9），Godot 内以 `TEXTURE_FILTER_NEAREST` 近邻放大至 `1280 × 720` 基准分辨率（验收兼容 `1152 × 648` 与 `960 × 540`）。
- **字幕安全区**：每张构图底部约 **15% 高度**（`640 × 360` 下约底部 `54px`，对应 720p 下约 `108px`）保持较暗或低信息量地面/阴影，供半透明深色字幕衬底覆盖而不遮挡主体人物与动作。
- **画面禁区**：严禁在图片内出现任何文字、字母、水印、边框、UI 图标或现代服饰元素。

### 2. 跨镜角色与场景视觉锚点
| 主体 | 固定视觉特征（所有出场镜头严格统一） |
| --- | --- |
| **旧王国国王** | 衰老、银白长须、头戴简朴厚重的暗金王冠、身披深暗红配暗金滚边长袍；坐于高大灰石王座上，常以逆光/高处压迫感呈现。 |
| **宫廷魔法师** | 身形偏瘦削、穿深靛灰连帽长袍（带暗银色旧王国星纹滚边）、手持细长暗铜/黑铁法杖；初期躬身克制，暗研及濒死时面容隐在兜帽阴影中，掌心与双瞳燃起高饱和暗紫魔焰。 |
| **领主埃德里克·沃恩** | 中年悍将体格、深铁灰厚重板甲配暗红/褐灰旧王国纹章披风、佩宽刃双手重剑；被夺舍前刚毅警觉，夺舍瞬间周身爆发暗紫邪气，退入塔内案前时手臂与半张面庞已显森白枯骨化（衔接 F10 `lord` 造型）。 |
| **白银骑士与王廷精锐** | 亮银色覆面头盔与板甲、深蓝/白披风；领头白银骑士执一柄纹饰华丽的亮银长矛（金色/蓝钢矛锷）。 |
| **魔物** | 呼应本作既有敌人造型：深紫黑粘液怪（Slime）、暗绿弯刀矮魔（Goblin）、灰骨术士/弓手及更大体型的角兽级巨型腐化魔物（`S07`/`S08` 压迫感主体）。 |
| **四人小队（背影）** | 对应 `LORE_KIT` 四人：重甲盾骑士莱昂、皮甲背弓女射手艾妲、兜帽法袍牧师米拉、长袍法杖法师索伦，并肩面朝敞开的古塔石门。 |
| **主角（背影）** | 衔接 `assets/upgrade/actors/hero.png`：深色旅人斗篷与围巾剪影，空手孤身站在断路尽头面向古塔。 |

---

## 三、18 镜完整分镜与双语文稿表（总时长 82.0s）

> 说明：时间轴按累加计算，总计 `82.0s`。`S03`、`S04`、`S14` 使用同机位双帧（`a` → `b`）表现关键帧动作切换。

| 镜号 | 起止时间 (时长) | 资产槽位 | 画面构图与动效 / 关键帧 | String ID | 中英双语字幕草案（中文 ≤ 32 字 / 英文 ≤ 95 字符） | 音频 Cue（复用现有总线） |
| --- | :---: | --- | --- | --- | --- | --- |
| **S01** | `0.0–4.8s` (`4.8s`) | `opening_01` | **B-roll 1 · 旧王国田野**：金秋谷地、农舍与延伸至北山脚的商道；0.5s 黑屏淡入，**静态构图无运镜** + 微风微粒 | `OPENING_01` | **中**：十余年前，旧王国边境安宁，田野与商道一直铺到北山脚下。<br>**英**：Over a decade ago, the Old Kingdom stood at peace, its fields and roads reaching the northern hills. | `0.0s`：`camp.ogg` 轻风底声渐入；`0.6s`：`grounds` 竖琴主题轻起 |
| **S02** | `4.8–9.6s` (`4.8s`) | `opening_02` | **B-roll 2 · 王都与王廷**：高踞山脊的中世纪灰石宫殿王廷，四周环绕层层低矮城郭；**静态构图无运镜** | `OPENING_02` | **中**：高踞城心的王廷号令四方，维系着王国的秩序。<br>**英**：High above the city, the Royal Court ruled the realm and kept order across the land. | 延续 `grounds` 音乐平稳推进 |
| **S03** | `9.6–15.2s` (`5.6s`) | `opening_03a`<br>`opening_03b` | **王廷会议（双帧关键帧）**：`03a` 高座国王抬手下令，烛火摇曳 → `12.2s` 切 `03b` 阶下宫廷魔法师深躬领命 | `OPENING_03` | **中**：王历132年，日渐衰老的国王召见宫廷魔法师，命他研制不死秘药。<br>**英**：In Year 132, the aging King summoned his Court Mage and ordered an elixir of immortality. | 音乐轻压低沉弦乐铺底；`12.2s` 轻微衣物摩擦/低沉弦落 |
| **S04** | `15.2–20.6s` (`5.4s`) | `opening_04a`<br>`opening_04b` | **暗研禁忌黑魔法（双帧关键帧 + 紫焰层）**：`04a` 密室案台摊开古旧禁书，魔法师低首凝视 → `17.8s` 切 `04b` 双手腾起暗紫魔焰与符纹 | `OPENING_04` | **中**：秘药久炼无果，魔法师在密室里暗中转向了禁忌的黑魔法。<br>**英**：When the elixir failed, the mage turned in secret to forbidden dark magic inside his chamber. | `17.8s`：`corruption_enter` 紫能暗涌；转入低沉悬疑氛围 |
| **S05** | `20.6–24.6s` (`4.0s`) | `opening_05` | **边境魔物袭村特写**：夜色下失火的村屋与扑近的魔物特写；轻微震屏 + 飘散火星 | `OPENING_05` | **中**：王历133年，黑魔法初成外泄，魔物在边境四起，夜袭山麓村落。<br>**英**：In Year 133, his dark magic leaked out; monsters rose along the border and raided foothill villages. | `20.6s`：火声 + 远处冲击音效（`elite_charge` / `arrow_impact` 低混） |
| **S06** | `24.6–28.8s` (`4.2s`) | `opening_06` | **领主率军北上行军特写**：重甲领主埃德里克·沃恩策队北上，旌旗与长枪林立；镜头平稳横移 | `OPENING_06` | **中**：国王派遣领主埃德里克·沃恩率军北上，进驻北境山谷的石塔防线。<br>**英**：The King dispatched Lord Edric Vane north with a garrison to hold the stone tower in the valley. | `24.6s`：沉稳行军踏步节奏（复用 `elite_step` 变体） |
| **S07** | `28.8–33.4s` (`4.6s`) | `opening_07` | **露台召唤（无魔物，旋转魔阵层）**：画面左侧宫廷魔法师立于宫殿露台催动黑魔法，右侧王都夜空浮现不详紫黑召唤魔法阵 | `OPENING_07` | **中**：王历135年，宫廷魔法师催动黑魔法阵，向王都召来大批魔物。<br>**英**：In Year 135, the Court Mage completed his dark circle and summoned hordes of monsters upon the capital. | `28.8s`：`crystal_rumble` 低频震鸣 + `lord` 战斗主题低铜管切入 |
| **S08** | `33.4–37.6s` (`4.2s`) | `opening_08` | **王都陷落**：昔日宫殿与低矮城郭烈火冲天，天际滚滚浓烟翻涌（独立火光/浓烟层 + 慢摇） | `OPENING_08` | **中**：魔物大军踏破城墙，王都很快陷入火海与浓烟。<br>**英**：The monsters broke through the walls, and the capital soon fell into fire and thick smoke. | `33.4s`：烈火轰鸣 + 远景坍塌重响 |
| **S09** | `37.6–41.6s` (`4.0s`) | `opening_09` | **王国精锐集结宫门前（背影）**：浓重阴沉灰暗天幕下，白银装甲精锐部队以**背影**面向燃火宫门前列阵，盾枪如林；镜头慢推 | `OPENING_09` | **中**：王国精锐赶到宫门前列阵，迎向失控的魔法师与魔物。<br>**英**：The Royal Elite rallied before the palace gates to face the rogue mage and his monsters. | `37.6s`：金属甲胄齐鸣 + `elite` 急促铜管 |
| **S10** | `41.6–45.6s` (`4.0s`) | `opening_10` | **宫殿大厅决战 · 长矛刺穿魔法师**：宫殿大厅内，中央白银骑士以华丽长矛贯穿魔法师胸膛，周围其余骑士正与魔物厮杀；`0.12s` 白闪 + 定格震动 | `OPENING_10` | **中**：领头的白银骑士杀入阵中，用长矛贯穿了魔法师的胸膛。<br>**英**：The leading silver knight broke through and drove a spear straight through the mage's chest. | `41.6s`：锐利穿刺冲击 + 瞬间抽空音乐尾响 |
| **S11** | `45.6–49.8s` (`4.2s`) | `opening_11` | **魔物合围精锐部队**：大量紫眼魔物从四面八方将缩成圆阵的白银精锐团团围住厮杀 | `OPENING_11` | **中**：成群魔物随即合围精锐部队，双方在宫门前同归于尽。<br>**英**：Swarms of monsters closed around the Royal Elite, and both sides fell together before the gates. | `45.6s`：沉重混战余韵渐弱 |
| **S12** | `49.8–54.4s` (`4.6s`) | `opening_12` | **近垂直俯拍 · 濒死魔法师发动禁术**：近乎垂直俯视视角，画面正中濒死倒地的魔法师双瞳骤燃暗紫魔光 | `OPENING_12` | **中**：弥留之际，魔法师发动禁术，将残魂化作暗紫魔光射向北方。<br>**英**：With his last breath, the mage cast a forbidden spell, hurling his soul north as dark violet light. | `49.8s`：`sky_darkening` 紫光能量呼啸起音 |
| **S13** | `54.4–58.8s` (`4.4s`) | `opening_13` | **俯拍兵营 · 领主被附身**：俯拍视角，左上角高台上的领主沃恩周身骤爆暗紫魔光，中间与右下角兵营中专心操练的士兵全未察觉 | `OPENING_13` | **中**：远在北塔兵营整军的领主沃恩，瞬间被暗紫魔光侵占了躯壳。<br>**英**：At the northern tower barracks, Lord Vane's body was instantly seized by that dark violet magic. | `54.4s`：`corrupt` + 低频紫能侵入爆音 |
| **S14** | `58.8–64.0s` (`5.2s`) | `opening_14a`<br>`opening_14b` | **附身唤魔 & 守军死战（双帧关键帧连切）**：`14a` 沿用 `S13` 俯拍兵营构图，左上高台领主向庭院挥手施放黑魔法唤出魔物 → `61.3s` 切 `14b` 兵营守军举盾挥剑拼死抵抗 | `OPENING_14` | **中**：被附身的领主唤出魔物攻向营地，惊变之下，守军拼死抵抗。<br>**英**：Possessed, he summoned monsters into the camp while the startled garrison fought back to the end. | `58.8s`：唤魔低吟 + `61.3s` 刀剑撞击拟音 |
| **S15** | `64.0–68.6s` (`4.6s`) | `opening_15` | **俯视角兵营惨状 · 领主拄剑不倒**：俯视角缓拉，兵营化作废墟、满地士兵与魔物遗骸，正中领主将重剑插地、顽强撑身不倒 | `OPENING_15` | **中**：恶战过后兵营化作废墟，只剩被附身的领主拄剑立在尸骸间。<br>**英**：After the slaughter, the barracks lay in ruins—only the possessed lord stood propped on his blade. | `64.0s`：混战音骤停，仅留冷风与 `rift` 孤冷弦音 |
| **S16** | `68.6–73.2s` (`4.6s`) | `opening_16` | **塔内案前 · 枯骨写书**：幽暗塔室孤灯下，手臂与半面已化作枯骨的领主执羽毛笔伏案书写；烛火微颤 | `OPENING_16` | **中**：他退入石塔深处，拖着日渐化作枯骨的躯体继续研究黑魔法。<br>**英**：He withdrew inside the tower, continuing his dark magic as his flesh withered to bone. | `68.6s`：轻微 `book_page` 纸笔沙沙声 + `rift` 环境底声 |
| **S17** | `73.2–78.0s` (`4.8s`) | `opening_17` | **王历142年 · 四人小队微仰视石塔**：岁月已抹平昔日兵营痕迹，宏伟石塔居中耸立、门开灯亮，四人冒险小队背影面向塔门 | `OPENING_17` | **中**：王历142年，一支四人冒险小队踏入敞开的塔门，从此音讯全无。<br>**英**：In Year 142, four adventurers stepped through the open Tower Gate—never to be heard from again. | `73.2s`：渐转回 `grounds` 竖琴动机 + `camp.ogg` 秋风 |
| **S18** | `78.0–82.0s` (`4.0s`) | `opening_18` | **今日 · 主角立于塔前 → 实机衔接**：`78.0–80.6s` 主角背影立于塔前石路静画；`80.6–82.0s` 叠化淡出露出实机 `TowerGrounds`，交还控制权 | `OPENING_18` | **中**：数年之后，今天，你沿着断掉的山路走到了这座塔门前。<br>**英**：Years later, today, you followed the broken mountain road right up to the Tower Gate. | `79.8s`：无缝过渡至实机 `TowerGrounds` 营地火声与风声 |

> **补充 UI 字符串**：
> - `UI_OPENING_SKIP`：`跳过` / `Skip`（右下角跳过按钮）
> - `UI_OPENING_NEXT`：`[{next}] 下一幕` / `[{next}] Next`（可选轻提示，需对齐 `localization.md` 的 `[{key}] 动作` 规范）

---

## 四、资产目录与烘焙规范

### 1. 目录规划
- **生图母稿目录**（受 `tools/art/.gdignore` 忽略，不进 Godot 资源系统）：
  - `tools/art/sources/opening/opening_01_raw.png` ~ `opening_18_raw.png`
  - 双帧副帧：`opening_03b_raw.png`、`opening_04b_raw.png`、`opening_14b_raw.png`（主帧命名为 `opening_03a_raw.png` 等或 `opening_03_raw.png` 均可，在脚本表中显式映射）
- **运行时烘焙图目录**（进入 Godot 导入并随包发布）：
  - `assets/upgrade/opening/opening_01.png` ~ `opening_18.png`（及 `opening_03b.png`、`opening_04b.png`、`opening_14b.png`）
  - 统一尺寸：**`640 × 360`** RGB/RGBA PNG
  - 附加程序化微特效（由 GDScript `_draw()` 或独立纹理节点实现，不增加生图负担）：旋转魔法阵叠层（`S07`）、白闪冲击帧（`S10`）、紫眼辉光脉冲（`S12`/`S13`）、飘散火星/秋叶微粒。

### 2. `tools/art/bake_opening.py` 规范（Phase 2 交付）
- 读取 `tools/art/sources/opening/*.png`；
- 按 16:9 居中裁切（Center-crop）并缩放至 `640 × 360`（保证像素集群锐利、无双线性模糊）；
- 可选轻量量化/色阶对齐，确保 21 张图在亮度、对比度与暗部黑位上统一；
- 幂等输出至 `assets/upgrade/opening/`，支持 `--check` 模式验证导出文件尺寸（全部 `640 × 360`）与完整性。

---

## 五、Godot 引擎接口与存档/测试契约

供 Phase 2 Codex CLI 对接使用，严格遵循项目既有规则：

1. **新增过场节点：`scenes/ui/opening_cutscene.tscn` + `scripts/opening_cutscene.gd`**
   - 挂载在 `game_ui.gd` 的 `transition` 图层内（仅在 `State.OPENING` 显示），位于 `transition_shade` 之上、`transition_reveal`/普通楼层标签在开场时隐藏。
   - 必须使用**时间驱动确定性接口**（不能只依赖不可逆的实时 `AnimationPlayer` 推进，以确保读档恢复 `data.transition` 和无头测试 `_process(delta)` 精确可控）：
     ```gdscript
     func setup(service: Node) -> void
     func show_at(elapsed: float, reduced_motion: bool) -> void
     func next_shot_time(elapsed: float) -> float # 返回下一镜起始时间；若已到最后一镜则返回总时长
     func clear() -> void
     ```
   - 音频触发：维护 `SHOT_TABLE` 常量数组（记录每镜 `start`、`duration`、`tex_a`、`tex_b`、`switch_at`、`text_key`、`motion`、`cues`）。当 `run_controller.gd` 推进 `previous -> time` 跨越某条 cue 的触发点时，统一调用 `sound.play(...)` 或 `sound.set_music(...)`，不绕过 `SoundManager` 总线。
   - 分辨率适配：根节点 `PRESET_FULL_RECT`（基准 `1280 × 720`），像素画 `TextureRect` 使用 `TEXTURE_FILTER_NEAREST` + `STRETCH_KEEP_ASPECT_COVERED`（并在外层裁剪 `clip_contents = true`，确保运镜缩放 `1.00→1.06` 不溢出黑边）；字幕条锚定底部居中，在 `1152 × 648` 与 `960 × 540` 下不遮挡跳过按钮且两行内安全换行。
2. **`scripts/run_cinematics.gd`**
   - 更新 `OPENING_TIME := 82.0`；
   - 更新 `MAX_TIME := maxf(OPENING_TIME, ENDING_TIME)`。
3. **`scripts/run_controller.gd`**
   - `State.OPENING` 初始必须隐藏 `grounds`、`features`、`actors`、`pickups`，**保持 `tests/test_mvp.gd` 断言成立**（`game.state == RunController.State.OPENING and not game.grounds.visible`）。
   - 在 `S18` 末段（`elapsed >= 80.6`）开始平滑降低开场遮罩透明度以露出即将进入的实机 `grounds`。
   - `ui.cinematic_skipped`：扩展支持 `State.OPENING`，点击跳过按钮直接执行 `_finish_transition()` 进入塔前营地。
   - 支持 `next` 动作在 `State.OPENING` 中快进 `transition_remaining` 至下一镜起点；同时更新 `_save_run()` / 读档恢复逻辑使 `data.transition` 可正常接续。
4. **本地化：`data/design/localization.xlsx` & `localization/game.csv`**
   - 新增 `OPENING_01` ~ `OPENING_18` 及 `UI_OPENING_SKIP` / `UI_OPENING_NEXT`，`_category` 为 `transition`，`_status` 设为 `draft`；
   - 运行 `python3 tools/import_localization.py --candidate --check` 与 `godot --headless --path . --import` 验证双语一致、变量合法、无 `placeholder`。

---

## 六、Phase 2 协作分工与验收门禁

### 1. 试画定标门禁（Phase 1 出口）
在生成全部 21 张图及启动 Codex CLI 前，先生成 **`S02（王都与王廷）`** 与 **`S04（密室暗研黑魔法）`** 两张试画，烘焙为 `640 × 360` 预览交由用户肉眼确认：
- 16-bit 像素颗粒度与边缘锐度；
- 色彩与 `title.png` / `tower_cutaway.png` 的一致性；
- 宫廷魔法师造型与紫焰氛围。

### 2. Phase 2 双线分工
- **Antigravity（本代理）**：
  - 按确认后的风格批量生成其余 16 镜 + 3 张双帧副帧（含分批肉眼审图与角色一致性重绘）；
  - 与 Codex CLI 产出合流，补充 `docs/worldbuilding.md`、`docs/asset-handoff.md`、`docs/art-production.md`；
  - 执行最终视觉截图复查与双分辨率双语验收。
- **Codex CLI（并行任务）**：
  - 实现 `tools/art/bake_opening.py`（支持占位图和真图烘焙）；
  - 实现 `scenes/ui/opening_cutscene.tscn` + `scripts/opening_cutscene.gd`；
  - 对接 `run_cinematics.gd`、`run_controller.gd`、`game_ui.gd`、`data/design/localization.xlsx`、`localization/game.csv` 与 `tests/test_mvp.gd`；
  - 跑通所有无头校验（`--import`、`import_localization.py --candidate --check`、`test_mvp.gd -- --candidate`、`test_settings.gd`）。

### 3. 最终验收标准
- [ ] `python3 tools/art/bake_opening.py --check` 通过，21 张运行时图均为 `640 × 360`。
- [ ] `python3 tools/import_localization.py --candidate --check` 与 `godot --headless --path . --import` 通过。
- [ ] `godot --headless --path . --script res://tests/test_mvp.gd -- --candidate` 与 `test_settings.gd` 全绿通过。
- [ ] 实机运行 `scenes/main.tscn`，在 `1152 × 648` 与 `960 × 540` 下核查中/英双语：画面像素锐利、双帧关键帧切换自然、跳过与逐镜快进正常、暂停与低画质降级正常、S18 衔接塔前营地顺滑。
