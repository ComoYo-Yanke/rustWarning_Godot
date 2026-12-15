# rustDemo — Godot 4 RTS 原型

[English](README.md) | **简体中文**

一个使用 **Godot 4.5** 与 **GDScript** 开发的、面向学习的即时战略（RTS）原型项目。
项目重点实现了数据驱动单位、MOD 支持、寻路、战斗、建造、生产队列、资源经济、HUD 以及
具有一定策略性的敌方 AI。

> 本项目仅供个人学习、技术研究与交流使用，**不得用于任何商业用途**。
> 第三方游戏素材的版权归原作者所有，详见[素材与法律声明](#素材与法律声明)。

## 功能特性

- **数据驱动的 64×36 地图**：逐格地形数据配合 `TileMapLayer` 渲染，包含深水、水域、浅水、
  沙地、草地、泥地、石地、悬崖、岩浆、雪地和冰面等地形。
- **严格的地面移动规则**：普通陆军无法进入任何水域、岩浆或悬崖格，石桥可以通行；
  所有可行走地形没有速度差异（速度均为 1.0）。
- **RTS 操作**：单击/框选、双击选择视野内同类型单位、右键移动/攻击、多选类型预览切换、
  编队移动共享一个目标指示点。
- **寻路与碰撞**：基于 `AStarGrid2D`，建筑作为硬障碍，单位间有软避让、占格感知路径平滑、
  追击重新寻路、卡死恢复以及按质量推动；建筑为静态物体，不会被单位推动。
- **战斗系统**：炮塔、射程、射击间隔、预热、后坐力、独立抛射体（到达目标点才爆炸）、
  直接/范围伤害、护甲、护盾以及射击消耗能量/资源。
- **建造系统**：支持单击、拖动连放与 `Shift` 排队预建造；只有建造者真正开始施工时才扣除
  资源。多个建造者可以协作、修复受损建筑，并显示整洁的绿色建造光束。
- **生产系统**：生产队列、`Shift` 最多排队 5 次、多个建筑可同时下达订单、支持
  `producesUnit` 列表与 `[canBuild_*]` 推导生产项，以及集结点。
- **经济系统**：多资源账本（信用点与自定义全局资源）、多资源成本与产出、HUD 资源收入显示、
  每秒总收入统计。
- **敌方 AI**：独立经济，会建造采集器/陆军工厂，生产并囤积单位，分波次进攻，回防基地，
  并尝试重建被摧毁的建筑。
- **INI 与 MOD 体系**：每个单位/建筑就是一个独立的 INI 文件，所有单位共用唯一的通用场景
  `Unit.tscn`。MOD 包可以是文件夹或 `.zip` 压缩包，可在游戏内启用/禁用/刷新。
- **设置系统**：主音量、全屏与垂直同步，保存至 `user://settings.cfg`。
- **详细 HUD**：完整属性与当前数值列表、小地图、行为按钮以及多选类型预览。

## 运行要求与启动

1. 安装 **Godot 4.5**（标准版即可，全部游戏逻辑均使用 GDScript）。
2. 将美术与音效素材放入 `assets/` 目录（因版权原因，该目录未包含在本仓库中，详见
   [素材与法律声明](#素材与法律声明)）。
3. 使用 Godot 打开 `project.godot`。
4. 按 `F5` 运行，主场景为 `MainMenu.tscn`。

可选参考 MOD `未定计划1.0alpha` 同样未纳入版本控制。你可以将其复制到 `mods/` 目录，
并在游戏内的 **MOD** 面板中启用。

## 操作说明

| 输入 | 行为 |
| --- | --- |
| 鼠标左键单击 | 选择单位/建筑 |
| 鼠标左键拖动 | 框选；若框内同时包含建筑与可移动单位，则只选择单位 |
| 双击单位 | 选择当前视野内所有同类型己方单位 |
| 右键点击地面 | 移动选中的单位；选中生产建筑时设置集结点 |
| 右键点击敌方 | 攻击 |
| 右键点击受损友方建筑 | 让选中的建造者修复 |
| 右键点击未完工建筑 | 让选中的建造者继续建造 |
| 放置时拖动 | 连续放置多个预建造位置 |
| 放置时按住 `Shift` | 放置后保持建造放置模式 |
| 生产按钮按住 `Shift` | 最多排队 5 次（受资源限制） |
| 多选时点击类型预览 | 将选择缩小到该单位类型 |
| 鼠标滚轮 | 缩放镜头 |
| 右键拖动 | 平移镜头 |
| 点击/拖动小地图 | 移动镜头 |
| `Esc` | 取消当前放置；否则返回大厅 |

## 项目结构

```text
.
├── MainMenu.tscn / Lobby.tscn / Settings.tscn / GameMap.tscn
├── ModsPanel.tscn                              # 游戏内 MOD 管理器
├── HUD.tscn / ActionTile.tscn / SelectionTypeTile.tscn
├── Unit.tscn                                   # 所有单位/建筑唯一的通用模板
├── Bullet.tscn                                 # 抛射体模板
├── mods/
│   ├── core/                                   # 必需的核心 MOD
│   │   ├── mod.ini
│   │   ├── units/                              # 每个单位/建筑一个 INI
│   │   └── resources/credits.ini               # 资源定义
│   └── test_units/                             # 可选示例 MOD
├── scripts/                                    # GDScript 源码
│   ├── game_map.gd / unit.gd / unit_database.gd
│   ├── mod_manager.gd / settings_manager.gd
│   ├── enemy_commander.gd / enemy_ai.gd
│   ├── hud.gd / action_tile.gd / selection_type_tile.gd
│   ├── mods_panel.gd / settings_menu.gd
│   ├── map_data.gd / pathfinder.gd / terrain_*.gd
│   └── ...
├── tools/generate_mods_md.py                   # 生成 MODS.md 的脚本
├── ASSETS.md                                   # 素材清单与允许使用的路径
├── MODS.md                                     # INI 字段参考与代码表
└── LICENSE
```

## 数据驱动单位与 INI 体系

每个单位与建筑均由一个独立的 INI 文件定义，所有单位共用唯一的通用场景 `Unit.tscn`
（仅包含 `CharacterBody2D` 与 `unit.gd`）。贴图、炮塔、炮口、碰撞体、建造光束与抛射体
表现均在运行时根据 INI 创建。添加新单位只需要新增一个 INI 文件。

核心单位 ID 与参考游戏保持一致（`commandCenter`、`extractor`、`landFactory`、`builder`、
`tank`），并包含 `plasma_tank` 等自定义单位。

支持的 INI 特性包括：

- `[core]`：显示名称/描述（支持 `_zh` 变体）、多资源价格列表、生命值、质量、护甲、护盾、
  能量、恢复速度、占地、标签、别名、建造/生产字段、`isLocked`、`isUnselectable`、
  `showOnMinimap`、`builtBy` 等。
- `[graphics]`：图片、缩放、帧数、炮塔/顶部贴图、炮口偏移、移动动画、建造光束与血条偏移；
  支持 `SHARED:` 素材前缀。
- `[movement]`：速度、加速度、减速度、转向速度、停止距离。
- `[attack]` / `[turret_1]` / `[projectile_1]`：伤害、射程、射击间隔、预热、后坐力、
  每次射击消耗的能量/资源、弹速、存活时间、直接/范围伤害、追踪与视觉表现。
- `[action_NAME]`：升级/转换行为（`convertTo`、`text`、`text_zh`、`price`、`buildSpeed`、
  `isLocked`、`addResources` 等）。转换行为会显示为 HUD 按钮，耗时执行并显示进度条，
  完成后在原地替换为单位/建筑，同时保留阵营、位置、生命/护盾/能量比例与选中状态。
- `overrideAndReplace`：加载时替换已有单位/建筑 ID（例如 MOD 的基地替换 `commandCenter`）。
  后加载且已启用的 MOD 会覆盖先加载的 MOD，核心 MOD 始终最先加载。
- `copyFrom`：支持 `[core]` 中的文件级继承以及 `[turret_N]` / `[projectile_N]` 的节级继承；
  `dont_load` 可跳过模板文件。
- `generation_resources` 与 `price`：任意 `resource=amount` 资源列表；纯数字默认视为信用点。
- `[global_resource]` / `[global_resource_NAME]`：资源定义，包括名称、简称、颜色、可见性、
  取整方式与优先级冲突处理。
- `[canBuild_*]` 列表：未配置 `producesUnit` 时，用于推导建造者的可建造项以及工厂/基地的
  可生产项。

完整字段参考、当前单位表与原始 INI 内容请查阅 [MODS.md](MODS.md)。
修改 Excel 代码表或 MOD 后可重新生成：

```bash
pip install openpyxl
python tools/generate_mods_md.py
```

生成脚本需要项目根目录存在 `代码表1.15超强版(兼容)0830.xlsx`（该文件不纳入 git）。

## MOD 包

MOD 包可以是游戏 `mods/` 目录下的文件夹或 `.zip` 压缩包：

- 在编辑器/项目中运行：`<项目目录>/mods/`
- 导出的游戏：`<rustDemo.exe 所在目录>/mods/`

包结构示例：

```text
mods/<package_name>/
├── mod.ini              # 可选清单（[mod] name/author/description/default_enabled）
├── units/*.ini          # 任意数量的单位/建筑定义
├── resources/*.ini      # 资源定义
└── assets...            # 可选的 MOD 本地图片/音频
```

- `.zip` 包会被解压到 `mods/.cache/<package>/`。
- `mods/core` 为必需核心 MOD，不可禁用。
- 在主菜单点击 **MOD** 可查看、启用/禁用、打开 mods 文件夹或刷新包列表。
- 启用状态保存在 `user://mods.cfg`，修改后会立即重新加载 `UnitDB`。
- `mod.ini` 与 `mod-info.txt` 均可作为清单文件识别。

## 导出

项目包含 Windows Desktop 导出预设（`export_presets.cfg` 不纳入 git）。示例命令：

```bash
godot --headless --path . --export-release "Windows Desktop" build/rustDemo/rustDemo.exe
```

然后将 `mods/` 文件夹复制到 `rustDemo.exe` 同级目录。导出的游戏会从可执行文件旁的
`mods/` 目录加载模组（`rustDemo.pck` 必须与 exe 放在同一目录）。

## 素材与法律声明

- `assets/` 下的文件（图片、音频、字体）来自原游戏及其 MOD 作者，版权归各自权利人所有。
- `代码表1.15超强版(兼容)0830.xlsx` 与参考 MOD `未定计划1.0alpha` 同样属于第三方内容。
- 上述素材**仅用于个人学习、技术研究与交流**，不得用于任何商业用途，本项目不对其主张任何权利。
- `assets/`、`未定计划1.0alpha/` 与 Excel 代码表已通过 `.gitignore` 排除在本仓库之外。
  如需从源码运行项目，请自行提供合法获取的素材副本。
- 本仓库的 MIT 许可证**仅覆盖源代码、脚本与文档**，不覆盖第三方素材与数据表。
- 如您是相关权利人并希望移除任何内容，请提交 issue，我们会尽快处理。

## 许可证

本项目源代码采用 [MIT License](LICENSE) 授权。
