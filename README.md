# Project TOWER

十层俯视角动作 Roguelite，使用 Godot 4.7.2 / GDScript。玩家在塔前装备武器，进塔战斗、搜集和魔化，击败塔顶领主后亲手触摸水晶。界面与文稿支持简体中文和美式英语。

当前正式版本为 **1.0.0**，对应 Git 标签 `1.0.0`。候选基线为 `0.5.1`（`a801bd8`）。[GitHub Releases](https://github.com/NQBMotoki/Project-TOWER/releases)

## 启动与操作

用 Godot 4.7.2 打开项目并运行主场景，或在项目根目录执行以下命令。macOS 如未将 `godot` 加入 PATH，可使用 `/Applications/Godot.app/Contents/MacOS/Godot`。

```sh
godot --path .
```

| 默认操作 | 用途 |
| --- | --- |
| WASD、鼠标 | 移动与瞄准 |
| 鼠标左键 | 以当前武器攻击 |
| E | 拾取、吸收血珠、触摸水晶，或与场景物件互动 |
| B、Q | 打开背包、使用已设到快捷栏的药水 |
| Enter | 推进塔顶对话 |
| Esc | 暂停或关闭当前面板 |

走近地面物品，出现按键提示后按 E 拾取。塔前可直接拿剑或杖，按 E 进塔。空手按 E 敲门时，骑士幽灵会现身指向两把武器。F1–F9 清场后可搜集、领珠、换装、魔化。走上北墙拱道中的楼梯时，从三张腐化牌中选一张。F10 听完领主战后对白后，靠近水晶并按 E 推进尾声。装备册分为背包、魔化、合成与图鉴四页。

## 设置与续档

设置保存语言、画质、按键、总音量、配乐和音效音量。Esc 固定。暂停菜单的保存并返回主菜单，或正常关闭窗口，均可保留当前局。波中从本波初始状态恢复。波间、清场探索或转场从保存时的阶段继续。损坏的主档可尝试从同一局备份恢复。主菜单图鉴保留跨局发现与已读记录。0.2.1 五层存档与 0.3.0 及以上十层版本不兼容。

## 文档

- [游戏设计文档](docs/GDD.md)
- [技术架构](docs/architecture.md)
- [本地化规范](docs/localization.md)
- [文本书写指导](docs/writing-guide.md)
- [世界观设定](docs/worldbuilding.md)
- [Excel 设定表](data/design/settings.xlsx)
- [场景文本工作簿](data/design/localization.xlsx)
- [美术和音频资产交接](docs/asset-handoff.md)

排期、QA、模块细则与交付材料通过团队在线目录维护。本地归档与待同步稿位于项目旁的 `Project-TOWER-Notes`。[在线文档目录](https://docs.qq.com/sheet/DT2t0WEdBd3RGcFFz?tab=BB08J2)

## 渲染驱动与系统兼容性

- **Windows（推荐）**：支持 Windows 10 / 11（x86_64）。下载 `ProjectTOWER-1.0.0-win-x86_64.zip` 解压后，保持 `ProjectTOWER.exe` 与 `ProjectTOWER.pck` 位于同一目录，直接双击 `ProjectTOWER.exe` 即可运行。
- **渲染驱动说明**：游戏使用 Godot 4.7 `Forward Plus` 渲染器，Windows 默认采用 **Direct3D 12 (`d3d12`)** 驱动，需显卡及驱动支持 Direct3D 12。若在较老硬件或驱动环境下出现无法启动、黑屏或闪退，请先更新显卡驱动，或尝试改用 Vulkan 后端启动：
  ```bat
  ProjectTOWER.exe --rendering-driver vulkan
  ```
  也可为 `ProjectTOWER.exe` 创建快捷方式，在“目标”末尾追加 `--rendering-driver vulkan`。
- **macOS**：提供 Apple Silicon / Intel 通用包（`ProjectTOWER-1.0.0-macOS-universal.zip`），默认使用 Metal 驱动与临时签名（未公证）。如系统 Gatekeeper 拦截首次打开，可在“系统设置 → 隐私与安全性”中允许运行。

## 验证与导出

从项目根目录导入资源，然后运行回归。日常开发可用普通回归。候选包用 `--candidate` 检查遗留占位文案。

```sh
godot --headless --path . --import
godot --headless --path . --script res://tests/test_mvp.gd
godot --headless --path . --script res://tests/test_mvp.gd -- --candidate
godot --headless --path . --script res://tests/test_settings.gd
python3 tools/export_settings.py --check
python3 tools/import_localization.py --candidate --check
```

上述两条表格校验命令默认读取 [data/design/settings.xlsx](data/design/settings.xlsx) 与 [data/design/localization.xlsx](data/design/localization.xlsx)，也可通过命令行显式传入 `.xlsx` 路径或环境变量 `TOWER_SETTINGS_WORKBOOK` / `TOWER_LOCALIZATION_WORKBOOK` 覆盖。

使用 [导出预设](export_presets.cfg) 与 Godot 4.7.2 导出模板。正式组包前核对源码、导出元数据、包名和验收版本。

```sh
mkdir -p builds/windows
godot --headless --path . --export-release "Windows Desktop" builds/windows/ProjectTOWER.exe
godot --headless --path . --export-release "macOS" builds/ProjectTOWER-1.0.0-macOS-universal.zip
```

或直接运行打包脚本一键导出 Release 包、整理 Windows 解压即玩目录并生成 `SHA256SUMS.txt`：

```sh
python3 tools/package_release.py
```

交付命名规范：

- Windows：`builds/ProjectTOWER-1.0.0-win-x86_64.zip`（解压后包含 `ProjectTOWER.exe`、`ProjectTOWER.pck` 和 `README-WIN.txt`）
- macOS：`builds/ProjectTOWER-1.0.0-macOS-universal.zip`
- 校验清单：`builds/SHA256SUMS.txt`

Windows 的 `.exe` 与 `.pck` 放在同一目录。macOS 预设使用临时签名，交付前记录公证状态与目标设备的启动结果。主角八向逐帧移动，怪物依体型与招式选帧。战斗主题在清场时收束，祭坛和火源按游戏内位置发声。角色与场景图集、音乐和音效的制作来源见[资产交接](docs/asset-handoff.md)。两平台的 ZIP 均附项目许可、Godot 及其依赖的版权告知、Noto Sans SC 的 [SIL Open Font License 1.1](assets/fonts/OFL.txt)。构建产物放在 `builds/`，QA 对实际候选包记录启动、操作、通关与听感。

## 许可

Project TOWER 的原创代码、项目拥有授权权利的美术和音频、文稿及文档采用 [MIT 许可证](LICENSE)。第三方内容适用各自的许可证，包括 [Noto Sans SC（SIL OFL 1.1）](assets/fonts/OFL.txt)和 [Godot AI 插件（MIT）](addons/godot_ai/LICENSE)。素材来源见[美术和音频资产交接](docs/asset-handoff.md)。
