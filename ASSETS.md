# ASSETS.md — 素材清单

> 本文档由递归扫描自动生成，是项目中引用素材的唯一路径依据。
> 写代码引用素材前**必须先查本清单**，严禁猜测路径、文件名、大小写或把空格改成下划线。

- 项目根目录：`f:/GoDotsProgrammes/rust-demo/`
- 素材根目录：`res://assets/`（磁盘：`f:/GoDotsProgrammes/rust-demo/assets/`）
- 统计日期：2026-12-14
- 扫描结果：**1391 个文件 / 84 个目录 / 约 26 MB**
  - 实际素材文件：**868** 个
  - Godot 自动生成的 `.import` 元数据：**523** 个（不参与代码引用，见下方说明）

## 开发使用范围（强制，优先级最高）

本项目后续开发**只允许使用以下三类纯素材**：

| 允许的类型 | 扩展名 | 用途 |
|---|---|---|
| 图片 | `.png` | 贴图、UI 图像、地图预览等 |
| 音效 / 音乐 | `.ogg`、`.wav` | 音频播放 |
| 字体 | `.ttf` | 字体资源 |

清单中的其余文件（`.ini`、`.tmx`、`.tsx`、`.rml`、`.rcss`、`.properties`、`.fnt`、`.frag`、`.vert`、`.txt`、`.template`、`.xcf`、无扩展名文件等）均为原项目遗留的数据 / 配置 / 着色器 / 占位文件，**仅作为清单记录，不读取、不修改、不在代码中引用**。

另外，**严禁读取或修改任何现有的 `.tscn`、`.import`、`.shader` 文件**（`.frag` / `.vert` 等着色器同样禁止使用）。

> 当前素材中 **没有 `.ttf` 和 `.wav` 文件**：音频只有 9 个 `.ogg`；唯一的字体是位图字体 `gui/Arial.fnt`，按上述规则不可使用。需要 TTF 字体或 WAV 音效时，应先补充对应文件，不能拿现有文件替代。

## 引用规则

1. Godot 代码中统一使用 `res://assets/...` 形式，例如 `load("res://assets/units/tanks/tank.png")`。
2. 文件名中的**空格、方括号 `[]`、分号 `;`、`&`、`#`、括号**等字符必须原样保留；不要重命名或替换。
3. 路径**区分大小写**。Windows 上可能不报错，导出到 Linux / Android 后会失败。
4. 不要引用 `.import` 文件；Godot 通过源文件路径自动找到它。
5. 地图本体是 `.tmx`，同名 `*_map.png` 只是预览图，二者不要混用。
6. 单位通常是“同名 `.ini` + 多张 `.png`”成套出现，引用贴图时注意 `_dead`（残骸）与 `_turret`（炮塔）后缀。

## 扩展名统计（共 868 个实际素材）

| 扩展名 | 数量 | 类别 | 说明 |
|---|---:|---|---|
| `.png` | 513 | 图像 | 贴图 / UI 图像 / 地图预览图 |
| `.ini` | 132 | 数据 | 单位、建筑、模块的属性定义（文本 INI） |
| `.tmx` | 84 | 地图 | Tiled 地图文件（地图本体） |
| `.tsx` | 67 | 图块集 | Tiled 图块集定义 |
| `.rml` | 24 | UI | RML 界面布局（类似 HTML） |
| `.properties` | 15 | 翻译 | 本地化字符串表（Java .properties） |
| `.ogg` | 9 | 音频 | Ogg Vorbis 音乐 / 音效 |
| `.frag` | 7 | 着色器 | GLSL 片元着色器 |
| （无扩展名） | 6 | 特殊 | 占位 / 迁移标记文件 |
| `.rcss` | 3 | UI | RML 样式表（类似 CSS） |
| `.txt` | 3 | 文本 | 说明 / 占位文本 |
| `.vert` | 2 | 着色器 | GLSL 顶点着色器 |
| `.fnt` | 1 | 字体 | 位图字体描述文件 |
| `.template` | 1 | 模板 | 数据模板文件 |
| `.xcf` | 1 | 源文件 | GIMP 工程源文件 |

## 目录总览

| 目录 | 实际素材数 | 子目录 |
|---|---:|---|
| [`builtin_mods/`](assets/builtin_mods/) | 5 | `mega_builders`, `mega_builders/mega_builder` |
| [`builtin_mods_enabled/`](assets/builtin_mods_enabled/) | 1 | — |
| [`gui/`](assets/gui/) | 37 | — |
| [`maps/`](assets/maps/) | 162 | `challenge`, `menu_background`, `normal`, `skirmish`, `survival`, `testing` |
| [`music/`](assets/music/) | 9 | `attacked`, `buildup`, `starting` |
| [`shaders/`](assets/shaders/) | 9 | — |
| [`tilesets/`](assets/tilesets/) | 220 | `bitmaps`, `ridges`, `terrain` |
| [`translations/`](assets/translations/) | 15 | — |
| [`units/`](assets/units/) | 410 | `aa_beam_gunship`, `amphibious_jet`, `bomber`, `bug_base`, `bug_base/bug_generator`, `bug_melee`, `classic_bugs`, `classic_bugs/bug_bee` …（共 60 个） |

## 完整素材清单

以下按目录分组列出**每个实际素材文件**（`.import` 已按规则省略，见文末“Godot 导入文件说明”）。
路径均为 `res://assets/` 下的相对路径。

### `builtin_mods/`（5 个文件）

#### `builtin_mods/mega_builders/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/builtin_mods/mega_builders/mod-info.txt` | `txt` | 175 B | 说明文本 |
| `res://assets/builtin_mods/mega_builders/mod-thumbnail.png` | `png` | 41.0 KB | 内置模组图像 |

#### `builtin_mods/mega_builders/mega_builder/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/builtin_mods/mega_builders/mega_builder/builder.png` | `png` | 630 B | 内置模组图像 |
| `res://assets/builtin_mods/mega_builders/mega_builder/builder_dead.png` | `png` | 639 B | 单位残骸 / 死亡状态贴图 |
| `res://assets/builtin_mods/mega_builders/mega_builder/mega_builder.ini` | `ini` | 2.8 KB | 单位 / 建筑 / 模块属性定义 |

### `builtin_mods_enabled/`（1 个文件）

#### `builtin_mods_enabled/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/builtin_mods_enabled/mods_here_will_be_enabled_by_default.txt` | `txt` | 169 B | 说明文本 |

### `gui/`（37 个文件）

#### `gui/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/gui/Arial.fnt` | `fnt` | 21.8 KB | 位图字体描述 |
| `res://assets/gui/battleroom.rml` | `rml` | 16.7 KB | UI 布局 |
| `res://assets/gui/battleroom_gameoptions.rml` | `rml` | 4.8 KB | UI 布局 |
| `res://assets/gui/battleroom_player.rml` | `rml` | 3.8 KB | UI 布局 |
| `res://assets/gui/battleroom_setTeams.rml` | `rml` | 875 B | UI 布局 |
| `res://assets/gui/blank.png` | `png` | 2.8 KB | 界面图像 |
| `res://assets/gui/button-minimize.png` | `png` | 5.7 KB | 界面图像 |
| `res://assets/gui/button_close.png` | `png` | 13.4 KB | 界面图像 |
| `res://assets/gui/button_close_hover.png` | `png` | 14.0 KB | 界面图像 |
| `res://assets/gui/common.rcss` | `rcss` | 5.8 KB | UI 样式表 |
| `res://assets/gui/credits.rml` | `rml` | 3.2 KB | UI 布局 |
| `res://assets/gui/debugGameLog.rml` | `rml` | 3.2 KB | UI 布局 |
| `res://assets/gui/forms.rcss` | `rcss` | 6.8 KB | UI 样式表 |
| `res://assets/gui/help.rml` | `rml` | 4.9 KB | UI 布局 |
| `res://assets/gui/help_quick_mobile.rml` | `rml` | 4.5 KB | UI 布局 |
| `res://assets/gui/help_unitstats.rml` | `rml` | 22.9 KB | UI 布局 |
| `res://assets/gui/leaderboard.rml` | `rml` | 3.2 KB | UI 布局 |
| `res://assets/gui/levelOptions.rml` | `rml` | 5.2 KB | UI 布局 |
| `res://assets/gui/levelSelect.rml` | `rml` | 4.4 KB | UI 布局 |
| `res://assets/gui/mainMenu.rml` | `rml` | 10.6 KB | UI 布局 |
| `res://assets/gui/messagebox.rml` | `rml` | 5.2 KB | UI 布局 |
| `res://assets/gui/mods.rml` | `rml` | 10.4 KB | UI 布局 |
| `res://assets/gui/multiplayerLobby.rml` | `rml` | 9.2 KB | UI 布局 |
| `res://assets/gui/multiplayerLobby_connecting.rml` | `rml` | 386 B | UI 布局 |
| `res://assets/gui/multiplayerLobby_hostgame.rml` | `rml` | 1.5 KB | UI 布局 |
| `res://assets/gui/panel1.png` | `png` | 18.3 KB | 界面图像 |
| `res://assets/gui/panel2.png` | `png` | 18.7 KB | 界面图像 |
| `res://assets/gui/panel_basic.png` | `png` | 5.0 KB | 界面图像 |
| `res://assets/gui/radio-check.png` | `png` | 112.1 KB | 界面图像 |
| `res://assets/gui/rkt.rcss` | `rcss` | 8.2 KB | UI 样式表 |
| `res://assets/gui/sandboxOptions.rml` | `rml` | 5.4 KB | UI 布局 |
| `res://assets/gui/settings.rml` | `rml` | 22.2 KB | UI 布局 |
| `res://assets/gui/settingsKeyBinding.rml` | `rml` | 7.9 KB | UI 布局 |
| `res://assets/gui/settingsKeyBindingSet.rml` | `rml` | 586 B | UI 布局 |
| `res://assets/gui/settingsPlaceholder.rml` | `rml` | 4.0 KB | UI 布局 |
| `res://assets/gui/singleplayer.rml` | `rml` | 3.2 KB | UI 布局 |
| `res://assets/gui/widgets.png` | `png` | 56.1 KB | 界面图像 |

### `maps/`（162 个文件）

#### `maps/challenge/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/maps/challenge/1v3 Island.tmx` | `tmx` | 16.2 KB | 地图本体 |
| `res://assets/maps/challenge/1v3 Island_map.png` | `png` | 14.8 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/challenge/Artillery.tmx` | `tmx` | 15.9 KB | 地图本体 |
| `res://assets/maps/challenge/Artillery_map.png` | `png` | 15.7 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/challenge/Beachhead Landing.tmx` | `tmx` | 16.6 KB | 地图本体 |
| `res://assets/maps/challenge/Beachhead Landing_map.png` | `png` | 14.0 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/challenge/Flying Fortress.tmx` | `tmx` | 43.4 KB | 地图本体 |
| `res://assets/maps/challenge/Flying Fortress_map.png` | `png` | 27.0 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/challenge/Ice Base.tmx` | `tmx` | 17.0 KB | 地图本体 |
| `res://assets/maps/challenge/Ice Base_map.png` | `png` | 21.8 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/challenge/Island Base.tmx` | `tmx` | 18.0 KB | 地图本体 |
| `res://assets/maps/challenge/Island Base_map.png` | `png` | 15.3 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/challenge/Middle Ground.tmx` | `tmx` | 20.5 KB | 地图本体 |
| `res://assets/maps/challenge/Middle Ground_map.png` | `png` | 12.8 KB | 地图预览缩略图（地图本体是同名 .tmx） |

#### `maps/menu_background/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/maps/menu_background/menu1.tmx` | `tmx` | 26.0 KB | 地图本体 |
| `res://assets/maps/menu_background/menu2.tmx` | `tmx` | 20.0 KB | 地图本体 |
| `res://assets/maps/menu_background/menu3.tmx` | `tmx` | 54.5 KB | 地图本体 |

