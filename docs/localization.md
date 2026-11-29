# Project TOWER 本地化规范

文稿对应版本 1.0.0 · Godot 4.7.2

[场景文本工作簿](../data/design/localization.xlsx)是可编辑原表，[双语 CSV](../localization/game.csv) 是游戏运行用的导出表。简体中文（`zh_CN`）是源文，美式英语（`en_US`）是译文。Engineer 接入字符串及变量，双语负责人确认用词和两列正文，QA 在对应构建中验证显示和交互。书写语气、人物声纹与文体标准见[文本书写指导](writing-guide.md)。

首次启动时英文系统使用美式英语，其余回退简体中文。已保存设置优先。缺译时运行时尝试简体中文并记日志，两种语言都缺失时显示可读兜底文字。

## 在线术语表与协作文档

**仓库内不维护游戏术语表副本，全部游戏术语以团队在线文档为准。** 离线审校交接副本按日期存放在项目同级 `Project-TOWER-Notes/` 目录中。

| 文档 | 用途 | 入口 |
| --- | --- | --- |
| 在线游戏术语表 | 角色、敌人、UI、机制、物品及叙事专名的唯一权威译名 | [Project-TOWER-游戏术语表](https://docs.qq.com/sheet/DQ092V2ZnT0xyWkty?nlc=1&tab=000002) |
| 在线游戏文本表 | 双语文案在线协同与英文审校表 | [Project-TOWER-游戏文本-英文重译版](https://docs.qq.com/sheet/DQ2Fta0JyakhKWWpo?nlc=1&tab=000006) |
| 团队在线文档总表 | 项目企划、GDD、规范与模块资料总目录 | [20261111-Project TOWER](https://docs.qq.com/sheet/DT2t0WEdBd3RGcFFz?tab=BB08J2) |
| 在线 String ID 规范 | 线上 String ID 命名约定原表（C4） | [文本 String ID 命名规范](https://docs.qq.com/sheet/DT2NPeFBMU0FQWUZ5?tab=BB08J2&nlc=1) |
| 在线 QA 验收表 | 双语实机显示、布局与缺陷追踪表（C6） | [Project TOWER QA 验收表](https://docs.qq.com/sheet/DT2piZmt4T3VIbUFZ?tab=fmlbif) |

## CSV 六列

| 列 | 用途 |
| --- | --- |
| `keys` | 稳定且唯一的 String ID。修改同一用途的文案沿用原 ID。需要独立翻译的新用途使用新 ID。 |
| `zh_CN` | 简体中文源文。动态内容使用 `{name}` 变量。 |
| `en_US` | 美式英语译文。变量名与源文一致，可按译文语序移动。 |
| `_category` | 主类别取 `menu`、`hud`、`transition`、`narrative`、`equipment`、`inventory`、`codex`、`settings`、`result`、`input`。共用名称按主要用途分类。 |
| `_context` | 界面或对象、触发条件、语气及空间限制。有变量时写清每个变量的含义和示例值。文稿另记作者、年代、拾取位置和打开条件。 |
| `_status` | `placeholder` 是开发占位，`draft` 是双语待审稿，`approved` 是双方文本经双语负责人确认。任一语言正文修改后回到 `draft`。 |

用 UTF-8 和 LF 换行保存，英文逗号分隔。字段内出现逗号、换行或双引号时用英文双引号包住，正文中的双引号写成两个。用表格工具时按文本导入并选择整行排序，保持六列顺序和 UTF-8 输出。Godot 导入前 3 列生成两份 `.translation` 文件，带下划线的 3 列供文案和 QA 使用。

## String ID 与变量规范

| 当前前缀 | 命名与例子 |
| --- | --- |
| `UI_` | 加上界面、功能与意图。主菜单 `UI_MENU_CONTINUE`，HUD `UI_FLOOR`，重绑 `UI_BIND_CONFLICT`，结算 `UI_VICTORY`。 |
| `ITEM_` | 使用物品 ID 与字段：`ITEM_<ID>_NAME`、`ITEM_<ID>_EFFECT`、`ITEM_<ID>_DESC`。材料、起始武器和药水沿用各自的物品 ID。 |
| `BOON_` | 上楼三选一腐化卡：`BOON_<ID>_NAME`、`BOON_<ID>_EFFECT`。 |
| `LORE_` | 叙事文稿：`LORE_<ID>_TITLE`、`LORE_<ID>_DESC`、`LORE_<ID>_BODY`。标题供拾取、背包和图鉴共用，简述和正文分别显示。 |
| `DIALOGUE_` | 剧情气泡与对白：如 `DIALOGUE_F10_INTRO_02`、`DIALOGUE_F10_DEFEAT_01`。 |
| `ENEMY_` | 图鉴敌人条目与身份揭示：`ENEMY_<ID>_NAME`、`ENEMY_<ID>_DESC`、`ENEMY_LORD_IDENTITY`。 |
| `FLOOR_NAME_<nn>` | 两位楼层序号对应楼层标题，例如 `FLOOR_NAME_01`、`FLOOR_NAME_10`。 |
| `TIP_F<n>` | 楼层入场转场提示，例如 `TIP_F3`。通用备选提示使用 `TRANSITION_TIP_`。 |

ID 使用大写英文、数字和下划线。变量名使用小写英文、数字和下划线，首字符是小写字母或下划线。改动 ID 或变量时同时检查两种语言、`_context` 说明、引用脚本与楼层资源。

例如 `UI_BOON_CONFIRM` 是腐化三选一面板底部的单行提示，中英两列均含 `{next}`，`_context` 须写明它代表继续键并给出 `Enter` 示例。装备卡的 `{value}` 由游戏数据传入，翻译只处理符号、单位和语序。

## 文本格式与标点规范

- **中文字符与数字间距**：中文正文中汉字与阿拉伯数字、单位（`%`、`HP`、`秒`）及运算符（`+`、`−`、`×`）之间**不加空格**（例：`第3层`、`物攻+7%`、`恢复30HP`、`持续1.4秒`）。
- **按键提示分隔（例外条款）**：包含按键占位符（`{interact}`、`{bag}`、`{quick}`、`{close}`、`{next}`、`{attack}`）的操作提示必须保留统一分隔，避免英文键名与中文直接粘连（禁止 `E进入塔门`、`B背包`、`Esc暂停/返回` 等形式）。全游戏统一采用 **`[{key}] 动作`** 格式（如 `[E] 进入塔门`、`[B] 背包`），不在不同界面混用冒号、中点与无空格。
- **英文标点与气泡引号**：英文撇号一律使用 ASCII **直撇号 `'`**（禁用弯撇号 `’`，例如 `The Lord's Seat`）；英文引号统一使用 ASCII `"`。**对话气泡正文不外加多余双引号**，说话人与正文已由气泡框体及说话人标题区分。
- **英文大小写与语言选择器**：同一界面及同级控件统一大小写风格——主标题与主按钮可用全大写，分组与列表标签用 Title Case，说明、提示与反馈句用 Sentence case。语言栏目标签及选项随当前界面语言本地化显示：简体中文界面下显示 `语言`、`简体中文`、`英语（美国）`；美式英语界面下显示 `Language`、`Simplified Chinese`、`English (US)`。

## 窗口基准与 UI 文本长度规范

UI 设计与像素布局以 **`1280 × 720`（16:9，`window/stretch/mode="canvas_items"`）** 为唯一基准。默认启动窗口 `1152 × 648`（0.9×）与 QA 最小验收窗口 `960 × 540`（0.75×）均为该基准的等比缩放档；改动界面或长短变化明显的文案时，须在两档实窗下验收双语显示。

核心 UI 槽位在 `1280 × 720` 基准下的实测尺寸与建议文案上限如下：

| UI 槽位 | 控件尺寸与字号（`1280 × 720` 基准） | 行数与排版 | 建议中文上限 | 建议英文上限 |
| --- | --- | --- | --- | --- |
| HUD 右上角单行（`enemies_label` / `wave_label` / `floor_label`） | `103×18 @13px`、`117×18 @13px`、`220×22 @17px` | 严格单行 | ≤ 6–8 字 | ≤ 12–16 字符 |
| HUD 武器与快捷栏（`weapon_value` / `inventory_label` / `quick_label`） | `249×18 @14px`、`187×24 @15px`、`187×21 @14px` | 严格单行 | ≤ 10 字 | ≤ 20–24 字符 |
| HUD 底部交互 / 流程提示（`near_label` / `safe_label`） | `502×38 @17px`、`502×36 @15px` | 1–2 行居中 | ≤ 26 字 | ≤ 75 字符 |
| 右上角系统状态提示（`status_label`） | `405×54 @15px` | 至多 2 行 | ≤ 24 字 | ≤ 72 字符 |
| 左下角拾取提示（`pickup_label`） | `259×43 @14px` | 1–2 行 | ≤ 16 字 | ≤ 36 字符 |
| 腐化卡标题与效果（`boon_names` / `boon_effects`） | `288×48 @23px`、`266×96 @16px` | 效果底部须留 1 行属性变化预览 | 标题 ≤ 6 字；效果 ≤ 30 字 | 标题 ≤ 18 字符；效果 ≤ 80 字符 |
| 装备册 / 图鉴标题与对比表列头（`detail_title` 等） | `detail_title` `@25px`；对比表窄列 | 标题 1–2 行；列头单行 | 标题 ≤ 12 字；列头 ≤ 4 字 | 标题 ≤ 26 字符；列头 ≤ 10 字符 |
| F10 对话气泡正文（`dialogue_text`） | `480×70 @19px` | 建议 2–3 行内不触发滚动 | ≤ 38 字 | ≤ 95 字符 |
| 楼层转场提示（`transition_tip`） | `660×75 @18px` | 常规转场约 3.5 秒，1–2 句 | ≤ 30 字 | ≤ 80 字符 |
| 文稿正文（`lore_body`） | `708×316 @19px` | 支持滚动，用空行分段 | 不限总字数 | 不限总字数 |

## 文案交接、导出与 LQA

1. Engineer 定义 ID、分类、出现条件和变量，开发中的临时双语文字标为 `placeholder`，并保留预期变量。
2. 双语负责人对照在线术语表完成源文和译文，初稿标为 `draft`，两列确认后标为 `approved`。人物、领主署名、文稿标题和长文须在同一轮交叉核对。
3. Engineer 导出并导入 CSV，提交相关 Godot 导入元数据和生成的两份 `.translation` 资源。无头检查核对两列非空、变量一致、上下文和运行时引用。候选检查拦截 `placeholder`，允许 `draft` 进入供审校的候选包。若审校工作簿带有附加修订列（如 `opt_zh_CN` / `opt_en_US`），应用合入前须先写回标准 8 列工作簿表头再运行 `tools/import_localization.py`。
4. QA 在所测构建中切换双语，于 `1152 × 648` 与 `960 × 540` 窗口下检查塔前互动、暂停与设置、重绑、背包四页、清场与领珠、腐化三选一、F10 对话和终点。逐屏检查按钮、字体、动态数字、长文滚动和关闭提示。问题记录附构建号、语言、ID、触发步骤和截图，登记至[在线 QA 验收表](https://docs.qq.com/sheet/DT2piZmt4T3VIbUFZ?tab=fmlbif)。

```sh
python3 tools/import_localization.py --candidate
# 或覆盖工作簿路径：python3 tools/import_localization.py <path/to/localization.xlsx> --candidate
godot --headless --path . --import
godot --headless --path . --script res://tests/test_mvp.gd -- --candidate
```

省略工作簿路径时，默认读取仓库内的 [data/design/localization.xlsx](../data/design/localization.xlsx)（可用环境变量 `TOWER_LOCALIZATION_WORKBOOK` 覆盖）。已有导出时可在本地化命令后加 `--check` 检查一致性。保留稳定 ID，按工作簿中的导出顺序生成 CSV。导入器校验重复 ID、双语变量和分类。
