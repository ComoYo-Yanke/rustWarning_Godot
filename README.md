# rustDemo — Godot 4 RTS 原型

一个使用 **Godot 4.5 + GDScript** 编写的即时战略（RTS）学习型原型。

项目用于练习 RTS 的核心系统：数据驱动地图、寻路、框选、战斗、建造、生产队列、
经济、HUD、小地图、MOD 包管理、设置界面，以及具有独立经济、建造、生产和进攻波次的敌方 AI。

> 本项目仅用于个人学习、技术研究与交流讨论，**不用于任何商业用途**。
> 游戏素材的版权归原作者所有，详见下方[素材声明](#素材声明重要)。

## 功能

- **数据驱动地图**：逐格地形数据 + `TileMapLayer` 渲染，支持深水、浅水、沙滩、
  草地、泥土、石地、悬崖、岩浆、雪地、冰面等地形及其通行/速度差异。
- **RTS 操作**：单击选中、拖拽框选、双击选中视口内同类单位、右键移动/攻击。
- **寻路与碰撞**：`AStarGrid2D` 寻路、地形权重、单位软避让、圆形碰撞与质量推挤。
- **战斗系统**：炮塔、射程、射速、预热、后坐力、子弹与范围伤害。
- **建造系统**：建造者走到目标附近发射光束施工，建筑淡入、进度条、可中断续建。
- **经济系统**：初始 500 资金；基地每秒 +1，资源收集器每秒 +3；资金显示每秒总收入。
- **生产系统**：基地生产建造者，兵工厂可同时生产坦克与等离子坦克；支持生产队列、多建筑同时下单。
- **多选协同**：多个建造者可共同建造/修理，多个同类生产建筑可同时生产。
- **多选编队面板**：显示各类型单位的预览图与数量（如坦克 ×5、等离子坦克 ×4），点击预览即可切换为只选中该类型。
- **状态条**：单位下方可同时叠加生命、护盾/能量、建造/生产进度和装弹条；射击间隔大于 3 秒时显示装弹条。
- **集结点**：生产建筑可设置集结点，产出的单位自动前往；选中建筑时显示连线。多单位移动时，绿色指示线统一指向玩家点击的目标点。
- **MOD 系统**：主菜单可扫描游戏安装目录的 `mods` 文件夹（开发时为项目 `mods/`）和 `.zip` 包，启用/关闭/刷新，核心包必需。
- **设置界面**：主音量、全屏、垂直同步，自动保存到 `user://settings.cfg`。
- **HUD**：资金、状态提示、右侧小地图、选中单位属性、编队类型预览与操作按钮。
- **敌方 AI**：拥有独立经济，自动生产建造者/坦克、修建资源收集器与兵工厂；新单位在集结点囤积，兵力足够后成波进攻玩家基地，同时会回防靠近其基地的玩家单位。

## 运行

1. 安装 [Godot 4.5](https://godotengine.org/)（标准版即可，项目逻辑全部为 GDScript）。
2. 用 Godot 打开本目录下的 `project.godot`。
3. 按 `F5` 运行，主场景为 `MainMenu.tscn`。

`addons/breakpoint_mcp/` 是开发期使用的第三方编辑器调试插件，不影响正常游玩。

## 操作

| 操作 | 说明 |
| --- | --- |
| 左键单击 | 选中单个单位/建筑 |
| 左键拖拽 | 框选单位 |
| 双击单位 | 选中当前视口内所有同类型己方单位 |
| 右键地面 | 选中单位移动；选中的生产建筑则设置集结点 |
| 右键敌方单位/建筑 | 攻击 |
| 右键受损己方建筑 | 选中建造者时进行修理 |
| 右键未完成建筑 | 选中建造者时继续建造 |
| 建造模式下拖拽左键 | 连续安排多个预建造位置 |
| 建造模式 + `Shift` | 放置后保持建造模式，继续放置 |
| 生产按钮 + `Shift` | 一次最多加入 5 个生产队列（受资金限制） |
| 鼠标滚轮 | 缩放镜头 |
| 右键拖拽 | 平移镜头 |
| 小地图点击/拖拽 | 移动镜头 |
| 多选时点击右侧编队预览 | 只选中该类型单位 |
| `Esc` | 取消建造；否则返回大厅 |

建造流程：选中建造者 → 点击右侧操作按钮 → 在可建造位置左键放置。放置模式下拖拽可连续安排多个预建造，按住 `Shift` 放置后不会退出模式；预建造会进入建造者队列并依次建造。**预建造放置时不扣资源**，建造者抵达工地并真正开工时才扣除该建筑的全部资源造价；资源不足时建造者会在工地等待。可放置位置显示绿色预览，不可放置显示红色。
生产流程：选中已建成的生产建筑 → 点击右侧生产按钮；按住 `Shift` 点击一次最多加入 5 个（受资金限制）。按钮右上角显示当前待生产数量。
资金不足时，建造/生产按钮会变灰且不可点击。

## 项目结构

```text
.
├── MainMenu.tscn / Lobby.tscn / Settings.tscn / GameMap.tscn
├── ModsPanel.tscn                              # MOD 管理弹窗
├── HUD.tscn / ActionTile.tscn                  # 游戏内 UI 与操作按钮
├── SelectionTypeTile.tscn                      # 多选编队类型预览
├── Unit.tscn                                   # 所有单位/建筑共用的唯一通用模板
├── Bullet.tscn                                 # 通用抛射体模板
├── mods/
│   ├── core/                                   # 必需核心 MOD
│   │   ├── mod.ini
│   │   ├── units/                              # 每个单位/建筑一个 INI
│   │   │   ├── builder.ini / tank.ini / plasma_tank.ini
│   │   │   └── commandCenter.ini / extractor.ini / landFactory.ini
│   │   └── resources/                          # 资源系统 INI
│   │       └── credits.ini
│   ├── test_units/                             # 可选示例 MOD
│   │   ├── mod.ini
│   │   └── units/test_tank.ini
│   └── 未定计划1.0alpha/                        # 根目录参考 MOD 的示例包（默认关闭）
├── scripts/                                    # GDScript 源码
│   ├── game_map.gd                             # 主场景逻辑
│   ├── unit.gd                                 # 单位/建筑状态机与运行时构建
│   ├── unit_database.gd                        # 扫描 INI、创建运行时节点
│   ├── mod_manager.gd                          # MOD 包发现、启用、zip 解压
│   ├── settings_manager.gd                     # 设置持久化与生效
│   ├── enemy_commander.gd                      # 敌方战略 AI
│   ├── hud.gd / action_tile.gd / mods_panel.gd / settings_menu.gd
│   ├── map_data.gd / pathfinder.gd             # 地图与寻路
│   └── ...
├── assets/                                     # 图片、音效、字体等素材
├── tools/generate_mods_md.py                   # MODS.md 生成脚本
├── ASSETS.md                                   # 素材清单与路径
└── MODS.md                                     # 单位代码表与 INI 字段映射
```

## 数据驱动

每个单位/建筑都是 `mods/core/units/` 下的一个独立 INI，包含基础属性、图像、碰撞半径、
移动、标签、建造/生产关系、炮塔和抛射体等数据。所有单位与建筑共用唯一的通用场景
[Unit.tscn](Unit.tscn)（根节点 + `unit.gd`，不预置任何单位数据/贴图）；`UnitDB` 扫描 INI，
`unit.gd` 在运行时生成 Sprite、炮塔、炮口、碰撞体和建造光束。新增单位只需要新增 INI，
不需要新增 `.tscn` 场景。

- 核心单位 ID 与原版保持一致（`commandCenter` 基地、`extractor` 资源收集器、`landFactory` 兵工厂、`builder` 建造者、`tank` 坦克），
  因此 MOD 的 `overrideAndReplace: commandCenter` 等可以直接替换原版基地/单位。
- `[action_NAME]` 行为：解析 `convertTo`、`text`/`text_zh`、`displayType`、`price`、`buildSpeed`、`isLocked`、`addResources` 等字段；
  可转换/升级的行为会显示为右侧操作按钮，执行时扣除多资源价格并按 `buildSpeed` 计时，期间显示紫色进度条与“升级中/转换中”状态，完成后原地转换为目标单位（保留阵营、控制、位置、生命/护盾/能量比例与选中状态，并结算 `addResources`）。
- 生产建筑若没有 `producesUnit`，会从 `[canBuild_*]` 列表推导可生产单位（兼容原版工厂/基地写法）。
- 选中单个单位时，右侧面板列出全部属性与当前值：阵营、状态、当前/最大生命、护盾、能量、护甲、攻击、射程、攻击间隔、装填、速度、加速度、减速度、转向、质量、碰撞半径/占地、当前进度、生产队列/可生产/生产间隔、资源产出、可建造/建造与修理参数、标签、别名、ID（含覆盖来源）与价格。

`producesUnit` 支持逗号列表，例如 [landFactory.ini](mods/core/units/landFactory.ini) 写
`producesUnit: tank,plasma_tank`，同一座兵工厂就会显示两个生产按钮。

资源名称、显示颜色、是否隐藏等由 `mods/core/resources/*.ini` 配置，例如资金：
`mods/core/resources/credits.ini`。

仓库内还包含可选的 `mods/test_units` 示例 MOD，开局会在玩家基地附近生成一台
“INI测试坦克”（999 生命、220 速度、500 射程、50 伤害、护盾与装甲），用于快速确认
MOD/INI 数据确实被加载。可以在主菜单的 MOD 管理中关闭它；关闭后测试坦克不再出现。

`MODS.md` 是从 Excel 代码表与 `mods/` 下 INI 生成的参考文档；修改单位前应先查阅它。

> 导出游戏时，请把 `mods/` 文件夹放在可执行文件旁边（非资源文件过滤器中包含 `mods/**/*.ini`
> 与 MOD 素材），否则导出版本无法扫描单位 INI。

## MOD 系统

- 主菜单点击 **MOD 管理** 打开面板，显示每个 MOD 的名称、作者、说明、来源和定义数量。
- MOD 包放在**游戏安装目录的 `mods/` 文件夹**：开发/编辑器运行时就是项目根目录的 `mods/`；导出后是
  可执行文件同级的 `mods/`。不再读取 C 盘 AppData 下的 `user://mods`。
- 支持 `mods/<名称>/` 文件夹和 `mods/<名称>.zip` 压缩包；`mods/core` 是必需核心包。
- 面板里的“打开文件夹”会打开该 MOD 目录；放入新包后点击“刷新”即可识别。
- `.zip` 包会解压到 `mods/.cache/<包名>/`，其中的相对路径素材同样可用。
- 启用状态保存在 `user://mods.cfg`；勾选/取消会立即重新加载单位定义。
- 包内可选 `mod.ini`（或 `mod-info.txt`）提供 `name` / `title` / `author` / `description` / `default_enabled` 信息。
- [mods/未定计划1.0alpha](mods/未定计划1.0alpha) 是根目录参考 MOD 的示例包，默认关闭；可在面板中启用测试。
  启用后其中 `overrideAndReplace: commandCenter` / `builder` 会把核心基地替换为“基地T1”（`BBT1`）、建造者替换为“猛士”工程车（`builderM`），并可使用 `[action_2] convertTo: BBT2` 升级基地。

### INI 兼容增强

- `[core] copyFrom` 文件继承、`[turret_N]` / `[projectile_N]` 的 `copyFrom` 节继承
- `[core] overrideAndReplace`：用新单位覆盖已有单位/建筑 ID（可逗号分隔多个），地图初始单位、生产与建造列表都会使用覆盖后的定义；`NONE` 表示不覆盖
- `dont_load` 跳过模板/测试单位
- `price: 500,population=5,...` 资源价格列表（本项目取 credits）
- `generation_resources: 200,population=...` 与 `[global_resource_NAME]` 资源段
- `SHARED:` 共享素材路径
- `[canBuild_NAME]` 建造列表自动解析
- 原版 `moveSpeed` / `moveAccelerationSpeed` / `moveDecelerationSpeed` / `maxTurnSpeed` 换算
- 原版 `displayText_zh` / `displayDescription_zh` 中文本地化字段
- **多资源系统**：`price` / `generation_resources` 支持任意 `资源=数量` 列表；玩家账本、建造与生产扣款、资源收入都按全部资源结算；HUD 左上角会显示额外的全局资源（名称/颜色/数值/每秒收入，遵循 `hidden` 与 `displayWhenZero`）
- **资源定义**：`[global_resource]`、`[global_resource_NAME]` 与 `.template` 中的资源段都会被读取，同名资源按 `priority` 取高优先级
- **能量/弹药**：`energyMax`、`energyRegen`、`energyStartingPercentage`、`energyNeedsToRechargeToFull`、炮塔 `energyUsage` / `resourceUsage`；能量不足时不会开火，单位下方会显示能量条
- **建筑不可推动**：单位碰撞只会推动非建筑单位，建筑位置固定

### 地形与移动

- 普通陆军严格不能通过所有水域（深水、水域、浅水）、岩浆和悬崖；桥梁仍可通行。
- 冰面、雪地、沙滩、泥土、石地、草地之间没有速度差异，统一为 1.0。

## 设置

- 主菜单点击 **设置**：主音量、全屏、垂直同步。
- 设置自动保存到 `user://settings.cfg`，下次启动时恢复。
- MOD 管理与设置都可以在开始界面直接进入，不需要先开始游戏。

重新生成：

```bash
pip install openpyxl
python tools/generate_mods_md.py
```

## 素材声明（重要）

本项目 `assets/` 目录下的图片、音效、字体等游戏素材，其版权归原游戏及其模组作者所有。
根目录的 `代码表1.15超强版(兼容)0830.xlsx` 同样来自第三方，仅作为学习研究的数据参考。
引入这些素材的**唯一目的**是：

- 个人学习 Godot 与 RTS 游戏开发；
- 进行技术研究与实现讨论（地图、寻路、战斗、经济、UI 等）；
- 验证代码在真实美术资源下的表现。

本项目**不将这些素材用于商业用途**，也**不对素材主张任何权利**。
仓库中的 MIT 许可证仅覆盖本项目自行编写的源代码、脚本与文档，**不覆盖 `assets/` 下的素材**。

如果你是某份素材的权利人，且不希望它出现在本仓库中，请通过 Issue 联系，
我会在确认后尽快删除相关文件。

## 第三方组件

- **Breakpoint MCP** Godot 编辑器插件：MIT License，
  版权归 James Livingston 及 breakpoint-mcp contributors 所有，见
  `addons/breakpoint_mcp/LICENSE` 与 `addons/breakpoint_mcp/README.md`。

## License

本项目源代码采用 [MIT License](LICENSE)。