#### `maps/normal/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/maps/normal/l010;[demo]mission_1__-__Dividing_River.tmx` | `tmx` | 24.8 KB | 地图本体 |
| `res://assets/maps/normal/l010;[demo]mission_1__-__Dividing_River_map.png` | `png` | 17.7 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/normal/l020;mission_2__-__Icy_Assault.tmx` | `tmx` | 22.2 KB | 地图本体 |
| `res://assets/maps/normal/l020;mission_2__-__Icy_Assault_map.png` | `png` | 14.3 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/normal/l030;[demo]mission_3__-__Crossfire.tmx` | `tmx` | 19.2 KB | 地图本体 |
| `res://assets/maps/normal/l030;[demo]mission_3__-__Crossfire_map.png` | `png` | 17.2 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/normal/l040;mission_4__-__Sneak_Attack.tmx` | `tmx` | 17.1 KB | 地图本体 |
| `res://assets/maps/normal/l040;mission_4__-__Sneak_Attack_map.png` | `png` | 14.3 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/normal/l050;mission_5__-__Desert_Base.tmx` | `tmx` | 22.1 KB | 地图本体 |
| `res://assets/maps/normal/l050;mission_5__-__Desert_Base_map.png` | `png` | 15.3 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/normal/l060;mission_6__-__Snowy_Outcrop.tmx` | `tmx` | 17.4 KB | 地图本体 |
| `res://assets/maps/normal/l060;mission_6__-__Snowy_Outcrop_map.png` | `png` | 17.6 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/normal/l070;mission_7__-__Lava_Fortress.tmx` | `tmx` | 15.2 KB | 地图本体 |
| `res://assets/maps/normal/l070;mission_7__-__Lava_Fortress_map.png` | `png` | 8.6 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/normal/l080;mission_8__-__Downstream.tmx` | `tmx` | 17.9 KB | 地图本体 |
| `res://assets/maps/normal/l080;mission_8__-__Downstream_map.png` | `png` | 10.7 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/normal/l090;mission_9__-__Spider battle.tmx` | `tmx` | 20.0 KB | 地图本体 |
| `res://assets/maps/normal/l090;mission_9__-__Spider battle_map.png` | `png` | 9.3 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/normal/l100;mission_10__-__Carrier_Group.tmx` | `tmx` | 27.6 KB | 地图本体 |
| `res://assets/maps/normal/l100;mission_10__-__Carrier_Group_map.png` | `png` | 18.4 KB | 地图预览缩略图（地图本体是同名 .tmx） |

#### `maps/skirmish/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/maps/skirmish/[p2]Beach landing (2p) [by hxyy].tmx` | `tmx` | 12.7 KB | 地图本体 |
| `res://assets/maps/skirmish/[p2]Beach landing (2p) [by hxyy]_map.png` | `png` | 16.6 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p2]Big Island (2p).tmx` | `tmx` | 21.3 KB | 地图本体 |
| `res://assets/maps/skirmish/[p2]Big Island (2p)_map.png` | `png` | 12.2 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p2]Dire_Straight (2p) [by uber].tmx` | `tmx` | 21.0 KB | 地图本体 |
| `res://assets/maps/skirmish/[p2]Dire_Straight (2p) [by uber]_map.png` | `png` | 25.0 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p2]Fire Bridge (2p) [by uber].tmx` | `tmx` | 20.1 KB | 地图本体 |
| `res://assets/maps/skirmish/[p2]Fire Bridge (2p) [by uber]_demo` | （无） | 0 B | 占位 / 迁移标记（见文末说明） |
| `res://assets/maps/skirmish/[p2]Fire Bridge (2p) [by uber]_map.png` | `png` | 29.1 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p2]Hills_(2p)_[By Tstis & KPSS].tmx` | `tmx` | 19.0 KB | 地图本体 |
| `res://assets/maps/skirmish/[p2]Hills_(2p)_[By Tstis & KPSS]_map.png` | `png` | 20.2 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p2]Ice Island (2p).tmx` | `tmx` | 15.9 KB | 地图本体 |
| `res://assets/maps/skirmish/[p2]Ice Island (2p)_map.png` | `png` | 11.6 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p2]Lake (2p).tmx` | `tmx` | 17.9 KB | 地图本体 |
| `res://assets/maps/skirmish/[p2]Lake (2p)_map.png` | `png` | 5.0 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p2]Small_Island (2p).tmx` | `tmx` | 15.1 KB | 地图本体 |
| `res://assets/maps/skirmish/[p2]Small_Island (2p)_map.png` | `png` | 12.0 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p2]Two_cold_sides (2p).tmx` | `tmx` | 17.8 KB | 地图本体 |
| `res://assets/maps/skirmish/[p2]Two_cold_sides (2p)_map.png` | `png` | 17.7 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p3]Hercules_(2vs1p) [by_uber].tmx` | `tmx` | 21.5 KB | 地图本体 |
| `res://assets/maps/skirmish/[p3]Hercules_(2vs1p) [by_uber]_map.png` | `png` | 23.5 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p3]King of the Middle (3p).tmx` | `tmx` | 21.2 KB | 地图本体 |
| `res://assets/maps/skirmish/[p3]King of the Middle (3p)_demo` | （无） | 0 B | 占位 / 迁移标记（见文末说明） |
| `res://assets/maps/skirmish/[p3]King of the Middle (3p)_map.png` | `png` | 15.1 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p4]Depth charges (4p) [by hxyy].tmx` | `tmx` | 12.7 KB | 地图本体 |
| `res://assets/maps/skirmish/[p4]Depth charges (4p) [by hxyy]_map.png` | `png` | 21.5 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p4]Desert (4p).tmx` | `tmx` | 14.3 KB | 地图本体 |
| `res://assets/maps/skirmish/[p4]Desert (4p)_map.png` | `png` | 5.9 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p4]Ice Lake (4p) [by hxyy].tmx` | `tmx` | 8.8 KB | 地图本体 |
| `res://assets/maps/skirmish/[p4]Ice Lake (4p) [by hxyy]_map.png` | `png` | 17.9 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p4]Island freeze (4p) [by hxyy].tmx` | `tmx` | 12.3 KB | 地图本体 |
| `res://assets/maps/skirmish/[p4]Island freeze (4p) [by hxyy]_map.png` | `png` | 17.1 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p4]Islands (4p).tmx` | `tmx` | 18.2 KB | 地图本体 |
| `res://assets/maps/skirmish/[p4]Islands (4p)_map.png` | `png` | 15.1 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p4]Lava Maze (4p).tmx` | `tmx` | 14.4 KB | 地图本体 |
| `res://assets/maps/skirmish/[p4]Lava Maze (4p)_demo` | （无） | 0 B | 占位 / 迁移标记（见文末说明） |
| `res://assets/maps/skirmish/[p4]Lava Maze (4p)_map.png` | `png` | 13.2 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p4]Lava Vortex (4p).tmx` | `tmx` | 28.4 KB | 地图本体 |
| `res://assets/maps/skirmish/[p4]Lava Vortex (4p)_map.png` | `png` | 11.9 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p4]Magma Island (4p).tmx` | `tmx` | 24.5 KB | 地图本体 |
| `res://assets/maps/skirmish/[p4]Magma Island (4p)_demo` | （无） | 0 B | 占位 / 迁移标记（见文末说明） |
| `res://assets/maps/skirmish/[p4]Magma Island (4p)_map.png` | `png` | 16.3 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p4]Manipulation_(4p)_[By Tstis].tmx` | `tmx` | 20.0 KB | 地图本体 |
| `res://assets/maps/skirmish/[p4]Manipulation_(4p)_[By Tstis]_map.png` | `png` | 16.4 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p4]Nuclear war (4p) [by hxyy].tmx` | `tmx` | 5.8 KB | 地图本体 |
| `res://assets/maps/skirmish/[p4]Nuclear war (4p) [by hxyy]_map.png` | `png` | 18.3 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p6]Crossing (6p).tmx` | `tmx` | 17.7 KB | 地图本体 |
| `res://assets/maps/skirmish/[p6]Crossing (6p)_map.png` | `png` | 13.3 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p6]Shore to Shore (6p).tmx` | `tmx` | 20.4 KB | 地图本体 |
| `res://assets/maps/skirmish/[p6]Shore to Shore (6p)_map.png` | `png` | 6.7 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p6]Valley Pass (6p).tmx` | `tmx` | 18.8 KB | 地图本体 |
| `res://assets/maps/skirmish/[p6]Valley Pass (6p)_map.png` | `png` | 14.1 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p8]Bridges Over Lava (8p).tmx` | `tmx` | 27.7 KB | 地图本体 |
| `res://assets/maps/skirmish/[p8]Bridges Over Lava (8p)_map.png` | `png` | 10.8 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p8]Coastline (8p) [by hxyy].tmx` | `tmx` | 10.3 KB | 地图本体 |
| `res://assets/maps/skirmish/[p8]Coastline (8p) [by hxyy]_map.png` | `png` | 8.8 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p8]Crossing Large (8p)_moved` | （无） | 46 B | 占位 / 迁移标记（见文末说明） |
| `res://assets/maps/skirmish/[p8]Huge Subdivide (8p).tmx` | `tmx` | 46.8 KB | 地图本体 |
| `res://assets/maps/skirmish/[p8]Huge Subdivide (8p)_map.png` | `png` | 13.1 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p8]Interlocked (8p).tmx` | `tmx` | 30.5 KB | 地图本体 |
| `res://assets/maps/skirmish/[p8]Interlocked (8p)_map.png` | `png` | 21.0 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p8]Interlocked Large (8p).tmx` | `tmx` | 50.4 KB | 地图本体 |
| `res://assets/maps/skirmish/[p8]Interlocked Large (8p)_map.png` | `png` | 23.2 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p8]Isle Ring (8p).tmx` | `tmx` | 17.4 KB | 地图本体 |
| `res://assets/maps/skirmish/[p8]Isle Ring (8p)_map.png` | `png` | 13.7 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p8]Large Ice Outcrop (8p).tmx` | `tmx` | 18.2 KB | 地图本体 |
| `res://assets/maps/skirmish/[p8]Large Ice Outcrop (8p)_map.png` | `png` | 16.9 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p8]Lava Bio-grid(8p).tmx` | `tmx` | 45.4 KB | 地图本体 |
| `res://assets/maps/skirmish/[p8]Lava Bio-grid(8p)_map.png` | `png` | 12.5 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p8]Lava Divide(8p).tmx` | `tmx` | 19.8 KB | 地图本体 |
| `res://assets/maps/skirmish/[p8]Lava Divide(8p)_map.png` | `png` | 14.2 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p8]Many Islands (8p).tmx` | `tmx` | 33.7 KB | 地图本体 |
| `res://assets/maps/skirmish/[p8]Many Islands (8p)_map.png` | `png` | 19.2 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p8]Random Islands (8p).tmx` | `tmx` | 18.2 KB | 地图本体 |
| `res://assets/maps/skirmish/[p8]Random Islands (8p)_map.png` | `png` | 10.2 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p8]Tornado eye (8p) [by hxyy].tmx` | `tmx` | 24.5 KB | 地图本体 |
| `res://assets/maps/skirmish/[p8]Tornado eye (8p) [by hxyy]_map.png` | `png` | 34.4 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p8]Two Sides (8p).tmx` | `tmx` | 33.5 KB | 地图本体 |
| `res://assets/maps/skirmish/[p8]Two Sides (8p)_map.png` | `png` | 13.1 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p8]Two Sides Remake (8p)_moved` | （无） | 48 B | 占位 / 迁移标记（见文末说明） |
| `res://assets/maps/skirmish/[p8]Volcano (8p).tmx` | `tmx` | 39.2 KB | 地图本体 |
| `res://assets/maps/skirmish/[p8]Volcano (8p)_map.png` | `png` | 19.7 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[p8]Volcano Crater(8p).tmx` | `tmx` | 37.5 KB | 地图本体 |
| `res://assets/maps/skirmish/[p8]Volcano Crater(8p)_map.png` | `png` | 16.2 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[z;p10]Crossing Large (10p).tmx` | `tmx` | 51.3 KB | 地图本体 |
| `res://assets/maps/skirmish/[z;p10]Crossing Large (10p)_map.png` | `png` | 21.1 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[z;p10]Enclosed Island (10p).tmx` | `tmx` | 55.1 KB | 地图本体 |
| `res://assets/maps/skirmish/[z;p10]Enclosed Island (10p)_map.png` | `png` | 15.0 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[z;p10]Kingdoms (10p) [by Vulkan].tmx` | `tmx` | 46.5 KB | 地图本体 |
| `res://assets/maps/skirmish/[z;p10]Kingdoms (10p) [by Vulkan]_map.png` | `png` | 26.2 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[z;p10]Large Lava Divide (10p).tmx` | `tmx` | 39.1 KB | 地图本体 |
| `res://assets/maps/skirmish/[z;p10]Large Lava Divide (10p)_map.png` | `png` | 21.3 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[z;p10]Many Islands Large (10p).tmx` | `tmx` | 51.5 KB | 地图本体 |
| `res://assets/maps/skirmish/[z;p10]Many Islands Large (10p)_map.png` | `png` | 21.7 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[z;p10]Two Sides Remake (10p).tmx` | `tmx` | 18.3 KB | 地图本体 |
| `res://assets/maps/skirmish/[z;p10]Two Sides Remake (10p)_map.png` | `png` | 15.8 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[z;p10]Two_Large_Islands_(10p).tmx` | `tmx` | 44.8 KB | 地图本体 |
| `res://assets/maps/skirmish/[z;p10]Two_Large_Islands_(10p)_map.png` | `png` | 25.9 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[z;p10]Valley Arena (10p) [by_uber].tmx` | `tmx` | 41.1 KB | 地图本体 |
| `res://assets/maps/skirmish/[z;p10]Valley Arena (10p) [by_uber]_map.png` | `png` | 29.9 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/skirmish/[z;p10]Wetlands (10p).tmx` | `tmx` | 57.8 KB | 地图本体 |
| `res://assets/maps/skirmish/[z;p10]Wetlands (10p)_map.png` | `png` | 31.4 KB | 地图预览缩略图（地图本体是同名 .tmx） |

#### `maps/survival/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/maps/survival/[o1]Surrounded.tmx` | `tmx` | 19.7 KB | 地图本体 |
| `res://assets/maps/survival/[o1]Surrounded_map.png` | `png` | 28.4 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/survival/[o1]Surrounded_unit.png` | `png` | 2.2 KB | 图像素材 |
| `res://assets/maps/survival/[o2]Single Passage.tmx` | `tmx` | 16.7 KB | 地图本体 |
| `res://assets/maps/survival/[o2]Single Passage_map.png` | `png` | 20.4 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/survival/[o2]Single Passage_unit.png` | `png` | 2.1 KB | 图像素材 |
| `res://assets/maps/survival/[o3]Cornered Stronghold.tmx` | `tmx` | 18.8 KB | 地图本体 |
| `res://assets/maps/survival/[o3]Cornered Stronghold_map.png` | `png` | 15.0 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/survival/[o4]Valley Arena (2p) [map_by_uber].tmx` | `tmx` | 41.8 KB | 地图本体 |
| `res://assets/maps/survival/[o4]Valley Arena (2p) [map_by_uber]_map.png` | `png` | 34.4 KB | 地图预览缩略图（地图本体是同名 .tmx） |
| `res://assets/maps/survival/[z;o1]Surrounded_(Classic_Waves).tmx` | `tmx` | 19.8 KB | 地图本体 |
| `res://assets/maps/survival/[z;o1]Surrounded_(Classic_Waves)_map.png` | `png` | 30.9 KB | 地图预览缩略图（地图本体是同名 .tmx） |

#### `maps/testing/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/maps/testing/challenge_fortress2.tmx` | `tmx` | 20.5 KB | 地图本体 |
| `res://assets/maps/testing/shore_to_shore_testing.tmx` | `tmx` | 19.0 KB | 地图本体 |
| `res://assets/maps/testing/skirmish_forest_bugtest.tmx` | `tmx` | 39.0 KB | 地图本体 |
| `res://assets/maps/testing/skirmish_forest_customtest.tmx` | `tmx` | 33.3 KB | 地图本体 |
| `res://assets/maps/testing/skirmish_new_ice_demo.tmx` | `tmx` | 16.6 KB | 地图本体 |
| `res://assets/maps/testing/skirmish_split_demo.tmx` | `tmx` | 19.3 KB | 地图本体 |
| `res://assets/maps/testing/skirmish_volcano_demo.tmx` | `tmx` | 31.5 KB | 地图本体 |
| `res://assets/maps/testing/test_unit_volcano_crater.tmx` | `tmx` | 31.7 KB | 地图本体 |
| `res://assets/maps/testing/unit_stress_test.tmx` | `tmx` | 30.0 KB | 地图本体 |
| `res://assets/maps/testing/unit_stress_test_empty.tmx` | `tmx` | 28.9 KB | 地图本体 |
| `res://assets/maps/testing/unit_types_test.tmx` | `tmx` | 52.3 KB | 地图本体 |

### `music/`（9 个文件）

#### `music/attacked/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/music/attacked/Adama-Bobthede-11966.ogg` | `ogg` | 150.4 KB | 受击 / 战斗音乐 |

#### `music/buildup/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/music/buildup/[noloop]Ove Melaa - Theme Crystalized.ogg` | `ogg` | 4.41 MB | 渐进 / 建造阶段音乐 |
| `res://assets/music/buildup/[noloop]The Planets - Mars (Part A).ogg` | `ogg` | 2.67 MB | 渐进 / 建造阶段音乐 |
| `res://assets/music/buildup/[noloop]The Planets - Mars (Part B).ogg` | `ogg` | 2.76 MB | 渐进 / 建造阶段音乐 |
| `res://assets/music/buildup/Acti-Rudy_Ves-8657.ogg` | `ogg` | 325.9 KB | 渐进 / 建造阶段音乐 |
| `res://assets/music/buildup/Ove - Earth Is All We Have.ogg` | `ogg` | 1.83 MB | 渐进 / 建造阶段音乐 |

#### `music/starting/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/music/starting/battletanks1B.ogg` | `ogg` | 1.63 MB | 开局音乐 |
| `res://assets/music/starting/Cont-Edgen-6084.ogg` | `ogg` | 318.7 KB | 开局音乐 |
| `res://assets/music/starting/sile-Justin_R-6891.ogg` | `ogg` | 464.9 KB | 开局音乐 |

### `shaders/`（9 个文件）

#### `shaders/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/shaders/error.frag` | `frag` | 294 B | 片元着色器 |
| `res://assets/shaders/hueAddTeamColor.frag` | `frag` | 418 B | 片元着色器 |
| `res://assets/shaders/hueShiftTeamColor.frag` | `frag` | 635 B | 片元着色器 |
| `res://assets/shaders/plain.frag` | `frag` | 208 B | 片元着色器 |
| `res://assets/shaders/plain.vert` | `vert` | 218 B | 顶点着色器 |
| `res://assets/shaders/plainGDX.vert` | `vert` | 267 B | 顶点着色器 |
| `res://assets/shaders/post_base.frag` | `frag` | 268 B | 片元着色器 |
| `res://assets/shaders/post_displacement.frag` | `frag` | 1.2 KB | 片元着色器 |
| `res://assets/shaders/pureGreenTeamColor.frag` | `frag` | 697 B | 片元着色器 |

### `tilesets/`（220 个文件）

#### `tilesets/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/tilesets/decoration.tsx` | `tsx` | 178 B | 图块集定义 |
| `res://assets/tilesets/misc.tsx` | `tsx` | 1.3 KB | 图块集定义 |
| `res://assets/tilesets/units.tsx` | `tsx` | 25.5 KB | 图块集定义 |

#### `tilesets/bitmaps/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/tilesets/bitmaps/bridge.png` | `png` | 64.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/decoration.png` | `png` | 11.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/deepwater.png` | `png` | 1.3 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dirt.png` | `png` | 2.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dirt2dirt_flat.png` | `png` | 2.2 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dirt2dirt_ridge.png` | `png` | 5.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dirt2dirt_ridge_old.png` | `png` | 10.1 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dirt2ice_ridge.png` | `png` | 5.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dirt2lava_ridge.png` | `png` | 6.1 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dirt2longgrass_flat.png` | `png` | 8.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dirt2longgrass_ridge.png` | `png` | 6.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dirt2mountain_ridge.png` | `png` | 6.7 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dirt2sand_flat.png` | `png` | 5.6 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dirt2sand_ridge.png` | `png` | 5.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dirt2shallowwater_ridge.png` | `png` | 6.3 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dirt2snow_flat.png` | `png` | 7.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dirt2snow_ridge.png` | `png` | 5.7 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dirt2stone_ridge.png` | `png` | 5.6 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dirt_details.png` | `png` | 11.1 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/dust.png` | `png` | 7.7 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/fauna.png` | `png` | 12.1 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/fauna_dark.png` | `png` | 12.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/fauna_highland.png` | `png` | 20.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/ice.png` | `png` | 2.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/ice2dirt_flat.png` | `png` | 3.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/ice2ice_flat.png` | `png` | 6.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/ice2longgrass_flat.png` | `png` | 9.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/ice2nothing_ridge.png` | `png` | 5.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/ice2sand_flat.png` | `png` | 5.0 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/ice2shallowwater_broken.png` | `png` | 9.2 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/ice2shallowwater_ridge.png` | `png` | 7.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/ice2snow_flat.png` | `png` | 6.2 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/lava.png` | `png` | 13.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/lava2dirt_flat.png` | `png` | 4.5 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/lava2longgrass_flat.png` | `png` | 9.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/lava2sand_flat.png` | `png` | 6.1 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/lava2snow_flat.png` | `png` | 8.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass.png` | `png` | 22.3 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2dirt_flat.png` | `png` | 6.5 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2dirt_ridge.png` | `png` | 15.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2ice_flat.png` | `png` | 6.5 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2ice_ridge.png` | `png` | 15.6 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2lava_flat.png` | `png` | 7.1 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2lava_ridge.png` | `png` | 16.3 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2longgrass_flat.png` | `png` | 7.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2longgrass_hill.png` | `png` | 11.0 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2longgrass_ridge.png` | `png` | 15.6 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2mountain_flat.png` | `png` | 7.6 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2mountain_ridge.png` | `png` | 16.7 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2sand_flat.png` | `png` | 7.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2sand_ridge.png` | `png` | 16.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2shallowwater_flat.png` | `png` | 7.0 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2shallowwater_ridge.png` | `png` | 16.1 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2shortgrass_flat.png` | `png` | 3.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2snow_flat.png` | `png` | 7.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2snow_ridge.png` | `png` | 16.6 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2stone_flat.png` | `png` | 6.5 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longgrass2stone_ridge.png` | `png` | 15.7 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/longrass2darkgrass_flat.png` | `png` | 9.1 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/misc.png` | `png` | 10.3 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain.png` | `png` | 13.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2dirt_flat.png` | `png` | 4.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2dirt_ridge.png` | `png` | 13.2 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2highland_flat.png` | `png` | 9.3 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2ice_flat.png` | `png` | 9.0 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2ice_ridge.png` | `png` | 13.2 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2lava_flat.png` | `png` | 9.7 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2lava_ridge.png` | `png` | 13.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2longgrass_flat.png` | `png` | 10.0 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2longgrass_ridge.png` | `png` | 14.0 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2mountain_flat.png` | `png` | 9.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2mountain_hill.png` | `png` | 4.7 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2mountain_ridge.png` | `png` | 13.3 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2nothing_flat.png` | `png` | 8.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2nothing_ridge.png` | `png` | 13.2 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2sand_flat.png` | `png` | 5.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2sand_ridge.png` | `png` | 13.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2shallowwater_flat.png` | `png` | 9.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2shallowwater_flat.xcf` | `xcf` | 33.0 KB | GIMP 源文件（不参与运行时加载） |
| `res://assets/tilesets/bitmaps/mountain2shallowwater_ridge.png` | `png` | 14.0 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2snow_flat.png` | `png` | 7.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2snow_ridge.png` | `png` | 13.5 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2stone_flat.png` | `png` | 9.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/mountain2stone_ridge.png` | `png` | 12.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/nothing2dust_flat.png` | `png` | 6.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/nothing2road_flat.png` | `png` | 3.6 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/nothing2sand_flat.png` | `png` | 5.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand.png` | `png` | 8.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2.png` | `png` | 6.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2darksand_flat.png` | `png` | 8.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2darksand_ridge.png` | `png` | 19.2 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2dirt_flat.png` | `png` | 5.2 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2dirt_ridge.png` | `png` | 6.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2ice_flat.png` | `png` | 4.5 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2ice_ridge.png` | `png` | 6.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2lava_flat.png` | `png` | 5.7 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2lava_ridge.png` | `png` | 7.1 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2longgrass_flat.png` | `png` | 10.0 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2longgrass_ridge.png` | `png` | 7.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2mountain_flat.png` | `png` | 5.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2mountain_ridge.png` | `png` | 7.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2nothing_flat.png` | `png` | 5.7 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2sand_flat.png` | `png` | 4.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2sand_hill.png` | `png` | 3.3 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2sand_ridge.png` | `png` | 7.3 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2shallowwater_flat.png` | `png` | 5.7 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2shallowwater_ridge.png` | `png` | 7.6 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2snow_flat.png` | `png` | 5.1 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2snow_ridge.png` | `png` | 7.3 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2stone_flat.png` | `png` | 5.3 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand2stone_ridge.png` | `png` | 6.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/sand_dark.png` | `png` | 23.3 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/shallowwater.png` | `png` | 1.7 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/shallowwater2dirt_flat.png` | `png` | 4.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/shallowwater2longgrass_flat.png` | `png` | 9.6 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/shallowwater2sand_flat.png` | `png` | 6.2 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/shallowwater2snow_flat.png` | `png` | 7.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/shallowwater2water_flat.png` | `png` | 7.5 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/shortgrass.png` | `png` | 581 B | 图块位图 |
| `res://assets/tilesets/bitmaps/snow.png` | `png` | 10.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/snow2dirt_flat.png` | `png` | 4.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/snow2dirt_ridge.png` | `png` | 5.6 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/snow2ice_ridge.png` | `png` | 5.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/snow2lava_ridge.png` | `png` | 5.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/snow2longgrass_flat.png` | `png` | 10.1 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/snow2longgrass_ridge.png` | `png` | 6.5 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/snow2mountain_ridge.png` | `png` | 6.2 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/snow2sand_flat.png` | `png` | 5.3 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/snow2sand_ridge.png` | `png` | 5.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/snow2shallowwater_ridge.png` | `png` | 6.1 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/snow2snow_flat.png` | `png` | 5.5 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/snow2snow_hill.png` | `png` | 2.3 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/snow2snow_ridge.png` | `png` | 5.6 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/snow2stone_ridge.png` | `png` | 5.6 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/stone.png` | `png` | 6.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/stone2dirt_flat.png` | `png` | 3.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/stone2dirt_ridge.png` | `png` | 7.0 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/stone2ice_ridge.png` | `png` | 6.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/stone2lava.png` | `png` | 8.3 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/stone2lava_ridge.png` | `png` | 7.3 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/stone2longgrass_flat.png` | `png` | 9.2 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/stone2longgrass_ridge.png` | `png` | 7.9 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/stone2mountain_ridge.png` | `png` | 8.1 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/stone2sand_flat.png` | `png` | 5.5 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/stone2sand_ridge.png` | `png` | 7.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/stone2shallowwater_ridge.png` | `png` | 7.4 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/stone2snow.png` | `png` | 4.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/stone2snow_flat.png` | `png` | 7.5 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/stone2snow_ridge.png` | `png` | 7.2 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/stone2stone_ridge.png` | `png` | 6.2 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/units.png` | `png` | 121.8 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/water.png` | `png` | 1.7 KB | 图块位图 |
| `res://assets/tilesets/bitmaps/water2deepwater_flat.png` | `png` | 7.6 KB | 图块位图 |

#### `tilesets/ridges/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/tilesets/ridges/Dirt Dirt - Ridge.tsx` | `tsx` | 178 B | 图块集定义 |
| `res://assets/tilesets/ridges/Dirt ShalowWater - Ridge.tsx` | `tsx` | 193 B | 图块集定义 |
| `res://assets/tilesets/ridges/Ice Ice - Flat.tsx` | `tsx` | 172 B | 图块集定义 |
| `res://assets/tilesets/ridges/Ice ShallowWater - Broken.tsx` | `tsx` | 194 B | 图块集定义 |
| `res://assets/tilesets/ridges/Ice ShallowWater - Ridge.tsx` | `tsx` | 1.3 KB | 图块集定义 |
| `res://assets/tilesets/ridges/LongGrass Dirt - Flat.tsx` | `tsx` | 186 B | 图块集定义 |
| `res://assets/tilesets/ridges/LongGrass Dirt - Ridge.tsx` | `tsx` | 188 B | 图块集定义 |
| `res://assets/tilesets/ridges/LongGrass LongGrass - Hill.tsx` | `tsx` | 196 B | 图块集定义 |
| `res://assets/tilesets/ridges/LongGrass LongGrass - Ridge.tsx` | `tsx` | 2.2 KB | 图块集定义 |
| `res://assets/tilesets/ridges/LongGrass ShallowWater - Flat.tsx` | `tsx` | 1.4 KB | 图块集定义 |
| `res://assets/tilesets/ridges/LongGrass ShallowWater - Ridge.tsx` | `tsx` | 2.3 KB | 图块集定义 |
| `res://assets/tilesets/ridges/LongGrass ShortGrass - Flat.tsx` | `tsx` | 198 B | 图块集定义 |
| `res://assets/tilesets/ridges/Mountain Dirt - Flat.tsx` | `tsx` | 184 B | 图块集定义 |
| `res://assets/tilesets/ridges/Mountain Dirt - Ridge.tsx` | `tsx` | 186 B | 图块集定义 |
| `res://assets/tilesets/ridges/Mountain LongGrass - Flat.tsx` | `tsx` | 194 B | 图块集定义 |
| `res://assets/tilesets/ridges/Mountain Mountain - Hill.tsx` | `tsx` | 192 B | 图块集定义 |
| `res://assets/tilesets/ridges/Mountain Mountain - Ridge.tsx` | `tsx` | 194 B | 图块集定义 |
| `res://assets/tilesets/ridges/Mountain Nothing - Flat.tsx` | `tsx` | 190 B | 图块集定义 |
| `res://assets/tilesets/ridges/Mountain Nothing - Ridge.tsx` | `tsx` | 1.4 KB | 图块集定义 |
| `res://assets/tilesets/ridges/Mountain Sand - Flat.tsx` | `tsx` | 184 B | 图块集定义 |
| `res://assets/tilesets/ridges/Mountain Sand - Ridge.tsx` | `tsx` | 1.4 KB | 图块集定义 |
| `res://assets/tilesets/ridges/Mountain ShallowWater - Flat.tsx` | `tsx` | 1.4 KB | 图块集定义 |
| `res://assets/tilesets/ridges/Mountain ShallowWater - Ridge.tsx` | `tsx` | 202 B | 图块集定义 |
| `res://assets/tilesets/ridges/Mountain Snow - Flat.tsx` | `tsx` | 184 B | 图块集定义 |
| `res://assets/tilesets/ridges/Mountain Stone - Flat.tsx` | `tsx` | 186 B | 图块集定义 |
| `res://assets/tilesets/ridges/Mountain Stone - Ridge.tsx` | `tsx` | 1.5 KB | 图块集定义 |
| `res://assets/tilesets/ridges/Nothing Dust - Flat.tsx` | `tsx` | 182 B | 图块集定义 |
| `res://assets/tilesets/ridges/Nothing Road - Flat.tsx` | `tsx` | 182 B | 图块集定义 |
| `res://assets/tilesets/ridges/Nothing Sand - Flat.tsx` | `tsx` | 182 B | 图块集定义 |
| `res://assets/tilesets/ridges/Sand Dirt - Flat.tsx` | `tsx` | 176 B | 图块集定义 |
| `res://assets/tilesets/ridges/Sand Dirt - Ridge.tsx` | `tsx` | 178 B | 图块集定义 |
| `res://assets/tilesets/ridges/Sand LandGrass - Flat.tsx` | `tsx` | 186 B | 图块集定义 |
| `res://assets/tilesets/ridges/Sand Nothing - Flat - 2.tsx` | `tsx` | 241 B | 图块集定义 |
| `res://assets/tilesets/ridges/Sand Nothing - Flat.tsx` | `tsx` | 237 B | 图块集定义 |
| `res://assets/tilesets/ridges/Sand Sand - Hill.tsx` | `tsx` | 176 B | 图块集定义 |
| `res://assets/tilesets/ridges/Sand Sand - Ridge.tsx` | `tsx` | 1.3 KB | 图块集定义 |
| `res://assets/tilesets/ridges/Sand ShallowWater - Flat.tsx` | `tsx` | 192 B | 图块集定义 |
| `res://assets/tilesets/ridges/Sand ShallowWater - Ridge.tsx` | `tsx` | 194 B | 图块集定义 |
| `res://assets/tilesets/ridges/ShallowWater Water - Flat.tsx` | `tsx` | 194 B | 图块集定义 |
| `res://assets/tilesets/ridges/Snow Dirt - Flat.tsx` | `tsx` | 176 B | 图块集定义 |
| `res://assets/tilesets/ridges/Snow Dirt - Ridge.tsx` | `tsx` | 178 B | 图块集定义 |
| `res://assets/tilesets/ridges/Snow Ice - Ridge.tsx` | `tsx` | 176 B | 图块集定义 |
| `res://assets/tilesets/ridges/Snow Snow - Hill.tsx` | `tsx` | 176 B | 图块集定义 |
| `res://assets/tilesets/ridges/Snow Snow - ridge.tsx` | `tsx` | 178 B | 图块集定义 |
| `res://assets/tilesets/ridges/Stone Lava - Ridge.tsx` | `tsx` | 1.3 KB | 图块集定义 |
| `res://assets/tilesets/ridges/Stone Sand - Flat.tsx` | `tsx` | 202 B | 图块集定义 |
| `res://assets/tilesets/ridges/Stone ShallowWater - ridge.tsx` | `tsx` | 196 B | 图块集定义 |
| `res://assets/tilesets/ridges/Stone Snow - ridge.tsx` | `tsx` | 174 B | 图块集定义 |
| `res://assets/tilesets/ridges/Stone Stone - Ridge.tsx` | `tsx` | 1.6 KB | 图块集定义 |
| `res://assets/tilesets/ridges/Water DeepWater - Flat.tsx` | `tsx` | 188 B | 图块集定义 |

#### `tilesets/terrain/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/tilesets/terrain/Deep Water.tsx` | `tsx` | 165 B | 图块集定义 |
| `res://assets/tilesets/terrain/Dirt.tsx` | `tsx` | 154 B | 图块集定义 |
| `res://assets/tilesets/terrain/Dirt_Details.tsx` | `tsx` | 170 B | 图块集定义 |
| `res://assets/tilesets/terrain/Dust.tsx` | `tsx` | 154 B | 图块集定义 |
| `res://assets/tilesets/terrain/Ice.tsx` | `tsx` | 152 B | 图块集定义 |
| `res://assets/tilesets/terrain/Lava.tsx` | `tsx` | 1.4 KB | 图块集定义 |
| `res://assets/tilesets/terrain/Long Grass.tsx` | `tsx` | 283 B | 图块集定义 |
| `res://assets/tilesets/terrain/Mountain.tsx` | `tsx` | 162 B | 图块集定义 |
| `res://assets/tilesets/terrain/Sand.tsx` | `tsx` | 154 B | 图块集定义 |
| `res://assets/tilesets/terrain/Shallow Water.tsx` | `tsx` | 171 B | 图块集定义 |
| `res://assets/tilesets/terrain/Short Grass.tsx` | `tsx` | 167 B | 图块集定义 |
| `res://assets/tilesets/terrain/Snow.tsx` | `tsx` | 154 B | 图块集定义 |
| `res://assets/tilesets/terrain/Stone.tsx` | `tsx` | 156 B | 图块集定义 |
| `res://assets/tilesets/terrain/Water.tsx` | `tsx` | 297 B | 图块集定义 |

### `translations/`（15 个文件）

#### `translations/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/translations/Strings.properties` | `properties` | 68.9 KB | 本地化字符串表 |
| `res://assets/translations/Strings_by.properties` | `properties` | 38.5 KB | 本地化字符串表 |
| `res://assets/translations/Strings_de.properties` | `properties` | 40.0 KB | 本地化字符串表 |
| `res://assets/translations/Strings_es.properties` | `properties` | 29.1 KB | 本地化字符串表 |
| `res://assets/translations/Strings_fr.properties` | `properties` | 27.0 KB | 本地化字符串表 |
| `res://assets/translations/Strings_it.properties` | `properties` | 41.1 KB | 本地化字符串表 |
| `res://assets/translations/Strings_ja.properties` | `properties` | 26.2 KB | 本地化字符串表 |
| `res://assets/translations/Strings_nl.properties` | `properties` | 28.2 KB | 本地化字符串表 |
| `res://assets/translations/Strings_pl.properties` | `properties` | 21.3 KB | 本地化字符串表 |
| `res://assets/translations/Strings_pt.properties` | `properties` | 40.8 KB | 本地化字符串表 |
| `res://assets/translations/Strings_ru.properties` | `properties` | 49.4 KB | 本地化字符串表 |
| `res://assets/translations/Strings_tr.properties` | `properties` | 21.6 KB | 本地化字符串表 |
| `res://assets/translations/Strings_uk.properties` | `properties` | 60.4 KB | 本地化字符串表 |
| `res://assets/translations/Strings_zh.properties` | `properties` | 23.3 KB | 本地化字符串表 |
| `res://assets/translations/Strings_zh_cn.properties` | `properties` | 42.8 KB | 本地化字符串表 |

### `units/`（410 个文件）

#### `units/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/all-units.template` | `template` | 94 B | 数据模板 |
| `res://assets/units/do_NOT_put_your_modded_units_here.txt` | `txt` | 289 B | 说明文本 |

#### `units/aa_beam_gunship/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/aa_beam_gunship/aa_beam_gunship.ini` | `ini` | 2.6 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/aa_beam_gunship/aa_beam_gunship_afterburn.ini` | `ini` | 2.0 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/aa_beam_gunship/base3.png` | `png` | 4.4 KB | 单位贴图 |
| `res://assets/units/aa_beam_gunship/base3_dead.png` | `png` | 4.8 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/aa_beam_gunship/beam_turret.png` | `png` | 3.2 KB | 单位炮塔贴图 |

#### `units/amphibious_jet/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/amphibious_jet/amphibious_jet.ini` | `ini` | 4.6 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/amphibious_jet/amphibious_jet.png` | `png` | 645 B | 单位贴图 |
| `res://assets/units/amphibious_jet/amphibious_jet_dead.png` | `png` | 506 B | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/amphibious_jet/amphibious_jet_p1.png` | `png` | 405 B | 单位贴图 |
| `res://assets/units/amphibious_jet/amphibious_jet_p2.png` | `png` | 430 B | 单位贴图 |
| `res://assets/units/amphibious_jet/amphibious_jet_transition.ini` | `ini` | 489 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/amphibious_jet/amphibious_jet_underwater.ini` | `ini` | 1.5 KB | 单位 / 建筑 / 模块属性定义 |

#### `units/bomber/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/bomber/base.png` | `png` | 3.7 KB | 单位贴图 |
| `res://assets/units/bomber/base_dead.png` | `png` | 3.9 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/bomber/bomber.ini` | `ini` | 2.2 KB | 单位 / 建筑 / 模块属性定义 |

#### `units/bug_base/bug_generator/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/bug_base/bug_generator/bug_generator.ini` | `ini` | 2.1 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/bug_base/bug_generator/bug_generator.png` | `png` | 5.4 KB | 单位贴图 |
| `res://assets/units/bug_base/bug_generator/bug_generator2.png` | `png` | 7.2 KB | 单位贴图 |
| `res://assets/units/bug_base/bug_generator/bug_generator3.png` | `png` | 5.3 KB | 单位贴图 |
| `res://assets/units/bug_base/bug_generator/bug_generator4.png` | `png` | 3.8 KB | 单位贴图 |
| `res://assets/units/bug_base/bug_generator/bug_generatorT2.ini` | `ini` | 1.9 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/bug_base/bug_generator/leg.png` | `png` | 3.1 KB | 单位贴图 |

#### `units/bug_melee/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/bug_melee/bug_melee_t31.ini` | `ini` | 2.2 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/bug_melee/bug_meleet31.png` | `png` | 28.0 KB | 单位贴图 |
| `res://assets/units/bug_melee/bug_meleet31_dead.png` | `png` | 8.5 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/bug_melee/leg.png` | `png` | 3.1 KB | 单位贴图 |
| `res://assets/units/bug_melee/leg2.png` | `png` | 3.2 KB | 单位贴图 |
| `res://assets/units/bug_melee/leg3.png` | `png` | 3.5 KB | 单位贴图 |
| `res://assets/units/bug_melee/leg4.png` | `png` | 3.6 KB | 单位贴图 |
| `res://assets/units/bug_melee/leg4_2.png` | `png` | 3.6 KB | 单位贴图 |
| `res://assets/units/bug_melee/leg5.png` | `png` | 3.6 KB | 单位贴图 |

#### `units/classic_bugs/bug_bee/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/classic_bugs/bug_bee/bug_bee.ini` | `ini` | 1.6 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/classic_bugs/bug_bee/bug_bee.png` | `png` | 1.7 KB | 单位贴图 |

#### `units/classic_bugs/bug_extractor/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/classic_bugs/bug_extractor/bug_extractor.ini` | `ini` | 1.5 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/classic_bugs/bug_extractor/bug_extractor.png` | `png` | 1.9 KB | 单位贴图 |
| `res://assets/units/classic_bugs/bug_extractor/bug_extractorT2.ini` | `ini` | 349 B | 单位 / 建筑 / 模块属性定义 |

#### `units/classic_bugs/bug_fly/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/classic_bugs/bug_fly/bug_fly.ini` | `ini` | 1.5 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/classic_bugs/bug_fly/bug_fly.png` | `png` | 1.8 KB | 单位贴图 |

#### `units/classic_bugs/bug_generator/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/classic_bugs/bug_generator/bug_generator.ini` | `ini` | 1.8 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/classic_bugs/bug_generator/bug_generator.png` | `png` | 1.4 KB | 单位贴图 |
| `res://assets/units/classic_bugs/bug_generator/bug_generatorT2.ini` | `ini` | 352 B | 单位 / 建筑 / 模块属性定义 |

#### `units/classic_bugs/bug_melee/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/classic_bugs/bug_melee/bug_dead.png` | `png` | 3.3 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/classic_bugs/bug_melee/bug_melee.ini` | `ini` | 1.6 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/classic_bugs/bug_melee/bug_melee.png` | `png` | 4.2 KB | 单位贴图 |
| `res://assets/units/classic_bugs/bug_melee/bug_melee_large.ini` | `ini` | 698 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/classic_bugs/bug_melee/bug_melee_small.ini` | `ini` | 690 B | 单位 / 建筑 / 模块属性定义 |

#### `units/classic_bugs/bug_nest/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/classic_bugs/bug_nest/bug_nest.ini` | `ini` | 1.4 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/classic_bugs/bug_nest/bug_nest_back.png` | `png` | 2.0 KB | 单位贴图 |
| `res://assets/units/classic_bugs/bug_nest/bug_nest_front.png` | `png` | 1.5 KB | 单位贴图 |
| `res://assets/units/classic_bugs/bug_nest/bug_nest_open.png` | `png` | 3.6 KB | 单位贴图 |

#### `units/classic_bugs/bug_ranged/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/classic_bugs/bug_ranged/bug_ranged.ini` | `ini` | 1.5 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/classic_bugs/bug_ranged/bug_ranged.png` | `png` | 4.1 KB | 单位贴图 |

#### `units/classic_bugs/bug_spore/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/classic_bugs/bug_spore/bug_spore.ini` | `ini` | 1.5 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/classic_bugs/bug_spore/bug_spore.png` | `png` | 3.3 KB | 单位贴图 |

#### `units/classic_bugs/bug_turret/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/classic_bugs/bug_turret/bug_turret.ini` | `ini` | 1.6 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/classic_bugs/bug_turret/bug_turret.png` | `png` | 998 B | 单位炮塔贴图 |

#### `units/classic_bugs/bugs/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/classic_bugs/bugs/bug_pickup.ini` | `ini` | 1.4 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/classic_bugs/bugs/bug_pickup.png` | `png` | 4.3 KB | 单位贴图 |
| `res://assets/units/classic_bugs/bugs/bug_wasp.ini` | `ini` | 1.5 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/classic_bugs/bugs/bug_wasp.png` | `png` | 4.0 KB | 单位贴图 |

#### `units/classic_bugs/bugs_t2/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/classic_bugs/bugs_t2/bug_ranged_t2.ini` | `ini` | 2.3 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/classic_bugs/bugs_t2/bug_ranged_t2.png` | `png` | 4.0 KB | 单位贴图 |
| `res://assets/units/classic_bugs/bugs_t2/foot.png` | `png` | 229 B | 单位贴图 |
| `res://assets/units/classic_bugs/bugs_t2/leg.png` | `png` | 341 B | 单位贴图 |

#### `units/combat_engineer/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/combat_engineer/base.png` | `png` | 2.4 KB | 单位贴图 |
| `res://assets/units/combat_engineer/base_dead.png` | `png` | 1.7 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/combat_engineer/combat_engineer.ini` | `ini` | 3.3 KB | 单位 / 建筑 / 模块属性定义 |

#### `units/experimental_carrier/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/experimental_carrier/anti_air_top_flakgun.png` | `png` | 3.3 KB | 单位贴图 |
| `res://assets/units/experimental_carrier/Experiemental_carrier.ini` | `ini` | 6.7 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/experimental_carrier/Experiemental_carrier.png` | `png` | 6.9 KB | 单位贴图 |
| `res://assets/units/experimental_carrier/Experiemental_carrier_dead.png` | `png` | 7.0 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/experimental_carrier/projectile.png` | `png` | 2.7 KB | 单位贴图 |
| `res://assets/units/experimental_carrier/turret_top_artillery.png` | `png` | 3.2 KB | 单位贴图 |
| `res://assets/units/experimental_carrier/turret_top_cannon.png` | `png` | 3.2 KB | 单位贴图 |

#### `units/experimental_dropship/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/experimental_dropship/experimental_dropship.ini` | `ini` | 2.5 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/experimental_dropship/experimental_dropship.png` | `png` | 5.0 KB | 单位贴图 |
| `res://assets/units/experimental_dropship/experimental_dropship_dead.png` | `png` | 1.9 KB | 单位残骸 / 死亡状态贴图 |

#### `units/experimental_gunship/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/experimental_gunship/body.png` | `png` | 4.9 KB | 单位贴图 |
| `res://assets/units/experimental_gunship/body_dead.png` | `png` | 7.7 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/experimental_gunship/door.png` | `png` | 3.0 KB | 单位贴图 |
| `res://assets/units/experimental_gunship/experimental_gunship.ini` | `ini` | 12.4 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/experimental_gunship/experimental_gunship_landed.ini` | `ini` | 1.9 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/experimental_gunship/turbine.png` | `png` | 3.0 KB | 单位贴图 |

#### `units/experimental_spider/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/experimental_spider/body.png` | `png` | 2.2 KB | 单位贴图 |
| `res://assets/units/experimental_spider/body_dead.png` | `png` | 3.7 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/experimental_spider/experimental_spider.ini` | `ini` | 8.9 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/experimental_spider/experimental_tank_turret2.png` | `png` | 2.9 KB | 单位贴图 |
| `res://assets/units/experimental_spider/foot.png` | `png` | 423 B | 单位贴图 |
| `res://assets/units/experimental_spider/leg.png` | `png` | 427 B | 单位贴图 |
| `res://assets/units/experimental_spider/spider_turret_base.png` | `png` | 765 B | 单位炮塔贴图 |

#### `units/experimental_tank/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/experimental_tank/experimental_tank.ini` | `ini` | 4.8 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/experimental_tank/experimental_tank.png` | `png` | 7.0 KB | 单位贴图 |
| `res://assets/units/experimental_tank/experimental_tank_barrel.png` | `png` | 207 B | 单位贴图 |
| `res://assets/units/experimental_tank/experimental_tank_dead.png` | `png` | 7.7 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/experimental_tank/experimental_tank_turret.png` | `png` | 2.9 KB | 单位炮塔贴图 |

#### `units/extractor/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/extractor/extractor.ini` | `ini` | 686 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/extractor/extractor.png` | `png` | 2.9 KB | 单位贴图 |
| `res://assets/units/extractor/extractor_back.png` | `png` | 550 B | 单位贴图 |
| `res://assets/units/extractor/extractor_common.ini` | `ini` | 1.3 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/extractor/extractor_t2.png` | `png` | 2.9 KB | 单位贴图 |
| `res://assets/units/extractor/extractor_t3.png` | `png` | 3.0 KB | 单位贴图 |
| `res://assets/units/extractor/extractor_t3_overclocked.png` | `png` | 3.2 KB | 单位贴图 |
| `res://assets/units/extractor/extractor_t3_reinforced.png` | `png` | 3.0 KB | 单位贴图 |
| `res://assets/units/extractor/extractorT2.ini` | `ini` | 552 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/extractor/extractorT3.ini` | `ini` | 903 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/extractor/extractorT3_overclocked.ini` | `ini` | 674 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/extractor/extractorT3_reinforced.ini` | `ini` | 748 B | 单位 / 建筑 / 模块属性定义 |

#### `units/fabricator/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/fabricator/fabricator_dead.png` | `png` | 2.1 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/fabricator/fabricatorT1.ini` | `ini` | 1.7 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/fabricator/fabricatorT1.png` | `png` | 3.9 KB | 单位贴图 |
| `res://assets/units/fabricator/fabricatorT2.ini` | `ini` | 784 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/fabricator/fabricatorT2.png` | `png` | 3.9 KB | 单位贴图 |
| `res://assets/units/fabricator/fabricatorT3.ini` | `ini` | 540 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/fabricator/fabricatorT3.png` | `png` | 3.9 KB | 单位贴图 |

#### `units/fire_bee/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/fire_bee/body.png` | `png` | 6.0 KB | 单位贴图 |
| `res://assets/units/fire_bee/body_dead.png` | `png` | 2.0 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/fire_bee/fire_bee.ini` | `ini` | 3.3 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/fire_bee/small_laser_turret.png` | `png` | 2.8 KB | 单位炮塔贴图 |

#### `units/heavy_aa_ship/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/heavy_aa_ship/anti_air_top_flakgun.png` | `png` | 2.0 KB | 单位贴图 |
| `res://assets/units/heavy_aa_ship/heavy_aa_ship.ini` | `ini` | 1.9 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/heavy_aa_ship/heavy_aa_ship.png` | `png` | 18.8 KB | 单位贴图 |
| `res://assets/units/heavy_aa_ship/heavy_aa_ship_dead.png` | `png` | 19.3 KB | 单位残骸 / 死亡状态贴图 |

#### `units/heavy_battleship/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/heavy_battleship/heavy_battleship.ini` | `ini` | 2.7 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/heavy_battleship/heavy_battleship.png` | `png` | 4.0 KB | 单位贴图 |
| `res://assets/units/heavy_battleship/heavy_battleship_dead.png` | `png` | 4.2 KB | 单位残骸 / 死亡状态贴图 |

#### `units/heavy_interceptor/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/heavy_interceptor/base.png` | `png` | 3.8 KB | 单位贴图 |
| `res://assets/units/heavy_interceptor/base2.png` | `png` | 3.9 KB | 单位贴图 |
| `res://assets/units/heavy_interceptor/base_dead.png` | `png` | 3.8 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/heavy_interceptor/base_shadow.png` | `png` | 2.8 KB | 单位贴图 |
| `res://assets/units/heavy_interceptor/heavyInterceptor.ini` | `ini` | 2.1 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/heavy_interceptor/turret.png` | `png` | 2.7 KB | 单位贴图 |

#### `units/heavy_missile_ship/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/heavy_missile_ship/body.png` | `png` | 4.9 KB | 单位贴图 |
| `res://assets/units/heavy_missile_ship/body_dead.png` | `png` | 5.4 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/heavy_missile_ship/heavy_missile_ship.ini` | `ini` | 2.9 KB | 单位 / 建筑 / 模块属性定义 |

#### `units/heavy_sub/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/heavy_sub/base.png` | `png` | 1.7 KB | 单位贴图 |
| `res://assets/units/heavy_sub/base_dead.png` | `png` | 1.2 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/heavy_sub/heavy_sub.ini` | `ini` | 2.9 KB | 单位 / 建筑 / 模块属性定义 |

#### `units/helicopter/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/helicopter/helicopter.ini` | `ini` | 1.6 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/helicopter/helicopter.png` | `png` | 3.9 KB | 单位贴图 |
| `res://assets/units/helicopter/helicopter_blades.png` | `png` | 3.9 KB | 单位贴图 |
| `res://assets/units/helicopter/helicopter_dead.png` | `png` | 867 B | 单位残骸 / 死亡状态贴图 |

#### `units/interceptor/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/interceptor/interceptor.ini` | `ini` | 1.7 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/interceptor/interceptor.png` | `png` | 572 B | 单位贴图 |
| `res://assets/units/interceptor/interceptor_dead.png` | `png` | 650 B | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/interceptor/interceptor_shadow.png` | `png` | 164 B | 单位贴图 |
| `res://assets/units/interceptor/interceptor_turret.png` | `png` | 196 B | 单位炮塔贴图 |

#### `units/laboratory/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/laboratory/base.png` | `png` | 7.4 KB | 单位贴图 |
| `res://assets/units/laboratory/base_dead.png` | `png` | 7.3 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/laboratory/laboratory.ini` | `ini` | 1.4 KB | 单位 / 建筑 / 模块属性定义 |

#### `units/laser_tank/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/laser_tank/laser_tank.ini` | `ini` | 2.2 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/laser_tank/laser_tank.png` | `png` | 1.4 KB | 单位贴图 |
| `res://assets/units/laser_tank/laser_tank_barrel.png` | `png` | 372 B | 单位贴图 |
| `res://assets/units/laser_tank/laser_tank_charge.png` | `png` | 3.1 KB | 单位贴图 |
| `res://assets/units/laser_tank/laser_tank_dead.png` | `png` | 3.6 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/laser_tank/laser_tank_turret.png` | `png` | 2.9 KB | 单位炮塔贴图 |

#### `units/light_gunship/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/light_gunship/base.png` | `png` | 3.1 KB | 单位贴图 |
| `res://assets/units/light_gunship/base_dead.png` | `png` | 3.2 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/light_gunship/light_gunship.ini` | `ini` | 3.1 KB | 单位 / 建筑 / 模块属性定义 |

#### `units/light_sub/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/light_sub/base.png` | `png` | 752 B | 单位贴图 |
| `res://assets/units/light_sub/base_dead.png` | `png` | 499 B | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/light_sub/light_sub.ini` | `ini` | 1.8 KB | 单位 / 建筑 / 模块属性定义 |

#### `units/mammoth_tank/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/mammoth_tank/mammoth_tank.ini` | `ini` | 2.9 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mammoth_tank/mammoth_tank.png` | `png` | 4.4 KB | 单位贴图 |
| `res://assets/units/mammoth_tank/mammoth_tank_coil.png` | `png` | 258 B | 单位贴图 |
| `res://assets/units/mammoth_tank/mammoth_tank_dead.png` | `png` | 1.6 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/mammoth_tank/mammoth_tank_turret.png` | `png` | 2.9 KB | 单位炮塔贴图 |

#### `units/mech_engineer/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/mech_engineer/body.png` | `png` | 4.0 KB | 单位贴图 |
| `res://assets/units/mech_engineer/body_dead.png` | `png` | 4.0 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/mech_engineer/cannon.png` | `png` | 3.6 KB | 单位贴图 |
| `res://assets/units/mech_engineer/foot.png` | `png` | 3.2 KB | 单位贴图 |
| `res://assets/units/mech_engineer/leg.png` | `png` | 3.4 KB | 单位贴图 |
| `res://assets/units/mech_engineer/mech_engineer.ini` | `ini` | 3.4 KB | 单位 / 建筑 / 模块属性定义 |

#### `units/mech_factory/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/mech_factory/mechFactory.ini` | `ini` | 2.0 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mech_factory/mechFactoryBottom.png` | `png` | 2.4 KB | 单位贴图 |
| `res://assets/units/mech_factory/mechFactoryDead.png` | `png` | 3.4 KB | 单位贴图 |
| `res://assets/units/mech_factory/mechFactoryDoor.png` | `png` | 161 B | 单位贴图 |
| `res://assets/units/mech_factory/mechFactoryT2.ini` | `ini` | 660 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mech_factory/mechFactoryTop.png` | `png` | 1.8 KB | 单位贴图 |
| `res://assets/units/mech_factory/mechFactoryTopT2.png` | `png` | 1.8 KB | 单位贴图 |
| `res://assets/units/mech_factory/mechFactoryTopT3.png` | `png` | 1.8 KB | 单位贴图 |

#### `units/mechs_large/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/mechs_large/ArtilleryTurret.png` | `png` | 3.2 KB | 单位贴图 |
| `res://assets/units/mechs_large/bunkerTurret.png` | `png` | 508 B | 单位贴图 |
| `res://assets/units/mechs_large/foot.png` | `png` | 457 B | 单位贴图 |
| `res://assets/units/mechs_large/foot_med.png` | `png` | 270 B | 单位贴图 |
| `res://assets/units/mechs_large/foot_small.png` | `png` | 184 B | 单位贴图 |
| `res://assets/units/mechs_large/foot_small2.png` | `png` | 293 B | 单位贴图 |
| `res://assets/units/mechs_large/heavyMisssileTurret.png` | `png` | 3.2 KB | 单位贴图 |
| `res://assets/units/mechs_large/leg.png` | `png` | 339 B | 单位贴图 |
| `res://assets/units/mechs_large/legs.png` | `png` | 4.4 KB | 单位贴图 |
| `res://assets/units/mechs_large/mech_artillery.ini` | `ini` | 2.0 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mechs_large/mech_bunker.ini` | `ini` | 3.2 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mechs_large/mech_bunker_deployed.ini` | `ini` | 1.7 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mechs_large/mech_flame.ini` | `ini` | 3.7 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mechs_large/mech_flying_landed.ini` | `ini` | 2.0 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mechs_large/mech_flying_takeoff.ini` | `ini` | 1.2 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mechs_large/mech_heavyMissile.ini` | `ini` | 3.4 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mechs_large/mech_large_common.ini` | `ini` | 858 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mechs_large/mech_laser.ini` | `ini` | 1.9 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mechs_large/mech_lightning.ini` | `ini` | 3.9 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mechs_large/mech_med_common.ini` | `ini` | 845 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mechs_large/mech_minigun.ini` | `ini` | 2.0 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mechs_large/smallTurret.png` | `png` | 3.1 KB | 单位贴图 |
| `res://assets/units/mechs_large/smallTurret2.png` | `png` | 3.1 KB | 单位贴图 |
| `res://assets/units/mechs_large/topArtillery.png` | `png` | 1.0 KB | 单位贴图 |
| `res://assets/units/mechs_large/topBunker.png` | `png` | 3.2 KB | 单位贴图 |
| `res://assets/units/mechs_large/topBunkerDead.png` | `png` | 3.5 KB | 单位贴图 |
| `res://assets/units/mechs_large/topFlame.png` | `png` | 3.7 KB | 单位贴图 |
| `res://assets/units/mechs_large/topFlying.png` | `png` | 3.5 KB | 单位贴图 |
| `res://assets/units/mechs_large/topHeavyMissile.png` | `png` | 3.3 KB | 单位贴图 |
| `res://assets/units/mechs_large/topLaser.png` | `png` | 3.7 KB | 单位贴图 |
| `res://assets/units/mechs_large/topLightning.png` | `png` | 3.8 KB | 单位贴图 |
| `res://assets/units/mechs_large/topMinigun.png` | `png` | 1.5 KB | 单位贴图 |

#### `units/mechs_small/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/mechs_small/foot.png` | `png` | 2.7 KB | 单位贴图 |
| `res://assets/units/mechs_small/leg.png` | `png` | 256 B | 单位贴图 |
| `res://assets/units/mechs_small/legs.png` | `png` | 4.4 KB | 单位贴图 |
| `res://assets/units/mechs_small/legs_ld.png` | `png` | 3.1 KB | 单位贴图 |
| `res://assets/units/mechs_small/mech_gun.ini` | `ini` | 2.1 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mechs_small/mech_missile.ini` | `ini` | 1.3 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mechs_small/mechs_small_common.ini` | `ini` | 1.2 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/mechs_small/topGun.png` | `png` | 2.9 KB | 单位贴图 |
| `res://assets/units/mechs_small/topMissile.png` | `png` | 3.0 KB | 单位贴图 |

#### `units/miscellaneous/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/miscellaneous/example_faction_picker.ini` | `ini` | 648 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/miscellaneous/flare_10s.ini` | `ini` | 1.1 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/miscellaneous/picker.png` | `png` | 778 B | 单位贴图 |

#### `units/missile_airship/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/missile_airship/body.png` | `png` | 3.5 KB | 单位贴图 |
| `res://assets/units/missile_airship/body_dead.png` | `png` | 3.6 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/missile_airship/missile_airship.ini` | `ini` | 1.9 KB | 单位 / 建筑 / 模块属性定义 |

#### `units/missile_tank/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/missile_tank/missile_tank.ini` | `ini` | 1.9 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/missile_tank/missile_tank.png` | `png` | 4.0 KB | 单位贴图 |
| `res://assets/units/missile_tank/missile_tank_dead.png` | `png` | 4.0 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/missile_tank/missile_tank_turret.png` | `png` | 3.0 KB | 单位炮塔贴图 |

#### `units/missing_unit/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/missing_unit/missing.ini` | `ini` | 1016 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/missing_unit/missing.png` | `png` | 525 B | 单位贴图 |

#### `units/modular_spider/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/modular_spider/antiair.ini` | `ini` | 1.6 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/antiairFlak.ini` | `ini` | 1.3 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/antiairT2.ini` | `ini` | 1.2 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/antinuke.ini` | `ini` | 3.9 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/antinuke.png` | `png` | 523 B | 单位贴图 |
| `res://assets/units/modular_spider/artillery.ini` | `ini` | 4.4 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/baseSlot.ini` | `ini` | 838 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/blink.ini` | `ini` | 1.3 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/blink.png` | `png` | 773 B | 单位贴图 |
| `res://assets/units/modular_spider/body.png` | `png` | 3.1 KB | 单位贴图 |
| `res://assets/units/modular_spider/body_dead.png` | `png` | 3.7 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/modular_spider/body_ui.png` | `png` | 698 B | 单位贴图 |
| `res://assets/units/modular_spider/common_slot.ini` | `ini` | 2.5 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/common_weapon_slot.ini` | `ini` | 129 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/emptySlot.ini` | `ini` | 3.3 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/fabricator.ini` | `ini` | 822 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/fabricatorT1.png` | `png` | 508 B | 单位贴图 |
| `res://assets/units/modular_spider/fabricatorT2.ini` | `ini` | 251 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/fabricatorT2.png` | `png` | 523 B | 单位贴图 |
| `res://assets/units/modular_spider/gunturret.ini` | `ini` | 1.1 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/gunturretT2.ini` | `ini` | 850 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/icon_selected.png` | `png` | 5.1 KB | 图标贴图 |
| `res://assets/units/modular_spider/laser_defense.ini` | `ini` | 587 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/laser_defense.png` | `png` | 662 B | 单位贴图 |
| `res://assets/units/modular_spider/leg.png` | `png` | 429 B | 单位贴图 |
| `res://assets/units/modular_spider/lightning.ini` | `ini` | 1.8 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/modular_spider.ini` | `ini` | 11.5 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/modular_spider_nonEmpty.ini` | `ini` | 554 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/shieldGen.ini` | `ini` | 585 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/shieldGen.png` | `png` | 590 B | 单位贴图 |
| `res://assets/units/modular_spider/smallgun.ini` | `ini` | 1.1 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/smallgunT2.ini` | `ini` | 833 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/speed.ini` | `ini` | 449 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/modular_spider/speed.png` | `png` | 712 B | 单位贴图 |
| `res://assets/units/modular_spider/speed_incomplete.ini` | `ini` | 306 B | 单位 / 建筑 / 模块属性定义 |

#### `units/nautilus/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/nautilus/body.png` | `png` | 4.6 KB | 单位贴图 |
| `res://assets/units/nautilus/body2.png` | `png` | 4.2 KB | 单位贴图 |
| `res://assets/units/nautilus/body_dead.png` | `png` | 5.5 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/nautilus/bodyShadow1.png` | `png` | 2.9 KB | 单位贴图 |
| `res://assets/units/nautilus/bodyShadow2.png` | `png` | 2.9 KB | 单位贴图 |
| `res://assets/units/nautilus/foot.png` | `png` | 2.7 KB | 单位贴图 |
| `res://assets/units/nautilus/leg.png` | `png` | 2.8 KB | 单位贴图 |
| `res://assets/units/nautilus/nautilus.ini` | `ini` | 9.1 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/nautilus/nautilusLand.ini` | `ini` | 2.4 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/nautilus/nautilusSurface.ini` | `ini` | 2.4 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/nautilus/siloLeft.png` | `png` | 3.1 KB | 单位贴图 |
| `res://assets/units/nautilus/siloRight.png` | `png` | 3.1 KB | 单位贴图 |

#### `units/nautilus/robotCrab/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/nautilus/robotCrab/base.png` | `png` | 3.0 KB | 单位贴图 |
| `res://assets/units/nautilus/robotCrab/base_dead.png` | `png` | 3.2 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/nautilus/robotCrab/leg.png` | `png` | 2.8 KB | 单位贴图 |
| `res://assets/units/nautilus/robotCrab/robotCrab.ini` | `ini` | 2.8 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/nautilus/robotCrab/robotCrabWater.ini` | `ini` | 2.0 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/nautilus/robotCrab/turret.png` | `png` | 2.8 KB | 单位贴图 |

#### `units/nukes/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/nukes/antinuke_launcher.ini` | `ini` | 4.3 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/nukes/antinuke_launcher_back.png` | `png` | 1.6 KB | 单位贴图 |
| `res://assets/units/nukes/antinuke_launcher_dead.png` | `png` | 2.1 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/nukes/antinuke_launcher_door_l.png` | `png` | 196 B | 单位贴图 |
| `res://assets/units/nukes/antinuke_launcher_door_r.png` | `png` | 242 B | 单位贴图 |
| `res://assets/units/nukes/antinuke_launcher_front.png` | `png` | 1.6 KB | 单位贴图 |
| `res://assets/units/nukes/nuke_launcher.ini` | `ini` | 5.2 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/nukes/nuke_launcher_back.png` | `png` | 7.2 KB | 单位贴图 |
| `res://assets/units/nukes/nuke_launcher_dead.png` | `png` | 3.7 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/nukes/nuke_launcher_door_l.png` | `png` | 3.1 KB | 单位贴图 |
| `res://assets/units/nukes/nuke_launcher_door_r.png` | `png` | 3.1 KB | 单位贴图 |
| `res://assets/units/nukes/nuke_launcher_front.png` | `png` | 6.7 KB | 单位贴图 |

#### `units/outpost/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/outpost/outpost.ini` | `ini` | 1.0 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/outpost/outpost.png` | `png` | 2.2 KB | 单位贴图 |
| `res://assets/units/outpost/outpostT2.ini` | `ini` | 276 B | 单位 / 建筑 / 模块属性定义 |

#### `units/plasma_tank/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/plasma_tank/plasma_tank.ini` | `ini` | 3.3 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/plasma_tank/plasma_tank.png` | `png` | 3.4 KB | 单位贴图 |
| `res://assets/units/plasma_tank/plasma_tank_dead.png` | `png` | 3.5 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/plasma_tank/turret.png` | `png` | 3.1 KB | 单位贴图 |

#### `units/resource_deposits/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/resource_deposits/creditsCrate.ini` | `ini` | 922 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/resource_deposits/creditsCrate.png` | `png` | 3.2 KB | 单位贴图 |
| `res://assets/units/resource_deposits/crystal.png` | `png` | 3.4 KB | 单位贴图 |
| `res://assets/units/resource_deposits/crystal_mid.ini` | `ini` | 923 B | 单位 / 建筑 / 模块属性定义 |

#### `units/scout/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/scout/base.png` | `png` | 3.1 KB | 单位贴图 |
| `res://assets/units/scout/base_dead.png` | `png` | 3.2 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/scout/scout.ini` | `ini` | 1.9 KB | 单位 / 建筑 / 模块属性定义 |

#### `units/shared/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/shared/area_guide.png` | `png` | 4.7 KB | 单位贴图 |
| `res://assets/units/shared/beam1.png` | `png` | 222 B | 单位贴图 |
| `res://assets/units/shared/beam1_end.png` | `png` | 637 B | 单位贴图 |
| `res://assets/units/shared/beam1_start.png` | `png` | 350 B | 单位贴图 |
| `res://assets/units/shared/beam2.png` | `png` | 358 B | 单位贴图 |
| `res://assets/units/shared/beam3.png` | `png` | 336 B | 单位贴图 |
| `res://assets/units/shared/blank.png` | `png` | 126 B | 单位贴图 |
| `res://assets/units/shared/cone_inverted_normal_128.png` | `png` | 11.0 KB | 单位贴图 |
| `res://assets/units/shared/debug_marker.png` | `png` | 124 B | 单位贴图 |
| `res://assets/units/shared/experimental_tank_turret.png` | `png` | 3.1 KB | 单位炮塔贴图 |
| `res://assets/units/shared/experimental_tank_turret2.png` | `png` | 3.4 KB | 单位贴图 |
| `res://assets/units/shared/experimental_tank_turret3.png` | `png` | 3.5 KB | 单位贴图 |
| `res://assets/units/shared/foot.png` | `png` | 188 B | 单位贴图 |
| `res://assets/units/shared/glow_green.png` | `png` | 3.8 KB | 单位贴图 |
| `res://assets/units/shared/glow_sharp.png` | `png` | 3.9 KB | 单位贴图 |
| `res://assets/units/shared/icon_attack_point.png` | `png` | 783 B | 图标贴图 |
| `res://assets/units/shared/icon_build.png` | `png` | 729 B | 图标贴图 |
| `res://assets/units/shared/icon_downgrade.png` | `png` | 5.0 KB | 图标贴图 |
| `res://assets/units/shared/icon_nuke_stockpile.png` | `png` | 3.4 KB | 图标贴图 |
| `res://assets/units/shared/icon_off.png` | `png` | 461 B | 图标贴图 |
| `res://assets/units/shared/icon_on.png` | `png` | 492 B | 图标贴图 |
| `res://assets/units/shared/icon_sell_top.png` | `png` | 4.6 KB | 图标贴图 |
| `res://assets/units/shared/icon_upgrade.png` | `png` | 5.1 KB | 图标贴图 |
| `res://assets/units/shared/icon_upgrade_top.png` | `png` | 4.7 KB | 图标贴图 |
| `res://assets/units/shared/large_turret.png` | `png` | 2.8 KB | 单位炮塔贴图 |
| `res://assets/units/shared/leg.png` | `png` | 182 B | 单位贴图 |
| `res://assets/units/shared/light_25.png` | `png` | 1.3 KB | 单位贴图 |
| `res://assets/units/shared/light_50.png` | `png` | 3.8 KB | 单位贴图 |
| `res://assets/units/shared/lighting_charge.png` | `png` | 3.0 KB | 单位贴图 |
| `res://assets/units/shared/lighting_charge2.png` | `png` | 3.1 KB | 单位贴图 |
| `res://assets/units/shared/lightning_shock.png` | `png` | 19.4 KB | 单位贴图 |
| `res://assets/units/shared/mammoth_tank_turret.png` | `png` | 3.0 KB | 单位炮塔贴图 |
| `res://assets/units/shared/mega_tank_turret.png` | `png` | 3.0 KB | 单位炮塔贴图 |
| `res://assets/units/shared/mega_tank_turret2.png` | `png` | 3.1 KB | 单位贴图 |
| `res://assets/units/shared/nano_turret.png` | `png` | 306 B | 单位炮塔贴图 |
| `res://assets/units/shared/no_icon.png` | `png` | 5.6 KB | 图标贴图 |
| `res://assets/units/shared/ripple.png` | `png` | 6.2 KB | 单位贴图 |
| `res://assets/units/shared/ripple_normal_128.png` | `png` | 21.4 KB | 单位贴图 |
| `res://assets/units/shared/shockwave_normal_128.png` | `png` | 15.3 KB | 单位贴图 |
| `res://assets/units/shared/small_laser_turret.png` | `png` | 346 B | 单位炮塔贴图 |
| `res://assets/units/shared/small_laser_turretT2.png` | `png` | 549 B | 单位贴图 |
| `res://assets/units/shared/spark.png` | `png` | 2.7 KB | 单位贴图 |
| `res://assets/units/shared/turret_artillery_large.png` | `png` | 3.4 KB | 单位贴图 |
| `res://assets/units/shared/turret_large_laser.png` | `png` | 3.3 KB | 单位贴图 |
| `res://assets/units/shared/turret_main.png` | `png` | 3.0 KB | 单位贴图 |
| `res://assets/units/shared/turret_missile.png` | `png` | 3.0 KB | 单位贴图 |
| `res://assets/units/shared/turret_small.png` | `png` | 346 B | 单位贴图 |
| `res://assets/units/shared/white_pixel.png` | `png` | 126 B | 单位贴图 |

#### `units/spy_drone/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/spy_drone/base.png` | `png` | 3.6 KB | 单位贴图 |
| `res://assets/units/spy_drone/base_dead.png` | `png` | 3.5 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/spy_drone/spy_drone.ini` | `ini` | 1.1 KB | 单位 / 建筑 / 模块属性定义 |

#### `units/tanks/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/tanks/artillery.ini` | `ini` | 1.6 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/tanks/artillery.png` | `png` | 1.4 KB | 单位贴图 |
| `res://assets/units/tanks/artillery_dead.png` | `png` | 1.2 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/tanks/heavy_artillery.ini` | `ini` | 1.9 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/tanks/heavy_artillery.png` | `png` | 1.6 KB | 单位贴图 |
| `res://assets/units/tanks/heavy_artillery_dead.png` | `png` | 1.5 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/tanks/heavy_artillery_turret.png` | `png` | 487 B | 单位炮塔贴图 |
| `res://assets/units/tanks/tank.ini` | `ini` | 1.3 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/tanks/tank.png` | `png` | 1.1 KB | 单位贴图 |
| `res://assets/units/tanks/tank_dead.png` | `png` | 591 B | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/tanks/tank_turret.png` | `png` | 510 B | 单位炮塔贴图 |

#### `units/test_tank/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/test_tank/tank.ini` | `ini` | 1.3 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/test_tank/tank.png` | `png` | 1.1 KB | 单位贴图 |
| `res://assets/units/test_tank/tank_dead.png` | `png` | 591 B | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/test_tank/tank_turret.png` | `png` | 510 B | 单位炮塔贴图 |

#### `units/turrets/`

| 路径 | 扩展名 | 大小 | 说明 |
|---|---|---:|---|
| `res://assets/units/turrets/anti_air_top.png` | `png` | 354 B | 单位贴图 |
| `res://assets/units/turrets/anti_air_top_flakgun.png` | `png` | 943 B | 单位贴图 |
| `res://assets/units/turrets/anti_air_top_l2.png` | `png` | 575 B | 单位贴图 |
| `res://assets/units/turrets/anti_air_top_l3.png` | `png` | 777 B | 单位贴图 |
| `res://assets/units/turrets/radar.png` | `png` | 252 B | 单位贴图 |
| `res://assets/units/turrets/turret_antiair.ini` | `ini` | 2.4 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/turrets/turret_antiair_flakgun.ini` | `ini` | 2.1 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/turrets/turret_antiair_t2.ini` | `ini` | 2.4 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/turrets/turret_antiair_t3.ini` | `ini` | 2.1 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/turrets/turret_base.png` | `png` | 981 B | 单位贴图 |
| `res://assets/units/turrets/turret_base2.png` | `png` | 1.3 KB | 单位贴图 |
| `res://assets/units/turrets/turret_base2B.png` | `png` | 1.4 KB | 单位贴图 |
| `res://assets/units/turrets/turret_base_dead.png` | `png` | 1.1 KB | 单位残骸 / 死亡状态贴图 |
| `res://assets/units/turrets/turret_common_land.ini` | `ini` | 1014 B | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/turrets/turret_t1.ini` | `ini` | 2.3 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/turrets/turret_t1_artillery.ini` | `ini` | 1.7 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/turrets/turret_t1_lightning.ini` | `ini` | 2.8 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/turrets/turret_t2_artillery.ini` | `ini` | 1.5 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/turrets/turret_t2_flame.ini` | `ini` | 2.1 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/turrets/turret_t2_gun.ini` | `ini` | 1.4 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/turrets/turret_t2_lightning.ini` | `ini` | 2.4 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/turrets/turret_t3_gun.ini` | `ini` | 1.4 KB | 单位 / 建筑 / 模块属性定义 |
| `res://assets/units/turrets/turret_top.png` | `png` | 502 B | 单位贴图 |
| `res://assets/units/turrets/turret_top_artillery.png` | `png` | 669 B | 单位贴图 |
| `res://assets/units/turrets/turret_top_artillery_l2.png` | `png` | 745 B | 单位贴图 |
| `res://assets/units/turrets/turret_top_flame.png` | `png` | 701 B | 单位贴图 |
| `res://assets/units/turrets/turret_top_l2.png` | `png` | 569 B | 单位贴图 |
| `res://assets/units/turrets/turret_top_l3.png` | `png` | 688 B | 单位贴图 |
| `res://assets/units/turrets/turret_top_lightning.png` | `png` | 721 B | 单位贴图 |
| `res://assets/units/turrets/turret_top_lightning_l2.png` | `png` | 709 B | 单位贴图 |

## 特殊文件说明

以下 6 个文件没有扩展名，是素材自带的占位 / 迁移标记：

| 路径 | 大小 | 内容 / 含义 |
|---|---:|---|
| `res://assets/maps/skirmish/[p2]Fire Bridge (2p) [by uber]_demo` | 0 B | （空文件，占位标记） |
| `res://assets/maps/skirmish/[p3]King of the Middle (3p)_demo` | 0 B | （空文件，占位标记） |
| `res://assets/maps/skirmish/[p4]Lava Maze (4p)_demo` | 0 B | （空文件，占位标记） |
| `res://assets/maps/skirmish/[p4]Magma Island (4p)_demo` | 0 B | （空文件，占位标记） |
| `res://assets/maps/skirmish/[p8]Crossing Large (8p)_moved` | 46 B | 迁移标记，指向 `maps/skirmish/[z;p10]Crossing Large (10p).tmx` |
| `res://assets/maps/skirmish/[p8]Two Sides Remake (8p)_moved` | 48 B | 迁移标记，指向 `maps/skirmish/[z;p10]Two Sides Remake (10p).tmx` |

## Godot 导入文件说明（`.import`）

扫描到 **523** 个 `.import` 文件，全部由 Godot 自动生成，与源素材一一对应：

- 命名规则：`<源文件完整文件名>.import`，例如 `tank.png.import`。
- 分布：`513` 个 `.png.import` + `9` 个 `.ogg.import` + `1` 个 `.fnt.import` = `523`。
- **代码中永远不要写 `.import` 路径**；直接引用源文件即可。
- 这些文件用于保存导入配置（如纹理过滤、循环音频等），不要手动删除或重命名。

## 素材目录约定（速查）

- `units/<单位名>/`：单位定义与贴图，核心配对为 `<单位名>.ini` + `<单位名>.png`；附加 `_dead.png` 残骸、`_turret.png` 炮塔、以及 `_1/_2/...` 动画帧。
- `units/shared/`：多个单位共用的贴图 / 定义，共 48 个文件，引用前先在 `units/<单位名>/` 内确认是否有同名覆盖。
- `tilesets/bitmaps/`：地形图块 PNG（每格 20×20）；`scripts/terrain_renderer.gd` 从这里取纯图块渲染 `MapData`，**不读取 `.tsx`**。
- `tilesets/terrain/`、`tilesets/ridges/`：原项目的图块配置与过渡图，按当前使用规则不参与运行时。
- `maps/normal/`：战役关卡；`maps/skirmish/`：遭遇战地图；`maps/challenge/`、`maps/survival/`、`maps/testing/` 同理。
- `gui/`：RML/RCSS 界面布局与样式，以及少量按钮、面板、`Arial.fnt` 字体。
- `translations/`：`Strings.properties` 为默认英文，`Strings_<locale>.properties` 为各语言翻译。
- `shaders/`：GLSL 着色器，成对使用 `.vert` + `.frag`（`plain.vert` + `plain.frag` 等）。
- `builtin_mods/`：内置模组 `mega_builders`；`builtin_mods_enabled/` 仅有一个默认启用说明文本。
