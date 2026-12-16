# MODS.md — 单位 / 建筑 INI 数据与代码表

> 本文档由 `tools/generate_mods_md.py` 根据原始 Excel 代码表与 `mods/` 下的 INI 生成。
> 以后新增或修改单位时，先查本文档，再改对应的单位 INI。

## 数据来源

- 原始代码表：`代码表1.15超强版(兼容)0830.xlsx`
- 单位目录：`mods/**/units/*.ini`，每个单位/建筑一个独立 INI
- 资源目录：`mods/**/resources/*.ini`，每个资源一个独立 INI
- 数据加载器：[scripts/unit_database.gd](scripts/unit_database.gd)
- 单位逻辑：[scripts/unit.gd](scripts/unit.gd)

所有单位/建筑共用唯一的通用 `Unit.tscn` 模板（根节点 + `unit.gd`）。`UnitDB` 扫描所有单位 INI，
运行时创建 `CharacterBody2D`，`unit.gd` 再按 INI 生成 Sprite、炮塔、炮口、
碰撞体、建造光束和抛射体。INI 同时描述基础属性、移动、图像、攻击、
炮塔、抛射体、生产与建造关系。

修改 INI 后，重新运行 `python tools/generate_mods_md.py` 即可刷新本文档。

## MOD 包结构

- 一个 MOD 包可以是 `mods/<名称>/` 文件夹，也可以是 `mods/<名称>.zip` 压缩包。
- 包内可以任意嵌套单位/资源 INI 和素材；`UnitDB` 会递归扫描。
- 可选 `mod.ini` 提供显示信息：

```ini
[mod]
name: 我的 MOD
author: 作者
description: 说明文字
default_enabled: true
```

- `mods/core` 是必需的核心包，不能关闭；其他包在主菜单的 MOD 管理中开关。
- MOD 包放在**游戏安装目录的 `mods` 文件夹**（开发时为项目根目录的 `mods/`；导出后为可执行文件旁的 `mods/`），主菜单的 MOD 管理可直接打开该目录。
- `.zip` 包会解压到 `mods/.cache/<包名>/`，随后按普通文件夹扫描。
- 本文档会列出 `mods/` 下所有包的 INI（包括当前未启用的包）；实际运行时只加载已启用的包。
- `mods/未定计划1.0alpha` 是根目录参考 MOD 的示例包，默认关闭，可用于测试原版风格 INI 的兼容性。
- UNITDB 额外兼容：`[core] copyFrom`（文件继承）、`[turret_N]/[projectile_N] copyFrom`（节继承）、`overrideAndReplace`（覆盖已有单位/建筑 ID）、`dont_load`、`price` 资源列表（取 credits）、`generation_resources`、`[global_resource_NAME]`、`SHARED:` 素材前缀、`[canBuild_NAME]` 建造列表，以及原版 `moveSpeed` 等移动字段换算。

## 本项目支持的 INI 字段

> 格式与 mods 中的 INI 一致：`[section]` + `key: value`（也兼容 `key=value`）。
> 布尔值可写 `true/false` 或 `1/0`；颜色写 `#RRGGBB` 或 `#RRGGBBAA`；
> 字符串无需加引号，`#` 开头的整行是注释。

### [core] 基础属性

| 字段 | 类型 | 说明 |
|---|---|---|
| `name` | string | 单位 ID，也是文件名之外的唯一标识 |
| `displayName` / `displayText` | string | 界面显示名称 |
| `displayDescription` | string | 单位说明，显示在 HUD 属性面板 |
| `aliases` | string(s) | 别名列表，逗号分隔 |
| `price` | int / resources | 造价；也支持 `credits=500,population=5,materials=3` 多资源价格列表（裸数字默认为 credits） |
| `maxHp` | float | 最大生命值 |
| `mass` | float | 质量，用于单位推挤 |
| `armour` / `armourMinDamageToKeep` | float | 装甲减伤与最低伤害 |
| `maxShield` / `shieldRegen` | float | 护盾上限与每秒恢复 |
| `startShieldAtZero` | bool | 护盾是否从 0 开始 |
| `selfRegenRate` / `regenRate` | float | 每秒生命恢复 |
| `energyMax` / `energyRegen` | float | 单位能量上限与恢复（原版按帧，载入时换算为每秒） |
| `energyRegenWhenRecharging` | float | 能量耗尽后的恢复速度（按帧换算） |
| `energyStartingPercentage` | float | 初始能量比例，默认 1.0 |
| `energyNeedsToRechargeToFull` | bool | 能量耗尽后必须充满才能再次开火 |
| `energyDisplayName` | string | 能量在 UI 中的名称 |
| `showOnMinimap` | bool | 是否显示在小地图 |
| `isUnselectable` | bool | 是否不能被玩家选中 |
| `isLocked` | bool | 是否禁止建造/生产 |
| `isBuilding` | bool | 是否建筑；建筑不移动 |
| `isBuilder` | bool | 是否建造者 |
| `canAttack` | bool | 是否可攻击 |
| `canBuild` | string(s) | 可建造的建筑 ID，逗号分隔 |
| `overrideAndReplace` | string(s) | 用此单位覆盖一个或多个已有单位/建筑 ID（逗号分隔）；地图、生产与建造列表按原 ID 解析到新定义；`NONE` 表示不覆盖 |
| `builtBy` | string(s) | 允许建造此单位的单位 ID（数据说明用） |
| `buildRange` | float | 建造距离 |
| `buildRate` | float | 建造者每秒推进的建造进度 |
| `buildContactRange` | float | 建造者靠近建筑多少像素开始施工 |
| `repairRate` | float | 建造者每秒修复的建筑生命值 |
| `canProduction` | bool | 是否生产单位 |
| `producesUnit` | string(s) | 生产单位 ID，逗号分隔；一个建筑可提供多个生产按钮 |
| `productionCost` | int | 生产扣款 |
| `productionInterval` | float | 生产间隔，单位秒 |
| `canGenerateCredits` | bool | 是否产资金 |
| `generation_credits` | int | 每个周期的资金 |
| `generation_delay` | float | 周期，单位秒 |
| `generation_resources` | resources | `credits=3, materials=0.2` 形式的周期资源产出；裸数字默认为 credits；负数为消耗；没有 `generation_delay` 时按原版默认 40 帧（约 0.667 秒）结算 |
| `generation_active` | logic | 资源产出生效条件，例如 `if not self.hp(lessThan=100)` |
| `borrowResourcesWhileAlive` | resources | 单位存活期间向全局资源池借用：创建时扣除数值、销毁时归还；负数表示提供资源（如 `plant=-5` 提供 5 个飞机空位，`plant=1` 占用 1 个） |
| `borrowResourcesWhileBuilt` | resources | 建筑建成期间借用/占用全局资源，建筑未完工或销毁时归还 |
| `footprint` | int 或 4 个 int | **实际碰撞箱**（与单位碰撞、阻挡寻路），相对建筑锚点格的 `左,上,右,下` 格偏移；单个整数表示居中方形；右<左或下<上视为空（不阻挡单位） |
| `constructionFootprint` | 4 个 int | **占用空间**（影响其他建筑的放置与地形校验，单位可以通过）；缺省沿用 `footprint` |
| `displayFootprint` | 4 个 int | **显示框**（玩家看到的选择框/放置预览框）；缺省沿用 `constructionFootprint` |
| `buildingSelectionOffset` | float | 显示框额外外扩/收缩的像素值（负数为收缩） |
| `buildingToFootprintOffsetX/Y` | float | 建筑图像相对占地偏移（已解析保存，默认 10） |
| `radius` | float | 单位实际碰撞/可选择半径 |
| `displayRadius` | float | 选中单位时显示的圆圈半径（不影响实际碰撞） |
| `uiTargetRadius` | float | 被攻击/回收等作为目标时使用的半径，默认等于 `displayRadius` |
| `tags` | string(s) | 自定义标签组，逗号分隔，可多个 |

### [graphics] 图像与视觉

| 字段 | 类型 | 说明 |
|---|---|---|
| `image` | path | 主贴图，写 `res://...` 或相对 INI 的路径 |
| `imageScale` | float | 主贴图缩放 |
| `total_frames` | int | 横向帧数（移动动画/多帧贴图） |
| `frame` | int | 初始帧 |
| `animation_moving_start` / `_end` | int | 移动动画起止帧 |
| `animation_moving_speed` | float | 移动动画播放速度 |
| `image_top` / `topImageScale` | path / float | 建筑上层叠加图 |
| `image_turret` / `turretImageScale` | path / float | 炮塔贴图与缩放 |
| `turretOffsetX/Y` | float | 炮塔相对车体的偏移 |
| `muzzleOffsetX/Y` | float | 炮口相对炮塔的偏移 |
| `image_back` | path | 单位后方背景图层（不随单位旋转） |
| `image_wreak` | path | 残骸图像 |
| `image_shadow` / `shadowOffsetX/Y` | path/AUTO/NONE | 阴影图像与偏移（AUTO 使用主体图像压暗） |
| `scaleImagesTo` | float | 按目标宽度缩放主体单帧图像（同时兼容 imageScale 倍率） |
| `scaleTurretImagesTo` / `turretImageScale` | float | 按目标宽度缩放炮塔图像 / 额外倍率 |
| `image_drawOffsetX/Y`（炮塔节） | float | 炮塔图像绘制偏移 |
| `total_frames` / `default_frame` / `frame_width` | int | 横向帧数、默认帧与单帧宽度 |
| `animation_idle_start/end/speed/pingpong` | int/float/bool | 待机动画帧区间、速度与往返播放 |
| `animation_moving_start/end/speed` | int/float | 移动动画帧区间与速度 |
| `healthBarOffsetY` | float | 血条/进度条在单位下方的偏移 |
| `buildBeam` | path | 建造者光束贴图 |
| `buildBeamColor` | color | 建造光束颜色 |
| `buildBeamWidth` | float | 建造光束宽度 |

### [movement] 移动

| 字段 | 类型 | 说明 |
|---|---|---|
| `movementType` | string | `LAND` 陆地 / `WATER` 海军（可走水域）/ `AIR` 空军（可飞越地形） |
| `maxSpeed` | float | 最大移动速度 |
| `acceleration` | float | 加速度 |
| `deceleration` | float | 减速度 |
| `turnSpeed` | float | 转向速度 |
| `stopDistance` | float | 到达目标的停止距离 |

### [attack] / [turret_1] / [projectile_1]

| 字段 | 类型 | 说明 |
|---|---|---|
| `[attack] attackRange` / `maxAttackRange` | float | 攻击范围 |
| `[attack] attackCooldown` / `shootDelay` | float / 帧 | 攻击冷却；shootDelay 按 60 帧/秒换算 |
| `[attack] attackDamage` | float | 攻击力（没有炮塔配置时的回退值） |
| `[attack] canAttackLandUnits` | bool | 是否可以攻击地面单位 |
| `[attack] canAttackFlyingUnits` | bool | 是否可以攻击空中单位（按目标 tags 判定） |
| `[attack] canAttackUnderwaterUnits` | bool | 是否可以攻击水下单位（按目标 tags 判定） |
| `[turret_1] rotationSpeed` | float | 炮塔转速 |
| `[turret_1] fireInterval` | float | 射速/开火间隔（秒） |
| `[turret_1] attackRange` | float | 炮塔攻击范围 |
| `[turret_1] angleLimited` | bool | 是否限制炮塔角度 |
| `[turret_1] minAngle` / `maxAngle` | float | 限制角度范围（度） |
| `[turret_1] warmupTime` | float | 开火前摇（秒） |
| `[turret_1] recoilMaxDistance` | float | 后坐力最大偏移 |
| `[turret_1] recoilBackSpeed` / `recoilRecoverSpeed` | float | 后坐与复位速度 |
| `[turret_1] shootSound` | path | 开火音效（可选，缺省用内置音效） |
| `[turret_N]` | section | 支持多个炮塔（`turret_1`、`turret_2`…）；每个炮塔可独立设置 `x/y`、`projectile`、`image`、`delay`、`size`、`limitingRange/MinRange`、`turnSpeed`、`canAttack*`、`showRangeUIGuide` |
| `[turret_N] energyUsage` | float | 每次开火消耗的能量 |
| `[turret_N] resourceUsage` | resources | 每次开火消耗的资源（credits/energy/hp/shield 等） |
| `[turret_N] canShoot` / `invisible` / `slave` / `attachedTo` | bool/string | 是否开火、隐藏图像与从属炮塔 |
| `[turret_N] delay` / `warmup` | 帧 / 时间 | 开火间隔与预热（无 `s` 后缀按 60 帧/秒换算） |
| `[projectile_NAME] flightSpeed` / `speed` | float | 抛射体速度（`speed` 为每帧像素，换算为每秒） |
| `[projectile_NAME] damage` / `directDamage` | float | 直接伤害 |
| `[projectile_NAME] lifetime` / `life` | 秒 / 帧 | 存活时间 |
| `[projectile_NAME] explodeOnExpire` / `explodeOnEndOfLife` | bool | 生命结束时是否爆炸 |
| `[projectile_NAME] areaDamage` / `areaRadius` | float | 范围伤害与半径；支持 `areaDamageNoFalloff`、`areaRadiusFromEdge`、`areaIgnoreUnitsCloserThan` |
| `[projectile_NAME] homing` / `targetGround` / `instant` | bool | 追踪、攻击地面（不追踪、仅范围伤害）与瞬间命中 |
| `[projectile_NAME] targetSpeed` / `targetSpeedAcceleration` / `turnSpeed` | float | 加速飞行与转向限制 |
| `[projectile_NAME] color` / `lightColor` / `drawSize` / `invisible` | color/float/bool | 抛射体颜色、光色、绘制大小与隐藏 |
| `[projectile_NAME] image` / `imageScale` | path / float | 抛射体贴图与缩放（缺省 imageScale 时使用 `drawSize`） |
| `[projectile_NAME] trailEffect` / `trailEffectRate` / `trailFrequency` | bool/float | 尾焰与频率 |
| `[projectile_NAME] buildingDamageMultiplier` / `shieldDamageMultiplier` / `shieldDefectionMultiplier` / `hullDamageMultiplier` | float | 对建筑/护盾/护盾阻挡/本体的伤害倍率 |
| `[projectile_NAME] armourIgnoreAmount` / `friendlyFire` / `pushForce` / `pushVelocity` | — | 无视护甲、友伤与推动 |
| `[projectile_NAME] mutatorX_ifUnitWithTags` / `mutatorX_directDamageMultiplier` / `mutatorX_areaDamageMultiplier` | — | 按目标标签匹配的伤害修正 |
| 抛射体文件 | — | 所有抛射体共用唯一的 `Bullet.tscn`，由 `[projectile_NAME]` 数据在运行时生成视觉与行为 |

### [action_NAME] 行为（升级 / 转换等）

| 字段 | 类型 | 说明 |
|---|---|---|
| `convertTo` | unit ref | 转换/升级后的目标单位 ID；本项目会生成对应的右侧操作按钮并在执行后原地替换单位 |
| `text` / `text_zh` | string | 按钮显示文字，优先 `text_zh` |
| `description` / `description_zh` | string | 行为说明 |
| `displayType` | string | `upgrade` / `action` / `queueUnit` 等显示类型 |
| `price` | resources | 执行行为消耗的多资源价格 |
| `buildSpeed` | duration | 原版行为耗时（`10s` 等）；转换期间单位显示进度条与“升级中/转换中”状态，计时结束后才变为目标单位 |
| `isVisible` | bool / logic | 是否显示在操作栏；`false` 或条件不满足时从 UI 隐藏 |
| `isActive` | bool / logic | 是否可用；`false` 时按钮禁用并在悬停提示中显示原因 |
| `isLocked` / `isLockedAlt` / `isLockedAlt2` | bool / logic | 锁定条件；支持 `true/false` 及常见 `if self.resource(type="grade") < 2`、`self.energy < 20`、`self.isAttacking()`、`self.transportingCount(lessThan=1)` 等条件求值 |
| `isLockedMessage` / `isLockedAltMessage` / `isLockedAlt2Message` | string | 锁定提示（支持 `_zh` 多语言字段） |
| `addResources` | resources | 执行完成后添加的资源，例如 `grade=3`、`shield=500`；`hp/shield/energy` 作用于单位自身，其余进入全局资源 |
| `addEnergy` | float | 执行完成后增加/减少单位能量 |
| `onlyOneUnitAtATime` | bool | 选中多个同类单位时只对首个单位执行 |
| `pos` | float | 操作栏排序，越小越靠前 |
| `spawnUnits` / `fireTurretXAtGround` / `setResourcesWithLogic` / `deleteSelf` | — | 已解析并在悬停提示中展示；当前版本会显示为禁用并说明暂未支持该效果 |

> `[hiddenAction_NAME]` 是自动触发器，不会出现在操作栏；带 `autoTrigger` 的 action 同样不会出现在操作栏。
> 建造/生产选项来自 `[canBuild_NAME]` 时，支持 `pos` 排序、`isVisible`、`isLocked`、`isLockedMessage` 等条件；悬停操作按钮会显示所需资金、属性、描述与当前可用状态/原因。

### 资源 INI

| 字段 | 类型 | 说明 |
|---|---|---|
| `[global_resource] name` | string | 资源 ID |
| `displayName` | string | UI 显示名称 |
| `displayNameShort` | string | 小 UI 使用的短名称/符号 |
| `displayColor` | color | 局内显示颜色 |
| `hidden` | bool | 是否对玩家隐藏 |
| `displayWhenZero` | bool | 数值为 0 时是否显示 |
| `displayRoundedDown` | bool | 是否按整数显示 |
| `priority` | float | 同名资源定义冲突时优先级高者生效 |
| `[global_resource_NAME]` / `.template` | section | 也支持命名资源段；`UnitDB` 会扫描 `.ini` 与 `.template` 文件 |

## 单位换算与限制

- 原表：1 格 = 20px，1 秒 = 60 逻辑帧。
- 本项目：1 格 = 40px，时间统一用秒。
- 原表的 `moveSpeed` 等速度是“每帧像素”，复制到本项目不能直接照抄，需要按 40px 格子和 60 帧/秒换算。
- 本项目实现的是上面列出的字段子集；原表其他字段先作为参考，使用前需要在 `UnitDB.gd` / `unit.gd` 里增加支持。
- 建筑三种范围互不相同：`footprint` 是阻挡单位的碰撞箱/寻路障碍，`constructionFootprint` 是阻止其他建筑放置的占用空间（单位可通过），`displayFootprint` 是选择框与放置预览显示的框；三者都按相对建筑锚点格的 `左,上,右,下` 解析，支持非对称与取反（空白）。
- 所有单位/建筑共用唯一的通用 [Unit.tscn](Unit.tscn) 模板；`UnitDB.create_unit_node()` 实例化它，`unit.gd` 按 INI 生成全部子节点，不需要为每个单位建 `.tscn`。
- 素材路径必须来自 ASSETS.md；不要引用原项目的 `.tsx` / `.tmx` / 旧 `.tscn`。
- 尚未实现的原始字段：空中/水下移动、战争迷雾、运输、action/trigger 脚本、任意特效、自动建造、多炮塔。它们会作为数据保留参考，但当前运行时不会生效。

## 常用字段速查

| 章节 | 关键字段 | 用途 |
|---|---|---|
| 核心 [core] | `name` `displayName` `price` `mass` `maxHp` `isBuilding` `isBuilder` `footprint` `generation_credits` `generation_delay` `radius` `tags` | 单位基础属性、经济、建筑占地、标签 |
| 图像 [graphics] | `image` `imageScale` `total_frames` `image_turret` `image_top` `healthBarOffsetY` `buildBeam` | 车体、炮塔、建筑上层、血条偏移与建造光束 |
| 运动 [movement] | `maxSpeed` `acceleration` `deceleration` `turnSpeed` `stopDistance` | 速度、加速度、转向 |
| 攻击 [attack] | `attackRange` `attackCooldown` `attackDamage` | 攻击范围、冷却与伤害 |
| 炮塔 [turret_1] | `rotationSpeed` `fireInterval` `attackRange` `warmupTime` `recoil*` `projectile` | 炮塔转向、射速、前摇、后坐力 |
| 抛射体 [projectile_1] | `flightSpeed` `damage` `directDamage` `areaDamage` `areaRadius` `lifetime` `homing` `image` | 子弹/炮弹飞行、伤害与贴图 |
| 资源 [global_resource] | `displayName` `displayNameShort` `displayColor` `hidden` `displayWhenZero` | 资源名称、颜色与显示规则 |

## 当前单位数据

| ID | 显示名 | 价格 | 生命 | 质量 | 速度 | 建筑 | 攻击 | 生产 | 产钱 | 建造选项 |
|---|---|---:|---:|---:|---:|---|---|---|---|---|
| `builder` | 建造者 | 50 | 80 | 80 | 130 | false | false | — | — | extractor,landFactory |
| `commandCenter` | 基地 | 0 | 800 | 1000 | 0 | true | false | builder | 1 | — |
| `extractor` | 资源收集器 | 100 | 300 | 500 | 0 | true | false | — | 3 | — |
| `landFactory` | 兵工厂 | 200 | 500 | 800 | 0 | true | false | tank,plasma_tank | — | — |
| `plasma_tank` | 等离子坦克 | 150 | 220 | 160 | 130 | false | true | — | — | — |
| `tank` | 坦克 | 100 | 100 | 100 | 160 | false | true | — | — | — |
| `test_tank` | INI测试坦克 | 0 | 999 | 120 | 220 | false | true | — | — | — |
| `zhiNGa` | zhiNGa | 2100,population=10,materials=10,pertroleum=15 | 10000 | 9999 | — | — | — | — | — | — |
| `beeBird` | beeBird | 1900,population=10,materials=10,pertroleum=18 | 4000 | 9999 | — | — | — | — | — | — |
| `aPaQi` | aPaQi | 2900,population=35,materials=35,pertroleum=25 | 10000 | 12000 | — | — | — | — | — | — |
| `leveia` | leveia | 3 | 100 | 12000 | — | — | — | — | — | — |
| `Leviathan` | Leviathan | 3 | 5400 | 12000 | — | — | — | — | — | — |
| `builderM` | builderM | 500,population=5,materials=3 | 1500 | 2000 | — | — | — | — | — | — |
| `cajosa` | cajosa | 500000 | 300 | 2000 | — | — | — | — | — | — |
| `aoxia` | aoxia | 850,population=10,materials=10,pertroleum=5 | 2000 | 2000 | — | — | — | — | — | — |
| `TD155` | TD155 | 2500,population=45,materials=30,pertroleum=35 | 6000 | 10000 | — | — | — | — | — | — |
| `liangqi` | liangqi | 1000,population=20,materials=10,pertroleum=10 | 5000 | 9000 | — | — | — | — | — | — |
| `airBack` | airBack | 1000,population=10,materials=10,pertroleum=10 | 1000 | 3000 | — | — | — | — | — | — |
| `gongbing` | gongbing | 1000,population=20,materials=8,pertroleum=10 | 2000 | 9999 | — | — | — | — | — | — |
| `huixiniu` | huixiniu | 1500,population=30,materials=10,pertroleum=32 | 15000 | 15000 | — | — | — | — | — | — |
| `lieshou` | lieshou | 1800,population=30,materials=10,pertroleum=34 | 8000 | 9000 | — | — | — | — | — | — |
| `toAir` | toAir | 2900,population=35,materials=22,pertroleum=17 | 8000 | 8000 | — | — | — | — | — | — |
| `toAirPro` | toAirPro | 2000,population=30,materials=30,pertroleum=30 | 8000 | 8000 | — | — | — | — | — | — |
| `tanshe` | tanshe | 3500,population=60,materials=50,pertroleum=50 | 4000 | 9000 | — | — | — | — | — | — |
| `tanshe2` | tanshe2 | 3500,population=80,materials=70,pertroleum=50 | 4000 | 999999 | — | — | — | — | — | — |
| `tansheBug` | tansheBug | 3,population=60,materials=50,pertroleum=50 | 10000 | 90000 | — | — | — | — | — | — |
| `qidun` | qidun | 3200,population=60,materials=50,pertroleum=30 | 5000 | 9999 | — | — | — | — | — | — |
| `qidunSet` | qidunSet | 3200,population=80,materials=70,pertroleum=40 | 4000 | 9999999 | — | — | — | — | — | — |
| `cibao` | cibao | 2750,population=50,materials=40,pertroleum=40 | 850 | 2000 | — | — | — | — | — | — |
| `beeHome` | beeHome | 4100,population=50,materials=100,pertroleum=90 | 1100 | 8000 | — | — | — | — | — | — |
| `beeHomeNoFull` | beeHomeNoFull | 4100,population=50,materials=100,pertroleum=90 | 1100 | 8000 | — | — | — | — | — | — |
| `bee` | bee | 800 | 20 | 500 | — | — | — | — | — | — |
| `bee2` | bee2 | 800 | 10 | 50 | — | — | — | — | — | — |
| `bee3` | bee3 | 800 | 50 | 50 | — | — | — | — | — | — |
| `beeBack` | beeBack | 800 | 20 | 500 | — | — | — | — | — | — |
| `beeT` | beeT | 800 | 20 | 500 | — | — | — | — | — | — |
| `seePolice` | seePolice | 900,population=10,materials=10,pertroleum=5 | 4000 | 2000 | — | — | — | — | — | — |
| `smallTorpedoBoat` | smallTorpedoBoat | 900,population=10,materials=8,pertroleum=5 | 4500 | 2000 | — | — | — | — | — | — |
| `smallSubSeaUpinWater` | smallSubSeaUpinWater | — | — | — | — | — | — | — | — | — |
| `smallWater` | smallWater | 900,population=10,materials=8,pertroleum=5 | 2500 | 1000 | — | — | — | — | — | — |
| `smallSubSeaUpinWater_underWater` | smallSubSeaUpinWater_underWater | — | — | — | — | — | — | — | — | — |
| `smallSubSeaUpinWater_underWater_submarine` | smallSubSeaUpinWater_underWater_submarine | — | — | — | — | — | — | — | — | — |
| `TorpedoBoat` | TorpedoBoat | 4000,population=50,materials=50,pertroleum=60 | 25000 | 19999 | — | — | — | — | — | — |
| `haiyao` | haiyao | 5100,population=60,materials=55,pertroleum=80 | 30000 | 29999 | — | — | — | — | — | — |
| `seabird_common` | seabird_common | 2800,population=30,materials=30,pertroleum=25 | 900 | 9999 | — | — | — | — | — | — |
| `seabird_back` | seabird_back | — | — | — | — | — | — | — | — | — |
| `seabird_backStrenth` | seabird_backStrenth | — | — | — | — | — | — | — | — | — |
| `seabird_flying` | seabird_flying | — | — | — | — | — | — | — | — | — |
| `seabird_NoFull` | seabird_NoFull | — | — | — | — | — | — | — | — | — |
| `seabird_transporting` | seabird_transporting | — | — | — | — | — | — | — | — | — |
| `waterBoom` | waterBoom | 1000,population=10,materials=10,pertroleum=10 | 10000 | 99999 | — | true | — | — | — | — |
| `yataghanBoat` | yataghanBoat | 4500,population=50,materials=50,pertroleum=60 | 39000 | 29999 | — | — | — | — | — | — |
| `airport-T1-NoFull` | airport-T1-NoFull | 2500,population=20,materials=20,pertroleum=30 | 23000 | 9000 | — | true | — | — | — | — |
| `airport-T1-Full` | airport-T1-Full | 2500,population=20,materials=20,pertroleum=30 | 23000 | 9000 | — | true | — | — | — | — |
| `airport-T2-NoFull` | airport-T2-NoFull | 2501,population=20,materials=10,pertroleum=5 | 29000 | 9000 | — | — | — | — | — | — |
| `airport-T2-Full` | airport-T2-Full | 2501,population=20,materials=10,pertroleum=5 | 29000 | 9000 | — | — | — | — | — | — |
| `airport-T3` | airport-T3 | 2502,population=20,materials=10,pertroleum=5 | 30000 | 9000 | — | — | — | — | — | — |
| `test01` | test01 | 1 | 999999 | 9999 | — | true | — | — | — | — |
| `OilPlant T2` | OilPlant T2 | 1000,population=5,materials=5 | 17000 | 9000 | — | true | — | — | — | — |
| `OilPlant T1` | OilPlant T1 | 5000,population=10,materials=15 | 10000 | 9000 | — | true | — | — | — | — |
| `ToweOfHell` | ToweOfHell | 36000,population=700,materials=500,pertroleum=500 | 60000 | 9000 | — | true | — | — | — | — |
| `ToweOfManyHell` | ToweOfManyHell | 10000,population=50,materials=50,pertroleum=1000 | 20000 | 9000 | — | true | — | — | — | — |
| `ToweOfHellTurret` | ToweOfHellTurret | 1,population=50,materials=50,pertroleum=1000 | 20000 | 9000 | — | true | — | — | — | — |
| `ToweOfHellTurret2` | ToweOfHellTurret2 | 1,population=50,materials=50,pertroleum=1000 | 20000 | 9000 | — | true | — | — | — | — |
| `ToweOfHellTurret3` | ToweOfHellTurret3 | 1,population=50,materials=50,pertroleum=1000 | 20000 | 9000 | — | true | — | — | — | — |
| `ToweOfHellTurrets` | ToweOfHellTurrets | 1,population=50,materials=50,pertroleum=1000 | 20000 | 9000 | — | true | — | — | — | — |
| `BBT1` | BBT1 | 2000 | 100000 | 9000 | — | true | — | — | — | — |
| `BBT2` | BBT2 | 2000 | 150000 | 9000 | — | true | — | — | — | — |
| `BBT3` | BBT3 | 2000 | 200000 | 9000 | — | true | — | — | — | — |
| `BBT4` | BBT4 | 2000 | 250000 | 9000 | — | true | — | — | — | — |
| `CH_Factory` | CH_Factory | 1000,population=10,materials=10,pertroleum=5 | 20000 | 9000 | — | true | — | — | — | — |
| `CH_Factory-t2` | CH_Factory-t2 | 1001,population=20,materials=10,pertroleum=5 | 22000 | 9000 | — | true | — | — | — | — |
| `CH_Factory-t3` | CH_Factory-t3 | 1002,population=20,materials=10,pertroleum=5 | 24000 | 9000 | — | true | — | — | — | — |
| `CH_Factory-t4` | CH_Factory-t4 | 1005,population=20,materials=10,pertroleum=5 | 28000 | 9000 | — | true | — | — | — | — |
| `FuelDepotCH T2` | FuelDepotCH T2 | 1250 | 8000 | 9000 | — | true | — | — | — | — |
| `FuelDepotCH T3` | FuelDepotCH T3 | 1500 | 10000 | 9000 | — | true | — | — | — | — |
| `FuelDepotCH T1` | FuelDepotCH T1 | 1000,population=5,materials=5 | 8000 | 9000 | — | true | — | — | — | — |
| `outTank-all` | outTank-all | 5000,population=20,materials=20,pertroleum=20 | 70000 | 9000 | — | true | — | — | — | — |
| `outTank-far` | outTank-far | 5000,population=20,materials=20,pertroleum=20 | 20000 | 9000 | — | true | — | — | — | — |
| `outTank-T1` | outTank-T1 | 3000,population=25,materials=20,pertroleum=20 | 40000 | 9000 | — | true | — | — | — | — |
| `outTank-T2` | outTank-T2 | 5000,population=20,materials=20,pertroleum=20 | 60000 | 9000 | — | true | — | — | — | — |
| `MaterialsGetting` | MaterialsGetting | 800,population=5,materials=5.5 | 8000 | 9000 | — | true | — | — | — | — |
| `airFactory-common` | airFactory-common | 2000,population=20,materials=20,pertroleum=20 | 20000 | 9000 | — | true | — | — | — | — |
| `airFactory-T1` | airFactory-T1 | 2000,population=20,materials=10,pertroleum=10 | — | — | — | — | — | — | — | — |
| `airFactory-T2` | airFactory-T2 | 2501,population=20,materials=10,pertroleum=5 | 25000 | — | — | — | — | — | — | — |
| `airFactory-T3` | airFactory-T3 | 2502,population=20,materials=10,pertroleum=5 | 27500 | — | — | — | — | — | — | — |
| `airCannon` | airCannon | 3200,population=25,materials=20,pertroleum=20 | 10000 | 9000 | — | true | — | — | — | — |
| `dock-T1` | dock-T1 | 1200,population=10,materials=10,pertroleum=5 | 25000 | 9000 | — | true | — | — | — | — |
| `dock-t2` | dock-t2 | 1001,population=20,materials=10,pertroleum=5 | 27000 | 9000 | — | true | — | — | — | — |
| `dock-t3` | dock-t3 | 1002,population=20,materials=10,pertroleum=5 | 30000 | 9000 | — | true | — | — | — | — |
| `dock-t4` | dock-t4 | 1005,population=20,materials=10,pertroleum=5 | 32000 | 9000 | — | true | — | — | — | — |
| `machineTurret-T1` | machineTurret-T1 | 4000,population=25,materials=20,pertroleum=20 | 25000 | 9000 | — | true | — | — | — | — |
| `machineTurret-T2` | machineTurret-T2 | 4000,population=25,materials=20,pertroleum=20 | 30000 | 9000 | — | true | — | — | — | — |
| `BANK` | BANK | 900,population=5,materials=3 | 8000 | 9000 | — | true | — | — | — | — |
| `a_amphibiousJet` | a_amphibiousJet | 1 | 530 | 10000 | — | — | — | — | — | — |
| `a_amphibiousJet_transition` | a_amphibiousJet_transition | — | — | — | — | — | — | — | — | — |
| `a_amphibiousJet_underwater` | a_amphibiousJet_underwater | — | — | — | — | — | — | — | — | — |

## 当前资源数据

| ID | 显示名 | 短名 | 颜色 | 隐藏 | 零时显示 |
|---|---|---|---|---|---|
| `credits` | 资金 | $ | #59F2B8 | false | true |

### 单位 INI 原文

#### `mods/core/units/builder.ini`

~~~~ini
# 建造者 / Builder
# 使用原版风格的建造者贴图（mega_builders 内置资源中的 builder.png），
# 建造光束为干净的绿色线条而不是平铺的扫描线贴图。

[core]
name: builder
displayName: 建造者
displayDescription: 可以建造资源收集器和兵工厂，也能修理受损建筑。
aliases: engineer, 工程兵
showOnMinimap: true
isLocked: false
isUnselectable: false
price: 50
maxHp: 80
mass: 80
isBuilding: false
isBuilder: true
canAttack: false
canBuild: extractor,landFactory
buildRange: 300
buildRate: 0.35
buildContactRange: 80
repairRate: 40
radius: 14
displayRadius: 20
healthBarOffsetY: 28
tags: LAND, support, builder

[graphics]
image: res://assets/builtin_mods/mega_builders/mega_builder/builder.png
imageScale: 1.3
total_frames: 1
frame: 0
healthBarOffsetY: 28
# 不指定贴图 => 使用纯色干净光束（避免 beam1 平铺产生大量扫描线）
buildBeam: NONE
buildBeamColor: #66FFAAEE
buildBeamWidth: 3.5

[movement]
maxSpeed: 130
acceleration: 600
deceleration: 800
turnSpeed: 6
stopDistance: 6
~~~~

#### `mods/core/units/commandCenter.ini`

~~~~ini
# 基地 / Base
# 建筑：不移动、可生产建造者、每秒产生资金。

[core]
name: commandCenter
displayName: 基地
displayDescription: 主基地：生产建造者，并持续提供基础资金。
showOnMinimap: true
isLocked: false
isUnselectable: false
price: 0
maxHp: 800
mass: 1000
isBuilding: true
canAttack: false
canProduction: true
producesUnit: builder
productionCost: 50
productionInterval: 2.0
canGenerateCredits: true
generation_resources: credits=1
generation_credits: 1
generation_delay: 1.0
footprint: 1
builtBy: builder
tags: BUILDING, production, economy

[graphics]
image: res://assets/units/outpost/outpost.png
imageScale: 1.2
healthBarOffsetY: 40

[movement]
maxSpeed: 0
~~~~

#### `mods/core/units/extractor.ini`

~~~~ini
# 资源收集器 / Collector
# 建筑：每秒产生资金。

[core]
name: extractor
displayName: 资源收集器
displayDescription: 每秒提供 3 点资金，是扩大经济的基础建筑。
showOnMinimap: true
isLocked: false
isUnselectable: false
price: 100
maxHp: 300
mass: 500
isBuilding: true
canAttack: false
canGenerateCredits: true
generation_resources: credits=3
generation_credits: 3
generation_delay: 1.0
footprint: 1
builtBy: builder
tags: BUILDING, economy

[graphics]
image: res://assets/units/extractor/extractor.png
imageScale: 1.0
total_frames: 4
frame: 0
healthBarOffsetY: 36

[movement]
maxSpeed: 0
~~~~

#### `mods/core/units/landFactory.ini`

~~~~ini
# 兵工厂 / Arsenal
# 建筑：生产坦克。bottom/top 两张图叠加显示。

[core]
name: landFactory
displayName: 兵工厂
displayDescription: 生产坦克与等离子坦克的生产建筑。被摧毁后无法继续生产陆军。
showOnMinimap: true
isLocked: false
isUnselectable: false
price: 200
maxHp: 500
mass: 800
isBuilding: true
canAttack: false
canProduction: true
producesUnit: tank,plasma_tank
productionCost: 100
productionInterval: 5.0
footprint: 1
builtBy: builder
tags: BUILDING, production

[graphics]
image: res://assets/units/mech_factory/mechFactoryBottom.png
image_top: res://assets/units/mech_factory/mechFactoryTop.png
imageScale: 1.0
topImageScale: 1.0
healthBarOffsetY: 58

[movement]
maxSpeed: 0
~~~~

#### `mods/core/units/plasma_tank.ini`

~~~~ini
# 等离子坦克 / Plasma Tank
# 新增陆军兵种：由兵工厂通过 producesUnit 列表生产。
# 素材：assets/units/plasma_tank/plasma_tank.png + turret.png

[core]
name: plasma_tank
displayName: 等离子坦克
displayDescription: 重型陆军单位：等离子炮造成范围伤害，带护盾与装甲，但移动较慢。
aliases: plasma, heavy_tank
price: 150
maxHp: 220
mass: 160
isBuilding: false
isBuilder: false
canAttack: true
radius: 17
displayRadius: 24
healthBarOffsetY: 30
armour: 3
armourMinDamageToKeep: 1
maxShield: 100
shieldRegen: 3
startShieldAtZero: false
showOnMinimap: true
isUnselectable: false
isLocked: false
tags: LAND, tank, plasma, armor

[graphics]
image: res://assets/units/plasma_tank/plasma_tank.png
imageScale: 1.4
total_frames: 2
frame: 0
image_turret: res://assets/units/plasma_tank/turret.png
turretImageScale: 1.4
turretOffsetX: 0
turretOffsetY: 0
muzzleOffsetX: 0
muzzleOffsetY: -16
healthBarOffsetY: 30
animation_moving_start: 0
animation_moving_end: 1
animation_moving_speed: 4

[attack]
canAttack: true
attackRange: 380
attackCooldown: 3.5
attackDamage: 45
canAttackLandUnits: true
canAttackFlyingUnits: false
canAttackUnderwaterUnits: false

[turret_1]
rotationSpeed: 2.8
fireInterval: 3.5
attackRange: 1000
angleLimited: false
minAngle: -180
maxAngle: 180
warmupTime: 0
recoilMaxDistance: 10
recoilBackSpeed: 70
recoilRecoverSpeed: 40
projectile: 1

[projectile_1]
flightSpeed: 750
damage: 45
lifetime: 2.2
explodeOnExpire: true
directDamage: 45
areaDamage: 30
areaRadius: 60
homing: true
trailFrequency: 14
image: res://assets/units/experimental_carrier/projectile.png
imageScale: 3.0

[movement]
maxSpeed: 130
acceleration: 500
deceleration: 700
turnSpeed: 4.5
stopDistance: 6
~~~~

#### `mods/core/units/tank.ini`

~~~~ini
# 坦克 / Tank
# 车体、炮塔、炮塔参数与抛射体都由 INI 描述，不再需要 Unit.tscn。

[core]
name: tank
displayName: 坦克
displayDescription: 主战坦克：移动速度快，射程 300，适合正面推进。
aliases: MBT
price: 100
maxHp: 100
mass: 100
isBuilding: false
isBuilder: false
canAttack: true
radius: 15
displayRadius: 22
healthBarOffsetY: 28
armour: 2
armourMinDamageToKeep: 1
selfRegenRate: 0.5
showOnMinimap: true
isUnselectable: false
isLocked: false
tags: LAND, tank, armor

[graphics]
image: res://assets/units/tanks/tank.png
imageScale: 1.5
total_frames: 3
frame: 0
image_turret: res://assets/units/tanks/tank_turret.png
turretImageScale: 1.5
turretOffsetX: 0
turretOffsetY: 0
muzzleOffsetX: 0
muzzleOffsetY: -15
healthBarOffsetY: 28
animation_moving_start: 0
animation_moving_end: 2
animation_moving_speed: 8

[attack]
canAttack: true
attackRange: 300
attackCooldown: 1.0
attackDamage: 10
canAttackLandUnits: true
canAttackFlyingUnits: false
canAttackUnderwaterUnits: false

[turret_1]
rotationSpeed: 4.0
fireInterval: 1.0
attackRange: 300
angleLimited: false
minAngle: -180
maxAngle: 180
warmupTime: 0.15
recoilMaxDistance: 8
recoilBackSpeed: 80
recoilRecoverSpeed: 50
projectile: 1

[projectile_1]
flightSpeed: 900
damage: 10
lifetime: 2.0
explodeOnExpire: false
directDamage: 10
areaDamage: 0
areaRadius: 0
homing: true
trailFrequency: 18
image: res://assets/units/experimental_carrier/projectile.png
imageScale: 3.0

[movement]
maxSpeed: 160
acceleration: 600
deceleration: 800
turnSpeed: 6
stopDistance: 6
~~~~

#### `mods/test_units/units/test_tank.ini`

~~~~ini
# INI 测试单位 / Test Tank
# 用于验证单位 INI 是否真的被 UnitDB 加载并应用。
# 与普通坦克相比：999 生命、220 速度、500 射程、50 伤害、装甲 5、每秒回血 2。
# 若 INI 未生效，这些数值和“INI测试坦克”名称都不会出现。

[core]
name: test_tank
displayName: INI测试坦克
displayDescription: 用于验证 INI 数据加载：999 生命、220 速度、500 射程、50 伤害。
aliases: test, probe
price: 0
maxHp: 999
mass: 120
isBuilding: false
isBuilder: false
canAttack: true
radius: 16
displayRadius: 24
healthBarOffsetY: 30
armour: 5
armourMinDamageToKeep: 1
maxShield: 100
shieldRegen: 5
startShieldAtZero: false
selfRegenRate: 2
showOnMinimap: true
isUnselectable: false
tags: LAND, test, tank

[graphics]
image: res://assets/units/test_tank/tank.png
imageScale: 1.4
total_frames: 3
frame: 0
image_turret: res://assets/units/test_tank/tank_turret.png
turretImageScale: 1.4
turretOffsetX: 0
turretOffsetY: 0
muzzleOffsetX: 0
muzzleOffsetY: -14
healthBarOffsetY: 30
animation_moving_start: 0
animation_moving_end: 2
animation_moving_speed: 8

[attack]
canAttack: true
attackRange: 500
attackCooldown: 0.4
attackDamage: 50
canAttackLandUnits: true
canAttackFlyingUnits: false
canAttackUnderwaterUnits: false

[turret_1]
rotationSpeed: 6.0
fireInterval: 0.4
attackRange: 500
angleLimited: false
minAngle: -180
maxAngle: 180
warmupTime: 0.05
recoilMaxDistance: 6
recoilBackSpeed: 100
recoilRecoverSpeed: 70
projectile: 1

[projectile_1]
flightSpeed: 1200
damage: 50
lifetime: 2.0
explodeOnExpire: false
directDamage: 50
areaDamage: 0
areaRadius: 0
homing: true
trailFrequency: 22
image: res://assets/units/experimental_carrier/projectile.png
imageScale: 3.0

[movement]
maxSpeed: 220
acceleration: 900
deceleration: 900
turnSpeed: 8
stopDistance: 6
~~~~

#### `mods/未定计划1.0alpha/Units/Army/air/T1/“支奴干”重型运输直升机/zhiNGa.ini`

~~~~ini
[core]
	name: zhiNGa
	displayText: “支奴干”重型运输直升机
	displayDescription: -重型运输机
	class: CustomUnitMetadata
	price: 2100,population=10,materials=10,pertroleum=15
	maxHp: 10000
	mass: 9999
	experimental: false
	radius: 30
	shieldRenderRadius:20
	displayRadius:50
	isBio: false
	isBug: false
	hideScorchMark: false
	tags:air,aircraft,lowAir
	fogOfWarSightRange:20
	explodeOnDeathGroundCollision:true
	energyMax:1000
	energyNeedsToRechargeToFull:true
	dieOnZeroEnergy:true
	numBitsOnDeath:15
	explodeOnDeath:true
	explodeTypeOnDeath:normal
	effectOnDeathGroundCollision:full_down_of_dying*10
	# transportUnitsRequireTag:airport
	buildSpeed:15s
	maxTransportingUnits:8
	# transportUnitsBlockAirAndWaterUnits:true
[graphics]
	imageScale: 1.8
	total_frames: 1
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  dead.png
	lock_body_rotation_with_main_turret: false
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:0
	shadowOffsetY:0
	# splastEffect:true
	# image_offsetY:-5
	teamColoringMode:hueAdd


[effect_full_down_of_dying]
    life:60
    attachedToUnit:false
    stripIndex:1
    yOffsetAbsolute:0
    dirOffsetRandom:45
    ySpeedAbsolute:-1.5
    scaleFrom:1
    scaleTo:2
    xSpeedAbsoluteRandom:0.5

[attack]
	
	canAttack: false
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: true
	# isFixedFiring: true
	turretTurnSpeed: 100
	maxAttackRange: 100

[turret_1]
	x:0
	y:0
	size:0
	canAttackFlyingUnits: false
	canAttackLandUnits:true
	canAttackUnderwaterUnits:false
	delay:10
	projectile:1
	shoot_sound: gun_fire
	shoot_sound_vol:0.6

[projectile_1]
	directDamage: 1
	
	areaDamage: 0
	life: 100
	speed: 8
	drawSize: .8
	explodeOnEndOfLife:true
	mutatorX_ifUnitWithTags:light,small
	mutatorX_directDamageMultiplier:1.5
	# trailEffect:true
	# trailEffectRate:2
	mutatorX_ifUnitWithTags:basic,building 
	mutatorX_directDamageMultiplier:0.5
    drawUnderUnits:true


[movement]
	movementType: AIR
	moveSpeed: 1.6
	moveAccelerationSpeed: 0.02
	moveDecelerationSpeed: 0.005
	maxTurnSpeed:1.2
	moveIgnoringBody:true
	targetHeight:40
	slowDeathFall:true
	fallingAccelerationDead:0.1
	targetHeightDrift:1
	moveSlidingMode:true
	joinsGroupFormations:true
	reverseSpeedPercentage:0.8

[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	setResourcesWithLogic:shield=0

	alwaysSinglePress:true

[ai]
	buildPriority:0.1
	noneInBaseExtraPriority:0.1
	maxEachBase:3
	useAsTransport:true
	
[arm_1]
    x:0
    y:12
    image_end:propeller.png
    drawOverBody:true
    spinRate:8
[arm_2]
    x:0
    y:-40
    image_end:propeller.png
    drawOverBody:true
    spinRate:-7.5
~~~~

#### `mods/未定计划1.0alpha/Units/Army/air/T1/“蜂鸟”侦查型直升机/beeBird.ini`

~~~~ini
[core]
	name: beeBird
	displayText: “蜂鸟”侦查型直升机
	displayDescription: -侦查型直升机
	class: CustomUnitMetadata
	price: 1900,population=10,materials=10,pertroleum=18
	maxHp: 4000
	mass: 9999
	experimental: false
	buildSpeed: 35s
	radius: 8
	shieldRenderRadius:20
	displayRadius:20
	isBio: false
	isBug: false
	hideScorchMark: false
	tags:air,aircraft,light,lowAir
	fogOfWarSightRange:35
	explodeOnDeathGroundCollision:true
	energyMax:1000
	energyNeedsToRechargeToFull:true
	dieOnZeroEnergy:true
	numBitsOnDeath:15
	explodeOnDeath:true
	explodeTypeOnDeath:normal
	effectOnDeathGroundCollision:full_down_of_dying*10
	transportUnitsRequireTag:airport
	buildSpeed:12s

[graphics]
	imageScale: 0.8
	total_frames: 2
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  dead.png
	lock_body_rotation_with_main_turret: false
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:1
	shadowOffsetY:0
	splastEffect:true


[effect_full_down_of_dying]
    life:60
    attachedToUnit:false
    stripIndex:1
    yOffsetAbsolute:0
    dirOffsetRandom:45
    ySpeedAbsolute:-1.5
    scaleFrom:1
    scaleTo:2
    xSpeedAbsoluteRandom:0.5

[attack]
	
	canAttack: true
	canAttackFlyingUnits: true
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: true
	# isFixedFiring: true
	turretTurnSpeed: 100
	maxAttackRange: 180

[turret_1]
	x:0
	y:0
	size:0
	canAttackFlyingUnits: true
	canAttackLandUnits:true
	canAttackUnderwaterUnits:false
	delay:120
	projectile:1
	shoot_sound: large_gun_fire2
	shoot_sound_vol:0.6

[projectile_1]
	directDamage: 500
	areaDamage: 0
	life: 100
	speed: 6
	drawSize: 2
	explodeOnEndOfLife:true
	mutatorX_ifUnitWithTags:light,small
	mutatorX_directDamageMultiplier:1.5
	trailEffect:true
	trailEffectRate:2
	mutatorX_ifUnitWithTags:basic,building 
	mutatorX_directDamageMultiplier:0.5
    drawUnderUnits:true


[movement]
	movementType: AIR
	moveSpeed: 1.5
	moveAccelerationSpeed: 0.03
	moveDecelerationSpeed: 0.01
	maxTurnSpeed:1
	moveIgnoringBody:true
	targetHeight:35
	slowDeathFall:true
	fallingAccelerationDead:0.1
	targetHeightDrift:1
	moveSlidingMode:true
	joinsGroupFormations:true

[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	setResourcesWithLogic:shield=0

	alwaysSinglePress:true

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3
	
[arm_1]
    x:0
    y:0
    image_end:propeller.png
    drawOverBody:true
    spinRate:10
~~~~

#### `mods/未定计划1.0alpha/Units/Army/air/T3/“阿帕奇“武装直升机/aPaqi.ini`

~~~~ini
[core]
	name: aPaQi
	displayText: “阿帕奇”武装直升机
	displayDescription: -攻击型武装直升机
	class: CustomUnitMetadata
	price: 2900,population=35,materials=35,pertroleum=25
	maxHp: 10000
	mass: 12000
	experimental: false
	radius: 15
	shieldRenderRadius:20
	displayRadius:30
	isBio: false
	isBug: false
	hideScorchMark: false
	tags:air,aircraft,lowAir
	fogOfWarSightRange:20
	explodeOnDeathGroundCollision:true
	energyMax:1000
	energyNeedsToRechargeToFull:true
	dieOnZeroEnergy:true
	numBitsOnDeath:15
	explodeOnDeath:true
	explodeTypeOnDeath:normal
	effectOnDeathGroundCollision:full_down_of_dying*10
	buildSpeed:18.8s

[graphics]
	imageScale: 1.1
	total_frames: 1
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  dead.png
	lock_body_rotation_with_main_turret: false
	dustEffectReverse:true
	teamColoringMode:hueAdd
	image_shadow:AUTO
	shadowOffsetX:1
	shadowOffsetY:0
	# splastEffect:true


[effect_full_down_of_dying]
    life:60
    attachedToUnit:false
    stripIndex:1
    yOffsetAbsolute:0
    dirOffsetRandom:45
    ySpeedAbsolute:-1.5
    scaleFrom:1
    scaleTo:2
    xSpeedAbsoluteRandom:0.5

[attack]
	
	canAttack: true
	canAttackFlyingUnits: true
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: true
	# isFixedFiring: true
	turretTurnSpeed: 100
	maxAttackRange: 300

[turret_1]
	x:10
	y:15
	# barrelHeight:-5
	size:0
	idleDir:0
	limitingAngle:100
	canAttackFlyingUnits: true
	canAttackLandUnits:true
	canAttackUnderwaterUnits:false
	delay:90
	projectile:1
	shoot_sound: missile_fire
	shoot_sound_vol:0.7

[turret_2]
	x:-7
	y:15
	size:0
	idleDir:0
	limitingAngle:100
	# barrelHeight:-5
	canAttackFlyingUnits: true
	canAttackLandUnits:true
	canAttackUnderwaterUnits:true
	delay:90
	projectile:1
	shoot_sound: missile_fire
	shoot_sound_vol:0.7

[turret_3]
	x:0
	y:20
	size:0
	canAttackFlyingUnits: true
	canAttackLandUnits:true
	canAttackUnderwaterUnits:false
	delay:5
	projectile:2
	shoot_sound: tank_firing
	shoot_sound_vol:0.5
	limitingRange:150

[projectile_1]
	directDamage: 200
	areaDamage: 450

	life: 100
	speed: 0.5
	targetSpeed:6
	targetSpeedAcceleration:0.3
	drawSize: 3
	explodeOnEndOfLife:true
	mutatorX_ifUnitWithTags:basic,building 
	mutatorX_directDamageMultiplier:0.5
    drawUnderUnits:true
	trailEffect:true
	trailEffectRate:0.9
[projectile_2]
	directDamage: 40
	areaDamage: 0
	life: 100
	speed: 7
	drawSize: 1
	explodeOnEndOfLife:true
    drawUnderUnits:true

[movement]
	movementType: AIR
	moveSpeed: 1.75
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.01
	maxTurnSpeed:1.1
	moveIgnoringBody:true
	targetHeight:45
	slowDeathFall:true
	fallingAccelerationDead:0.1
	targetHeightDrift:1
	moveSlidingMode:true
	# joinsGroupFormations:true

[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	setResourcesWithLogic:shield=0

	alwaysSinglePress:true
	
[arm_1]
    x:0
    y:-3
    image_end:propeller.png
    drawOverBody:true
    spinRate:9
# [arm_2]
#     x:0
#     y:-3
#     image_end:propeller.png
#     drawOverBody:true
#     spinRate:8
~~~~

#### `mods/未定计划1.0alpha/Units/Army/air/T3/雷电飞龙/leveia.ini`

~~~~ini
[core]
	name: leveia
	class: CustomUnitMetadata
	price: 3
	maxHp: 100
	mass: 12000
	radius: 0
	isBio: false
	isBug: false
	numBitsOnDeath:0
	explodeOnDeath:false
	buildSpeed:1s
	isUnselectableAsTarget:true
	isUnselectable:true
	disableAllUnitCollisions:true
	hideScorchMark:false
	canNotBeDirectlyAttacked:true
	effectOnDeathGroundCollision:none
	numBitsOnDeath:0
	energyMax:20
	dieOnZeroEnergy:true
	tags:lei

[graphics]
	image: Body.png
	# image_wreak:  dead.png
	imageScale: .1
	# isVisible:false
	teamColoringMode:disabled
	dustEffectReverse:true
	teamColoringMode:hueAdd


[effect_full_down_of_dying]
    life:60
    attachedToUnit:false
    stripIndex:1
    yOffsetAbsolute:0
    dirOffsetRandom:45
    ySpeedAbsolute:-1.5
    scaleFrom:1
    scaleTo:2
    xSpeedAbsoluteRandom:0.5

[attack]
	canAttack: true
	canAttackFlyingUnits: true
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: true
	maxAttackRange: 200
	removeOnAttack:true
	canOnlyAttackUnitsWithoutTags:leviad 
	# 不攻击带有 leviad 标签的单位
	# isMelee:true

[turret_1]
	x:0
	y:0
	size:0
	idleDir:0
	canAttackFlyingUnits: true
	canAttackLandUnits:true
	canAttackUnderwaterUnits:true
	projectile:1
	shoot_sound:lighting_burst
	shoot_sound_vol:0.7
	turnSpeed:300
	turnSpeedAcceleration:300
	turnSpeedDeceleration:300
	limitingMinRange:25
	delay:.5
	# clearTurretTargetAfterFiring: true
	energyUsage:10

[projectile_1]
	directDamage: 200
	life: 10
	speed: 5
	drawSize: 3
    drawUnderUnits:true
	trailEffect:false
	instant: true
	instantReuseLast: true
	lightingEffect:true
	lightSize: 5
	lightColor: #648369
	explodeEffect: CUSTOM:attack*50
	teleportSource:true
	spawnUnit:leveia
	shieldDefectionMultiplier:0

[movement]
	movementType: AIR
	moveSpeed: 0
	moveAccelerationSpeed: 100
	maxTurnSpeed:100
	moveIgnoringBody:true
	targetHeight:5

[effect_attack]
	stripIndex: plasma_shot
	dirSpeedRandom:1
	hSpeedRandom:0.5
	color: #caecff
	xSpeedRelativeRandom:1
	ySpeedRelativeRandom:1
	hSpeedRandom:0.3
	# hOffsetRandom:1
	hOffset:2
	alpha:2
	physicsGravity:0.1
	physics:true

[hiddenAction_go]
	autoTrigger:true
	addWaypoint_type:attack
	addWaypoint_target_nearestUnit_team:enemy
	addWaypoint_target_fromReference:self
	addWaypoint_target_nearestUnit_maxRange:100
	addResources:hp=-50

# [hiddenAction_leveiad]
# 	autoTrigger: if lastDamagedBy.tags(includes='lei') 
# 	# 攻击者的标签包含lei
# 	temporarilyAddTags:leviad
# 	showMessageToAllPlayers: 标签添加

# [hiddenAction_removeLeviad]
# 	autoTrigger:if self.customTimer(laterThanSeconds=1)
# 	temporarilyRemoveTags:leviad
# 	showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/air/T3/雷电飞龙/Leviathan.ini`

~~~~ini
[core]
	name: Leviathan
	displayText: 雷龙
	displayDescription: 无敌的雷龙
	class: CustomUnitMetadata
	price: 3
	#  000,population=35,materials=35,pertroleum=25
	maxHp: 5400
	mass: 12000
	experimental: false
	radius: 15
	shieldRenderRadius:20
	displayRadius:30
	isBio: false
	isBug: false
	hideScorchMark: false
	fogOfWarSightRange:20
	dieOnZeroEnergy:true
	numBitsOnDeath:15
	explodeOnDeath:true
	explodeTypeOnDeath:normal
	effectOnDeathGroundCollision:full_down_of_dying*10
	buildSpeed:2s
	# 8.8s
	disableAllUnitCollisions:true
	tags:lei

[graphics]
	imageScale: 0.05
	total_frames: 3
	teamColoringMode:disabled
	image: bala.png
	# image: bodys.png
	image_wreak:  dead.png
	lock_body_rotation_with_main_turret: false
	dustEffectReverse:true
	teamColoringMode:hueAdd
	image_shadow:AUTO
	shadowOffsetX:1
	shadowOffsetY:0
	default_frame:0
	# splastEffect:true


[effect_full_down_of_dying]
    life:60
    attachedToUnit:false
    stripIndex:1
    yOffsetAbsolute:0
    dirOffsetRandom:45
    ySpeedAbsolute:-1.5
    scaleFrom:1
    scaleTo:2
    xSpeedAbsoluteRandom:0.5

[attack]
	canAttack: true
	canAttackFlyingUnits: true
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: true
	maxAttackRange: 200
	isFixedFiring:true

[turret_1]
	x:0
	y:10
	size:25
	idleDir:0
	canAttackFlyingUnits: true
	canAttackLandUnits:true
	canAttackUnderwaterUnits:true
	delay:100
	warmup:170
	warmupCallDownRate:100
	projectile:1
	shoot_sound:lighting_burst
	shoot_sound_vol:0.7
	turnSpeed:10


[projectile_1]
	directDamage: 400
	life: 10
	speed: 5
	drawSize: 3
    drawUnderUnits:true
	trailEffect:false
	instant: true
	instantReuseLast: true
	lightingEffect:true
	lightSize: 5
	lightColor: #648369
	explodeEffect: CUSTOM:attack*50
	spawnUnit:leveia*3
	shieldDefectionMultiplier:0

[movement]
	movementType: AIR
	moveSpeed: 0.9
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.01
	maxTurnSpeed:10
	targetHeight:45
	slowDeathFall:true
	fallingAccelerationDead:0.1
	targetHeightDrift:4
	moveSlidingMode:true
	reverseSpeedPercentage:0
	# joinsGroupFormations:true

[effect_attack]
	stripIndex: plasma_shot
	dirSpeedRandom:1
	hSpeedRandom:0.5
	color: #caecff
	xSpeedAbsoluteRandom:1
	ySpeedAbsoluteRandom:1
	hSpeedRandom:0.3
	# hOffsetRandom:1
	hOffset:2
	alpha:2
	physicsGravity:0.1
	physics:true

[animation_every]
	onActions: move,attack,idle
	pingPong:false
	body_0.9s: {frame: 3}
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T1/猛士/builder.ini`

~~~~ini
[core]
    overrideAndReplace: builder
	name: builderM
	displayText: Engineer BJ2022
	displayText_zh: “猛士”工程车
	displayDescription: -Can create and repair buildings \n -Can repair units \n -Can capture special buildings
	displayDescription_zh: -建造建筑 \n -修复单位 \n -回收单位与建筑
	class: CustomUnitMetadata
	price: 500,population=5,materials=3
	maxHp: 1500
	mass: 2000

	techLevel: 1
	experimental: false
	buildSpeed: 3s
	# availableInDemo: true
	radius: 12
	isBio: false
	# isBug: false
	isBuilder:true
	numBitsOnDeath: 5
	hideScorchMark: true
	selfRegenRate:0.01
	transportSlotsNeeded:2	
	tags: builder,land
	fogOfWarSightRange:10
	nanoRange: 120
	nanoRepairSpeed: 0.08
	nanoBuildSpeed: 1.2
	nanoRangeForReclaim:120
	canReclaimResources:true

	
	autoRepair: true
	canRepairUnits: false
	canRepairBuildings: true

	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true

[canBuild_builder_1]
	name:MaterialsGetting,BANK,FuelDepotCH T1,machineTurret-T1,dock-T1,airFactory-T1,outTank-T1
	# ,Leviathan
[canBuild_builder_2]
	name:CH_Factory
[canBuild_reclaim]
	name:reclaim
	pos:-1
[canBuild_TowerOfHell]
	name:ToweOfHell
[canBuild_airprot]
	name:airport-T1-NoFull
	isLockedMessage:科技等级不足
	isLocked:if self.resource(type="grade") < 2
[canBuild_OilPlant]
	name:OilPlant T1
	isLockedMessage:科技等级不足
	isLocked:if self.resource(type="grade") < 3
[canBuild_airCannon]
	name:airCannon
	isLockedMessage:科技等级不足
	isLocked:if self.resource(type="grade") < 3
[graphics]
	imageScale: 0.6
	total_frames: 1
	image:  bj2022ENG.png
	image_wreak: bj2022ENGWreck.png
	image_turret: NONE
	#AUTO
	image_shadow: NONE
	#shadowOffsetX:1
	#shadowOffsetY:1
	repairEffectAtTarget:CUSTOM:repair
	repairEffectRate:50
[attack]
	canAttack: false
	canAttackFlyingUnits: true
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false
	isFixedFiring: true
	turretMultiTargeting: true
	turretSize: 4
	turretTurnSpeed: 2
	maxAttackRange: 150
	shootDelay: 35

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1
[movement]
	movementType: LAND
	moveSpeed: 1
	moveAccelerationSpeed: 1
	moveDecelerationSpeed: 1
	joinsGroupFormations: true
	maxTurnSpeed:3
	turnAcceleration: 1
	moveSlidingMode :false
	moveIgnoringBody:false
	moveSlidingDir:  181
	reverseSpeedPercentage:0
[ai]
	useAsBuilder: true	
	buildPriority:0.8
	noneInBaseExtraPriority:0.9
	maxGlobal:4
	maxEachBase:2

[effect_repair]
	life:100
	image: llave.png
	ySpeedRelative:0
	xSpeedRelative:0
	drawUnderUnits:false			
	hSpeed: 0.2
	scaleFrom:0.4
	scaleTo:0.4
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除


[action_test]
	text: 测试爽
	description: 大鸡吧插进去好爽
	addResources: 1000
	ai_isDisabled:true
	buildSpeed: 1s
	convertTo:cajosa
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T1/猛士/testing.ini`

~~~~ini
[core]
	name: cajosa
	displayText: Engineer BJ2022
	displayText_zh: 喀秋莎-自行火箭炮发射器
	class: CustomUnitMetadata
	price: 500000
	maxHp: 300
	mass: 2000

	techLevel: 3
	experimental: false
	buildSpeed:40s
	radius: 20
	isBio: false
	isBuilder:false
	numBitsOnDeath: 5
	hideScorchMark: true
	selfRegenRate:0.01
	fogOfWarSightRange:30
	nanoRange: 120
	nanoRepairSpeed: 0.08
	nanoBuildSpeed: 1.2
	nanoRangeForReclaim:120
	energyMax:1000
	energyRegen:0
	energyRegenWhenRecharging:1
	energyNeedsToRechargeToFull:true

[graphics]
	imageScale: 1
	total_frames: 1
	image:  bj2022ENG.png
	image_wreak: bj2022ENGWreck.png
	image_turret: NONE
	#AUTO
	image_shadow: NONE
	#shadowOffsetX:1
	#shadowOffsetY:1
	repairEffectAtTarget:CUSTOM:repair
	repairEffectRate:50
	image_shadow:AUTO
	dustEffect:true
[attack]
	canAttack: true
	canAttackFlyingUnits: true
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false
	# isFixedFiring: true
	turretMultiTargeting: true
	turretSize: 4
	turretTurnSpeed: 2
	maxAttackRange:3000
	shootDelay: 35
	# disablePassiveTargeting:true
	# stopTargetingAfterFiring:true
	aimOffsetSpread:1
	

[turret_1]
#120mmcannon
	x: 0
	y: -4
	attachedTo:base
	slave:true
	# shoot_flame: smoke
	shoot_light:#927604	
	projectile:1
	shoot_sound: tank_firing
	shoot_sound_vol:1
	size:16
	recoilOffset: -1
	recoilOutTime: 5
	recoilReturnTime: 5
	canAttackFlyingUnits: true
	canAttackFlyingUnits:true
	delay:1
	# warmup:60
	turnSpeed:100
	# limitingMinRange:700
	energyUsage:200

[turret_base]
	x: 0
	y: 2
	canShoot:false
	#invisible:true
	# isMainNanoTurret:true


	
[projectile_1]
#torpedo
	areaHitAirAndLandAtSameTime:true
	targetGroundSpread:20
	speedSpread:3
	directDamage:800
	areaDamage:100
	life: 500
	areaRadius:800
	# areaDamageNoFalloff:true
	# areaExpandTime:100
	frame:7
	speed: 0
	drawSize:1.5
	drawType:3
	# image: 炮弹.png
	explodeOnEndOfLife: true
	mutatorX_ifUnitWithTags:tank,building
	mutatorX_directDamageMultiplier:0.4
	# color:red
	trailEffect:true
	trailEffectRate:1
	# nukeWeapon:true
	lightSize:1.5
	largeHitEffect:true
	# spawnUnit:cajosa
	# mutatorX_ifUnitWithTags:land
	# mutatorX_areaDamageMultiplier:0.02
	friendlyFire:true
	# ballistic:true
	targetSpeedAcceleration:0.08
	targetSpeed:60
	# ballistic_height:200
	# ballistic_delaymove_height:150
	initialUnguidedSpeedHeight:4
	gravity:1
	turnSpeedWhenNear:0
	#turnSpeed:0
	autoTargetingOnDeadTarget:true
	#pushForce:20000
	#pushVelocity:8

[action_1]
	text:发射起飞！
	onlyOneUnitAtATime:true
	fireTurretXAtGround:1
	buildSpeed:1s
	addResourcesWithLogic:HP=-100000
	fireTurretXAtGround_count:1000

[movement]
	movementType: LAND
	moveSpeed: 5
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.1
	joinsGroupFormations: true
	maxTurnSpeed:3
	moveIgnoringBody:true
	
	turnAcceleration: 1
	moveSlidingMode :false
	
	moveSlidingDir:  181
	reverseSpeedPercentage:0
[ai]
	buildPriority:0.8
	noneInBaseExtraPriority:0.9
	maxGlobal:4
	maxEachBase:2

[effect_repair]
	life:100
	image: llave.png
	ySpeedRelative:0
	xSpeedRelative:0
	drawUnderUnits:false			
	hSpeed: 0.2
	scaleFrom:0.4
	scaleTo:0.4
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T1/鳌虾/aoxia.ini`

~~~~ini
[core]

	name: aoxia
	displayText: 鳌虾步兵战车
	displayDescription: -科技等级1 \n -对地 \n -侦查型步兵战车
	class: CustomUnitMetadata
	price: 850,population=10,materials=10,pertroleum=5
	maxHp: 2000
	mass: 2000
	maxShield:1000
	shieldRegen:0
	# techLevel: 1
	experimental: false
	buildSpeed: 11s
	radius: 10
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:land,light
	transportSlotsNeeded:3
	fogOfWarSightRange:22
	

[graphics]
	imageScale: 0.5
	total_frames: 1
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  Wreck.png
	image_turret: Turret.png
	scaleTurretImagesTo:19
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:1
	shadowOffsetY:0

[attack]
	canAttack: true
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false

	isFixedFiring: false
	turretMultiTargeting: true
	turretTurnSpeed: 2.2
	maxAttackRange: 90
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: 0
	y: -4
    attachedTo:base
	slave:true
	# shoot_flame: smoke
	shoot_light:#927604	
	projectile:1
	shoot_sound: tank_firing
	shoot_sound_vol:1
	size:16
	recoilOffset: -1
	recoilOutTime: 5
	recoilReturnTime: 5
	canAttackFlyingUnits: false
	image:power.png
	delay:150
[turret_base]
	x: 0
	y: 2
	canShoot:false
	#invisible:true
	# isMainNanoTurret:true


	
[projectile_1]
#torpedo
directDamage: 410
life: 250
speed: 7
targetSpeed:0
targetSpeedAcceleration:0.1
drawSize: 0.1
trailEffect: true
# image: 炮弹.png
explodeOnEndOfLife: true
mutatorX_ifUnitWithTags:tank,building
mutatorX_directDamageMultiplier:0.4
color:red
# spawnUnit:tank*5


[movement]
	movementType: LAND
	moveSpeed: 1.2
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.025
	joinsGroupFormations: true

	maxTurnSpeed:2.1
	moveSlidingMode :false
	moveIgnoringBody:false
[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000

	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0

	alwaysSinglePress:true

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T2/TD155/TD155.ini`

~~~~ini
[core]

	name: TD155
	displayText: TD155自行火炮
	displayDescription: -科技等级2 \n -对地 射速慢 \n -对建筑巨大威胁，威力很大的火炮，超远的射程\n-溅射伤害 存在友伤-\n-注意：别让敌军过于靠近你！
	class: CustomUnitMetadata
	tags:land
	price: 2500,population=45,materials=30,pertroleum=35
	maxHp: 6000
	mass: 10000
	energyMax:6
	energyDisplayName:弹药
	energyRegen:0.008
	energyNeedsToRechargeToFull:true
	techLevel: 1
	experimental: false
	buildSpeed: 25s
	radius: 20
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	transportSlotsNeeded:6
	fogOfWarSightRange:10
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true

[graphics]
	imageScale: 1.2
	total_frames: 3
	# default_frame:3
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  Wreck.png
	image_turret: Turret.png
	scaleTurretImagesTo:30
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:3
	shadowOffsetY:1
	animation_moving_start:0
	animation_moving_end:2
	animation_moving_speed:3
	
[attack]
	canAttack: true
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false

	turretMultiTargeting: true
	turretTurnSpeed: 0.2
	maxAttackRange: 390
	aimOffsetSpread:0.7
	isFixedFiring:true
	# turretRotateWithBody:true
	# isFixedFiring:true
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: 0
	y: 26
    attachedTo:base
	
	slave:true
	shoot_flame: smoke
	shoot_light: #ffcc00	
	projectile:1
	energyUsage:6
	# resourceUsage:pertroleum=0.005
	shoot_sound: cannon_firing
	shoot_sound_vol:5
	turnSpeed:0.2
	size:32
	recoilOffset: -10
	recoilOutTime: 5
	recoilReturnTime: 20
	canAttackFlyingUnits: false
	image:power.png
	warmup:0.5s
	limitingMinRange:80
[turret_base]
	x: 0
	y: 0
	canShoot:false
	idleDir:0
	limitingAngle:70
	#invisible:true
	# isMainNanoTurret:true
	
	
[projectile_1]
#torpedo
color:#F9E9E2
areaDamage:6500
areaRadius:80
targetGround:true
life: 500
speed: 0
targetSpeed:9
targetSpeedAcceleration:3
targetGroundSpread:35
drawSize: 1
trailEffect: true
image: 炮弹.png
friendlyFire:true
explodeOnEndOfLife: true
buildingDamageMultiplier:2
explodeEffect:largeExplosion
# spawnUnit:tank*5

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true

[movement]
	movementType: LAND
	moveSpeed: 0.6
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.05
	joinsGroupFormations: true
	reverseSpeedPercentage:0.4
	maxTurnSpeed:0.5
	moveSlidingMode :false
	moveIgnoringBody:false

[ai]
	buildPriority:0.6
	useAsAttacker:true
	noneInBaseExtraPriority:0.7
	maxEachBase:7

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T2/两栖运输车/liangqi.ini`

~~~~ini
[core]
	
	name: liangqi
	displayText: 两栖运输车
	displayDescription: -科技等级2 \n -两栖运输车 \n -无攻击能力, 可在水面和陆地移动
	class: CustomUnitMetadata
	price: 1000,population=20,materials=10,pertroleum=10
	maxHp: 5000
	mass: 9000
	# techLevel: 1
	experimental: false
	buildSpeed: 25s
	radius: 14
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:land
	transportSlotsNeeded:4
	fogOfWarSightRange:12
	maxTransportingUnits:6
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true
	

[graphics]
	imageScale: 1
	total_frames: 1
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  Wreck.png
	image_turret: none
	scaleTurretImagesTo:0
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:3
	shadowOffsetY:1
	splastEffect:true

[attack]
	canAttack: false
	canAttackFlyingUnits: false
	canAttackLandUnits:   false
	canAttackUnderwaterUnits: false

	isFixedFiring: false
	turretMultiTargeting: true
	turretTurnSpeed: 1.8
	maxAttackRange: 165
	# turretMultiTargeting:true

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true

[movement]
	movementType: HOVER
	moveSpeed: 0.8
	moveAccelerationSpeed: 0.02
	moveDecelerationSpeed: 0.02
	joinsGroupFormations: true

	maxTurnSpeed:1.5
	moveSlidingMode :false
	moveIgnoringBody:false
	targetHeightDrift:1.0
	targetHeight:1.0
	reverseSpeedPercentage:1

[ai]
	buildPriority:0.1
	noneInBaseExtraPriority:0.1
	maxEachBase:3
	useAsTransport:true

	[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T2/低空RPG步兵/airBack.ini`

~~~~ini
[core]
	name: airBack
	displayText: Engineer BJ2022
	displayText: “RPG”步兵
	displayDescription: -隐蔽性极强-\n使用装填时间极长的RPG对目标进行打击 \n-对低空目标，尤其直升机具有毁灭打击能力
	class: CustomUnitMetadata
	price: 1000,population=10,materials=10,pertroleum=10
	maxHp: 1000
	mass: 3000
	techLevel: 1
	experimental: false
	buildSpeed: 10s
	radius: 10
	isBio: false
	isBuilder:true
	numBitsOnDeath: 5
	hideScorchMark: true
	transportSlotsNeeded:2	
	tags: land
	fogOfWarSightRange:10
	# maxShield:1000
	shieldRegen:0
	startShieldAtZero:true

[graphics]
	imageScale: 0.6
	total_frames: 1
	image:  bj2022ENG.png
	image_wreak: bj2022ENGWreck.png
	image_turret: NONE
	image_shadow: NONE

[attack]
	canAttack: true
	canAttackFlyingUnits: true
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false
	isFixedFiring: true
	turretMultiTargeting: true
	turretSize: 4
	turretTurnSpeed: 2
	maxAttackRange: 280
	shootDelay: 35
[turret_1]
	x:0
	y:0
	turnSpeed:1
	shoot_sound:missile_fire
	delay:1200
	projectile:1
[projectile_1]
	life:3000
	explodeOnEndOfLife:true
	directDamage:10
	areaDamage:90
	mutatorX_ifUnitWithTags:lowAir
	mutatorX_areaDamageMultiplier:10
	speed:0
	targetSpeed:3
	turnSpeed:1
	targetSpeedAcceleration:0.05
	image:pao.png
	trailEffect:true
	trailEffectRate:0.9
	drawSize:0.7
[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true

[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true

[movement]
	movementType: LAND
	moveSpeed: 0.9
	moveAccelerationSpeed: 0.1
	moveDecelerationSpeed: 0.1
	joinsGroupFormations: true
	maxTurnSpeed:1.5
	turnAcceleration: 1
	moveSlidingMode :false
	moveIgnoringBody:false
	moveSlidingDir:  181
	reverseSpeedPercentage:0
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T2/工兵装甲车/gongbing.ini`

~~~~ini
[core]

	name: gongbing
	displayText: 工兵装甲车
	displayDescription: -科技等级2 \n -一门小型机枪, 自卫能力较弱 \n -可修理单位,但不可自修
	class: CustomUnitMetadata
	price: 1000,population=20,materials=8,pertroleum=10
	maxHp: 2000
	mass: 9999
	energyNeedsToRechargeToFull:true
	techLevel: 1
	experimental: false
	buildSpeed: 10s
	radius: 19
	isBio: false
	isBug: false
	isBuilder:true
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:land
	transportSlotsNeeded:3
	fogOfWarSightRange:10
	canRepairUnits:true
	autoRepair:true
	canRepairBuildings:true
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true

[graphics]
	imageScale: 0.5
	total_frames: 1
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  Wreck.png
	image_turret: Turret.png
	scaleTurretImagesTo:2
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:3
	shadowOffsetY:1

[attack]
	canAttack: true
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false

	isFixedFiring: false
	turretMultiTargeting: true
	turretTurnSpeed: 1.7
	maxAttackRange: 80
	shootDelay: 15
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: 0
	y: -5
	projectile:1
	# resourceUsage:pertroleum=0.005
	shoot_sound: gun_fire
	shoot_sound_vol:0.8
	size:5
	canAttackFlyingUnits: false
	image:power.png
	
[projectile_1]
	#torpedo
	directDamage: 2
	life: 100
	speed: 5
	targetSpeed:0
	targetSpeedAcceleration:0.1
	drawSize: 0.4
	image: 炮弹.png
	explodeOnEndOfLife: true
	# spawnUnit:tank*5
[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true

[movement]
	movementType: LAND
	moveSpeed: 1.0
	moveAccelerationSpeed: 0.02
	moveDecelerationSpeed: 0.02
	joinsGroupFormations: true

	maxTurnSpeed:1.8
	moveSlidingMode :false
	moveIgnoringBody:false

[ai]
	buildPriority:0.4
	useAsAttacker:true
	noneInBaseExtraPriority:0.7
	maxEachBase:7

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T2/灰犀牛/huixiniu.ini`

~~~~ini
[core]

	name: huixiniu
	displayText: 灰犀牛重型坦克
	displayDescription: -科技等级2 \n -对地 \n -强大的火炮和强大的装甲
	class: CustomUnitMetadata
	tags:tank_tran
	price: 1500,population=30,materials=10,pertroleum=32
	maxHp: 15000
	mass: 15000
	energyMax:3
	energyDisplayName:弹药
	energyRegen:0.04
	energyNeedsToRechargeToFull:true
	techLevel: 1
	experimental: false
	buildSpeed: 18s
	radius: 19
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:tank,land
	transportSlotsNeeded:6
	fogOfWarSightRange:10
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true

[graphics]
	imageScale: 1.1
	total_frames: 1
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  Wreck.png
	image_turret: Turret.png
	scaleTurretImagesTo:45
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:3
	shadowOffsetY:1

[attack]
	canAttack: true
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false

	isFixedFiring: false
	turretMultiTargeting: true
	turretTurnSpeed: 1.7
	maxAttackRange: 160
	shootDelay: 15
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: 0
	y: -5
    attachedTo:base
	slave:true
	shoot_flame: smoke
	shoot_light: #ffcc00	
	projectile:1
	energyUsage:3
	# resourceUsage:pertroleum=0.005
	shoot_sound: cannon_firing
	shoot_sound_vol:0.8
	size:30
	recoilOffset: -3
	recoilOutTime: 10
	recoilReturnTime: 15
	canAttackFlyingUnits: false
	image:power.png
	warmup:0.5s
[turret_base]
	x: 0
	y: 3
	canShoot:false
	#invisible:true
	# isMainNanoTurret:true


	
[projectile_1]
#torpedo
directDamage: 1750
life: 250
speed: 8
targetSpeed:0
targetSpeedAcceleration:0.1
drawSize: 1
trailEffect: true
image: 炮弹.png
explodeOnEndOfLife: true
# spawnUnit:tank*5
[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true

[movement]
	movementType: LAND
	moveSpeed: 0.7
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.01
	joinsGroupFormations: true

	maxTurnSpeed:0.9
	moveSlidingMode :false
	moveIgnoringBody:false

[ai]
	buildPriority:0.4
	useAsAttacker:true
	noneInBaseExtraPriority:0.7
	maxEachBase:7
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T2/猎手/lieshou.ini`

~~~~ini
[core]

	name: lieshou
	displayText: 猎手坦克歼击车
	displayDescription: -科技等级2 \n -对地 \n -坦克杀手，威力很大的火炮
	class: CustomUnitMetadata
	tags:land,tank
	price: 1800,population=30,materials=10,pertroleum=34
	maxHp: 8000
	mass: 9000
	techLevel: 1
	experimental: false
	buildSpeed: 18s
	radius: 16
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	transportSlotsNeeded:6
	fogOfWarSightRange:10
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true

[graphics]
	imageScale: 1
	total_frames: 1
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  Wreck.png
	image_turret: Turret.png
	scaleTurretImagesTo:32
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:3
	shadowOffsetY:1

[attack]
	canAttack: true
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false

	isFixedFiring: false
	turretMultiTargeting: true
	turretTurnSpeed: 2.2
	maxAttackRange: 190
	turretRotateWithBody:true
	isFixedFiring:true
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: 0
	y: 18.5
    
	shoot_flame: smoke
	shoot_light: #EBE0C4
	projectile:1
	shoot_sound: cannon_firing
	# resourceUsage:pertroleum=0.005
	shoot_sound_vol:1.5
	size:35
	recoilOffset: -1
	recoilOutTime: 10
	recoilReturnTime: 15
	canAttackFlyingUnits: false
	image:power.png
	delay:240
	barrelHeight:-1
	# limitingAngle:5
	# idleDir:0
	
[projectile_1]
#torpedo
color:#F9E9E2
directDamage: 4200
life: 250
speed: 8
targetSpeed:0
targetSpeedAcceleration:0.1
drawSize: 0.3
trailEffect: true
image: 炮弹.png
explodeOnEndOfLife: true
mutatorX_ifUnitWithTags:tank
mutatorX_ifUnitWithoutTags:t3
mutatorX_directDamageMultiplier:2
# spawnUnit:tank*5

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true

[movement]
	movementType: LAND
	moveSpeed: 0.85
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.03
	joinsGroupFormations: true
	reverseSpeedPercentage:0.4
	maxTurnSpeed:0.9
	moveSlidingMode :false
	moveIgnoringBody:false

[ai]
	buildPriority:0.6
	useAsAttacker:true
	noneInBaseExtraPriority:0.7
	maxEachBase:7
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T2/陆地近防炮运载车/toAir.ini`

~~~~ini
[core]
	
	name: toAir
	displayText: 自行式近防炮
	displayDescription: -科技等级2 \n -对空 \n -重型放空近防炮 \n -当面对空军时，进入火力模式可铺设弹幕 \n 常规模式射速较慢
	class: CustomUnitMetadata
	price: 2900,population=35,materials=22,pertroleum=17
	maxHp: 8000
	mass: 8000
	# techLevel: 1
	experimental: false
	buildSpeed: 20s
	radius: 14
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:land
	transportSlotsNeeded:6
	fogOfWarSightRange:16
	maxShield:1000
	startShieldAtZero:true
	shieldRegen:0
	energyMax:200
	energyNeedsToRechargeToFull:true
	energyRegenWhenRecharging:0.5
	energyRegen:0.02

[graphics]
	imageScale: 0.7
	total_frames: 1
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  Wreck.png
	image_turret: Turret_1.png
	scaleTurretImagesTo:25
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:2
	shadowOffsetY:0

[attack]
	canAttack: true
	canAttackFlyingUnits: true
	canAttackLandUnits: false
	canAttackUnderwaterUnits: false
	turretMultiTargeting: true
	turretTurnSpeed: 1.8
	maxAttackRange: 260
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: -3.5
	y: -12
	slave:true
	attachedTo:base
	projectile:1
	shoot_sound: tank_firing
	shoot_sound_vol:0.7
	size:35
	recoilOffset: -1
	shoot_light:yellow
	recoilOutTime: 5
	recoilReturnTime: 5
	canShoot:true
	canAttackFlyingUnits: true
	image:power.png
	delay:6
	energyUsage:1
[turret_2]
	copyFrom:1
	x:3.5
	y:-12
	warmup:3
[turret_base]
	x:0
	y:1
	canShoot:false
	image:Turret_1.png 
[turret_sweep]
	x:0
	y:0
	canShoot:false
	image:SweepTurret1.png
	idleSweepDelay:90
	idleSpin:3
	size:5
	image_drawOffsetX:-1.2
	image_drawOffsetY:1
	slave:true
	attachedTo:base
[turret_sweep_2]
	invisible:true
	copyFrom:sweep
	x:-4
	y:1
	canShoot:false
	image:SweepTurret1.png
	idleSweepDelay:90
	idleSpin:2
	size:5
	image_drawOffsetX:-1.2
	image_drawOffsetY:1
[projectile_1]
	#torpedo
	directDamage:120
	life: 100
	speed: 4
	targetSpeed:0
	targetSpeedAcceleration:0.1
	drawSize: .5
	explodeOnEndOfLife: true
	image:炮弹.png
	lightSize:.5
	lightColor: yellow
	trailEffect:false
	# lightingEffect:true
	disableLeadTargeting:true
[action_pro]
	text:进入火力模式
	description:不可移动,射速得到极大提高,射程稍微提高
	convertTo:toAirPro
	displayType:action
	buildSpeed:3s
	alwaysSinglePress:true
[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true

[movement]
	movementType: LAND
	moveSpeed: .9
	moveAccelerationSpeed: 0.005
	moveDecelerationSpeed: 0.02
	joinsGroupFormations: true
	reverseSpeedPercentage:1

	maxTurnSpeed:0.8
	moveSlidingMode :false
	moveIgnoringBody:false

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T2/陆地近防炮运载车/toAirPro.ini`

~~~~ini
[core]
	
	name: toAirPro
	displayText: 自行式近防炮-火力模式
	displayDescription: -科技等级2 \n -对空 \n -重型放空近防炮 \n -当面对空军时，可铺设弹幕,快速消耗弹药 \n 但不能移动,回到常规模式可移动
	class: CustomUnitMetadata
	price: 2000,population=30,materials=30,pertroleum=30
	maxHp: 8000
	mass: 8000
	# techLevel: 1
	experimental: false
	buildSpeed: 20s
	radius: 14
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:land
	transportSlotsNeeded:6
	fogOfWarSightRange:16
	maxShield:1000
	startShieldAtZero:true
	shieldRegen:0
	energyMax:2000
	energyNeedsToRechargeToFull:true
	energyRegenWhenRecharging:2.5
	energyRegen:0.1

[graphics]
	imageScale: 0.7
	total_frames: 1
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  Wreck.png
	image_turret: Turret_1.png
	scaleTurretImagesTo:25
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:2
	shadowOffsetY:0

[attack]
	canAttack: true
	canAttackFlyingUnits: true
	canAttackLandUnits: false
	canAttackUnderwaterUnits: false
	turretMultiTargeting: true
	turretTurnSpeed: 2.8
	maxAttackRange: 300
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: -3.5
	y: -12
	slave:true
	attachedTo:base
	projectile:1
	shoot_sound: tank_firing
	shoot_sound_vol:0.7
	size:35
	recoilOffset: -1
	# shoot_light:yellow
	recoilOutTime: 5
	recoilReturnTime: 5
	canShoot:true
	canAttackFlyingUnits: true
	image:power.png
	delay:2.5
	energyUsage:2
[turret_2]
	copyFrom:1
	x:3.5
	y:-12
	warmup:0.5
[turret_3]
	copyFrom:1
	x:2.5
	y:-14
	invisible:true
	warmup:1.5
[turret_4]
	copyFrom:3
	x:-2.5
	y:-14
[turret_base]
	x:0
	y:1
	canShoot:false
	image:Turret_1.png
	
[turret_sweep]
	x:0
	y:0
	canShoot:false
	image:SweepTurret1.png
	idleSweepDelay:90
	idleSpin:4
	size:5
	image_drawOffsetX:-1.2
	image_drawOffsetY:1
	slave:true
	attachedTo:base
[turret_sweep_2]
invisible:true
	copyFrom:sweep
	x:-4
	y:1
	canShoot:false
	image:SweepTurret1.png
	idleSweepDelay:90
	idleSpin:4
	size:5
	image_drawOffsetX:-1.2
	image_drawOffsetY:1
[projectile_1]
	#torpedo
	directDamage:120
	life: 100
	speed: 4
	targetSpeed:0
	targetSpeedAcceleration:0.1
	drawSize: .5
	explodeOnEndOfLife: true
	image:炮弹.png
	lightSize:.3
	lightColor: yellow
	trailEffect:false
	# lightingEffect:true
	disableLeadTargeting:true
[action_pro]
	text:退出火力模式
	description:可移动,射速和射程降低到常规
	convertTo:toAir
	displayType:action
	buildSpeed:3s
	alwaysSinglePress:true

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true

[movement]
	movementType: none
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	joinsGroupFormations: true

	maxTurnSpeed:0
	moveSlidingMode :false
	moveIgnoringBody:false

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T3/弹射轨道炮车/tanshe.ini`

~~~~ini
[core]
	
	name: tanshe
	displayText: 超远程轨道炮车
	displayDescription: -科技等级3 \n -不能自主攻击,反单兵,弹药易被气盾阻挡 \n -发射弹速和威力都非常大的动能炮弹,容易被高科技装备拦截 \n -架起后获得超远距离打击,但无法移动 \n -小范围范围伤害
	class: CustomUnitMetadata
	price: 3500,population=60,materials=50,pertroleum=50
	maxHp: 4000
	mass: 9000
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true
	# techLevel: 1
	experimental: false
	techLevel: 2
	buildSpeed: 40s
	radius: 25
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:land,t3
	transportSlotsNeeded:6
	fogOfWarSightRange:12
	energyMax:1

[graphics]
	imageScale: 1.4
	total_frames: 1
	teamColoringMode:disabled
	image: Bodys.png
	image_wreak:  Wreck.png
	image_turret: Turret.png
	scaleTurretImagesTo:45
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:3
	shadowOffsetY:1

[attack]
	canAttack: true
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false
	turretMultiTargeting: true
	turretTurnSpeed: 1.8
	# maxAttackRange: 1000
	isFixedFiring:true
	# disablePassiveTargeting:true
	# stopTargetingAfterFiring:true
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: 0
	y: -5
	shoot_light: #f6f6f6f3
	projectile:1
	shoot_sound: large_gun_fire1

	shoot_sound_vol:1
	size:47
	recoilOffset: -1
	recoilOutTime: 5
	recoilReturnTime: 5
	canAttackFlyingUnits: true
	image:power.png
	delay:20s
	warmup:155
	limitingRange:450
	limitingMinRange:100
	# chargeEffectImage:sharp1.png

	
[projectile_1]
#torpedo
	directDamage:10000
	areaDamage: 5000
	life: 500
	speed: 30
	targetSpeed:0
	targetSpeedAcceleration:0.1
	drawSize: 5
	trailEffect: true
	explodeOnEndOfLife: true
	color: #cee7f0b3
	lightSize:8
	lightColor: #d0d688c5
	# lightingEffect:true
	largeHitEffect:true
	# spawnUnit:tank*5
	drawType:5
	trailEffectRate:0.5
	explodeEffectOnShield:small
	shieldDamageMultiplier:0.1


[action_buzhi]
	text:架起模式
	convertTo:tanshe2
	canPlayerCancel:true
	displayType:action
	buildSpeed:3s
	highPriorityQueue:true
	whenBuilding_cannotMove:true
	
[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true

# [hiddenAction_sheildOut]

# 	autoTrigger:if distanceBetween(self, "qidunSet") > 100
# 	addResources:shield=-200

[movement]
	movementType: LAND
	moveSpeed: 0.5
	
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.02
	joinsGroupFormations: true

	maxTurnSpeed:0.8
	moveSlidingMode :false
	moveIgnoringBody:false

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T3/弹射轨道炮车/tanshe2.ini`

~~~~ini
[core]
	
	name: tanshe2
	displayText: 超远程轨道炮车-架起模式
	displayDescription: -科技等级3 \n -不能自主攻击,反单兵,弹药易被气盾阻挡 \n -发射弹速和威力都非常大的动能弹,容易被高科技装备拦截 \n -超远距离打击,收起后可移动 \n -小范围范围伤害
	class: CustomUnitMetadata
	price: 3500,population=80,materials=70,pertroleum=50
	maxHp: 4000
	mass: 999999
	# techLevel: 1
	experimental: false
	buildSpeed: 40s
	radius: 25
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:land,t3
	transportSlotsNeeded:6
	fogOfWarSightRange:12
	energyMax:1
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true

[graphics]
	imageScale: 1.4
	total_frames: 1
	teamColoringMode:disabled
	image: Bodys.png
	image_wreak:  Wreck.png
	image_turret: Turret.png
	scaleTurretImagesTo:45
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:3
	shadowOffsetY:1

[attack]
	canAttack: true
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false

	isFixedFiring: false
	turretMultiTargeting: true
	turretTurnSpeed: 1.8
	# maxAttackRange: 1000
	# isFixedFiring:true
	# disablePassiveTargeting:true
	# stopTargetingAfterFiring:true
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: 0
	y: -5
	idleDir:0
	limitingAngle:9
	shoot_light: #f6f6f6f3
	projectile:1
	shoot_sound: large_gun_fire1
	turnSpeed:0.5	
	shoot_sound_vol:1
	size:47
	recoilOffset: -1
	recoilOutTime: 5
	recoilReturnTime: 5
	canAttackFlyingUnits: true
	image:power.png
	delay:20s
	warmup:155
	limitingRange:1600
	limitingMinRange:400
	# chargeEffectImage:sharp1.png

	
[projectile_1]
#torpedo
	directDamage:10000
	areaDamage: 5000
	life: 500
	speed: 30
	targetSpeed:0
	targetSpeedAcceleration:0.1
	drawSize: 5
	trailEffect: true
	explodeOnEndOfLife: true
	color: #cee7f0b3
	lightSize:8
	lightColor: #d0d688c5
	# lightingEffect:true
	largeHitEffect:true
	# spawnUnit:tank*5
	drawType:5
	trailEffectRate:0.5
	explodeEffectOnShield:small
	shieldDamageMultiplier:0.1


[action_shouqi]
	text:机动模式
	convertTo:tanshe
	canPlayerCancel:true
	displayType:action
	buildSpeed:3s
	highPriorityQueue:true
[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
[movement]
	movementType: LAND
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	joinsGroupFormations: true

	maxTurnSpeed:0
	moveSlidingMode :false
	moveIgnoringBody:false

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3
	upgradedFrom:tanshe
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T3/弹射轨道炮车/tanshebug.ini`

~~~~ini
[core]
	
	name: tansheBug
	displayText: 极霸
	displayDescription: -科技等级3 \n -不能自主攻击,反单兵,弹药易被气盾阻挡 \n -发射弹速和威力都非常大的动能炮弹,容易被高科技装备拦截 \n -架起后获得超远距离打击,但无法移动 \n -小范围范围伤害
	class: CustomUnitMetadata
	price: 3,population=60,materials=50,pertroleum=50
	maxHp: 10000
	mass: 90000
	# maxShield:1000
	# shieldRegen:0
	# startShieldAtZero:true
	# techLevel: 1
	experimental: false
	techLevel: 2
	buildSpeed: 40s
	radius: 35
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:land,t3
	transportSlotsNeeded:6
	fogOfWarSightRange:12
	energyMax:1

[graphics]
	imageScale: 2
	total_frames: 1
	teamColoringMode:disabled
	image: Bodys.png
	image_wreak:  Wreck.png
	image_turret: Turret.png
	scaleTurretImagesTo:45
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:3
	shadowOffsetY:1

[attack]
	canAttack: true
	canAttackFlyingUnits: true
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false
	turretMultiTargeting: true
	turretTurnSpeed: 18
	# maxAttackRange: 0
	# isFixedFiring:true
	# disablePassiveTargeting:true
	# stopTargetingAfterFiring:true
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: 0
	y: -5
	shoot_light: #f6f6f6f3
	projectile:1
	shoot_sound: large_gun_fire1

	shoot_sound_vol:1
	size:47
	recoilOffset: -1
	recoilOutTime: 5
	recoilReturnTime: 5
	canAttackFlyingUnits: true
	image:power.png
	delay:200
	warmup:1
	limitingRange:3000
	limitingMinRange:1
	# chargeEffectImage:sharp1.png

	
[projectile_1]
#torpedo
	directDamage:5000000
	areaDamage: 5000000
	life: 500
	speed: 30
	targetSpeed:0
	targetSpeedAcceleration:0.1
	drawSize: 5
	trailEffect: true
	explodeOnEndOfLife: true
	color: #cee7f0b3
	lightSize:8
	lightColor: #d0d688c5
	# lightingEffect:true
	largeHitEffect:true
	# spawnUnit:tank*5
	drawType:5
	trailEffectRate:0.5
	explodeEffectOnShield:small
	shieldDamageMultiplier:0.1


[action_buzhi]
	text:架起模式
	convertTo:tanshe2
	canPlayerCancel:true
	displayType:action
	buildSpeed:30000s
	highPriorityQueue:true
	whenBuilding_cannotMove:true
	
[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true

# [hiddenAction_sheildOut]

# 	autoTrigger:if distanceBetween(self, "qidunSet") > 100
# 	addResources:shield=-200

[movement]
	movementType: AIR
	moveSpeed: 32
	
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.01
	joinsGroupFormations: true

	maxTurnSpeed:100
	moveSlidingMode :false
	moveIgnoringBody:false

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T3/气盾生成器运载车/qidun.ini`

~~~~ini
[core]

	name: qidun
	displayText: 气盾生成器运载车
	displayDescription: -科技等级3 \n -无自卫能力,拥有气盾,布置时可在周边单位生成一个气盾 \n -防御动能弹以及远程武器有奇效
	class: CustomUnitMetadata
	price: 3200,population=60,materials=50,pertroleum=30
	maxHp: 5000
	mass: 9999
	energyNeedsToRechargeToFull:true
	techLevel: 2
	maxShield:500
	shieldRegen:0.02
	experimental: false
	buildSpeed: 10s
	radius: 19
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:land
	transportSlotsNeeded:3
	fogOfWarSightRange:12
	energyMax:30
	energyRegen:0.008

[graphics]
	imageScale: 0.5
	total_frames: 1
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  Wreck.png
	image_turret: Turret.png
	scaleTurretImagesTo:40
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:3
	shadowOffsetY:1

[attack]
	canAttack: false
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false

	isFixedFiring: false
	turretMultiTargeting: true
	turretTurnSpeed: 1.7
	maxAttackRange: 0
	shootDelay: 15
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: 0
	y: 0
	projectile:1
	# resourceUsage:pertroleum=0.005
	shoot_sound: gun_fire
	shoot_sound_vol:0.8
	size:5
	canAttackFlyingUnits: false
	image:sharp1.png
	idleSweepDelay:90
	idleSpin:4
	
[projectile_1]
	#torpedo
	directDamage: 20
	life: 100
	speed: 5
	targetSpeed:0
	targetSpeedAcceleration:0.1
	drawSize: 0.4
	image: 炮弹.png
	explodeOnEndOfLife: true
	# spawnUnit:tank*5
[action_set]
	text:装载模式
	description:-给周边单位添加一个临时护盾，消耗能量\n-当多个该单位存在时可以多次给附近单位刷盾\n-自身不能移动且极其脆弱\n-注意：若受到攻击至自身盾破裂，将退出装载模式\n-能量耗尽自动变为机动模式
	ai_isHighPriority:true
	isLocked:if self.energy < 20
	isLockedMessage:能量不足,不能开启护盾
	displayType:action
	buildSpeed:3s
	convertTo:qidunSet
	canPlayerCancel:true
	addResources:shield=500

[hiddenAction_sheild]
	# autoTrigger:if numberOfUnitsInTeam(lessThan=1, withinRange=200)
	# isLocked:if self.shield() > 0
	# spawnUnits:tank
[movement]
	movementType: LAND
	moveSpeed: 1.0
	moveAccelerationSpeed: 0.02
	moveDecelerationSpeed: 0.02
	joinsGroupFormations: true

	maxTurnSpeed:1.8
	moveSlidingMode :false
	moveIgnoringBody:false

[ai]
	buildPriority:0.4
	useAsAttacker:true
	noneInBaseExtraPriority:0.7
	maxEachBase:7
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T3/气盾生成器运载车/qidunSet.ini`

~~~~ini
[core]

	name: qidunSet
	displayText: 气盾生成器运载车-装载模式
	displayDescription: -科技等级3 \n -无自卫能力,拥有气盾,给周边单位生成一个气盾,不可移动 \n -防御动能弹以及远程武器有奇效 \n注意！若受到伤害至盾破裂则立即退出装载模式
	class: CustomUnitMetadata
	price: 3200,population=80,materials=70,pertroleum=40
	maxHp: 4000
	mass: 9999999
	techLevel: 2
	maxShield:500
	shieldRenderRadius:100
	shieldRegen:0
	experimental: false
	buildSpeed: 10s
	radius: 19
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:land,shield
	transportSlotsNeeded:3
	fogOfWarSightRange:12
	energyMax:30
	energyRegen:-0.009

[graphics]
	imageScale: 0.5
	total_frames: 1
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  Wreck.png
	image_turret: Turret.png
	scaleTurretImagesTo:80
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:3
	shadowOffsetY:1

[attack]
	canAttack: false
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false

	isFixedFiring: false
	turretMultiTargeting: true
	turretTurnSpeed: 1.7
	maxAttackRange: 0
	shootDelay: 15
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: 0
	y: 0
	projectile:1
	# resourceUsage:pertroleum=0.005
	shoot_sound: gun_fire
	shoot_sound_vol:0.8
	size:5
	canAttackFlyingUnits: false
	idleSweepSpeed:0.5
	image:sharp1.png
	idleSweepDelay:90
	idleSpin:5
	
[projectile_1]
	#torpedo
	directDamage: 20
	life: 100
	speed: 5
	targetSpeed:0
	targetSpeedAcceleration:0.1
	drawSize: 0.4
	image: 炮弹.png
	explodeOnEndOfLife: true
	# spawnUnit:tank*5
[action_ca]
	text:机动模式
	description:-可以移动,消耗一定能量给自身添加一个护盾\n-但不能给周边单位生成气盾
	displayType:action
	buildSpeed:2s
	convertTo:qidun
	canPlayerCancel:true
	addEnergy:-10
[hiddenAction_sheild]
	autoTrigger:if numberOfUnitsInTeam(withTag='shield', greaterThan=1, withinRange=100)
	isLocked:if self.shield() > 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
[hiddenAction_能量耗尽]
	autoTrigger:if self.energy == 0
	convertTo:qidun
[hiddenAction_受到攻击]
	autoTrigger:if self.self.shield() <= 0
	convertTo:qidun
[movement]
	movementType: NONE
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	joinsGroupFormations: true

	maxTurnSpeed:0
	moveSlidingMode :false
	moveIgnoringBody:false

[ai]
	buildPriority:0.4
	useAsAttacker:true
	noneInBaseExtraPriority:0.7
	maxEachBase:7
	upgradedFrom:qidun
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T3/磁暴步兵/cibao.ini`

~~~~ini
[core]
	
	name: cibao
	displayText: 磁暴步兵车
	displayDescription: -科技等级3 \n -对地对空 \n -轻型自行电磁炮台 \n -擅长防守反击, 持续输出能力强悍, 较为脆弱 \n -AOE伤害
	class: CustomUnitMetadata
	price: 2750,population=50,materials=40,pertroleum=40
	maxHp: 850
	mass: 2000
	# techLevel: 1
	experimental: false
	buildSpeed: 25s
	radius: 14
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:land,t3
	transportSlotsNeeded:6
	fogOfWarSightRange:12
	maxShield:1000
	startShieldAtZero:true
	shieldRegen:0
	

[graphics]
	imageScale: 0.8
	total_frames: 1
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  Wreck.png
	image_turret: Turret.png
	scaleTurretImagesTo:25
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:2
	shadowOffsetY:0

[attack]
	canAttack: true
	canAttackFlyingUnits: true
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false

	isFixedFiring: false
	turretMultiTargeting: true
	turretTurnSpeed: 1.8
	maxAttackRange: 150
	# turretMultiTargeting:true
	isFixedFiring:true
[turret_1]
#120mmcannon
	x: 0
	y: -5
	shoot_light: #97edfa
	projectile:1
	shoot_sound: lighting_burst
	shoot_sound_vol:0.3
	size:25
	recoilOffset: -1
	recoilOutTime: 5
	recoilReturnTime: 5
	canAttackFlyingUnits: true
	image:power.png
	delay:165
	warmup:45
	chargeEffectImage:sharp1.png
	
[projectile_1]
	#torpedo
	directDamage:10
	areaDamage: 390
	life: 10
	speed: 8
	targetSpeed:0
	targetSpeedAcceleration:0.1
	drawSize: 20
	trailEffect: true
	explodeOnEndOfLife: true
	instant:true
	color: #00caf2
	lightSize:5
	lightColor: #00bbc5
	# lightingEffect:true
	laserEffect:true
	buildingDamageMultiplier:0.5
	areaDamageNoFalloff:true
	# spawnUnit:tank*5
	shieldDefectionMultiplier:0.3

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true

[movement]
	movementType: LAND
	moveSpeed: 0.6
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.02
	joinsGroupFormations: true

	maxTurnSpeed:1.2
	moveSlidingMode :false
	moveIgnoringBody:false

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T4/蜂巢/beeHome.ini`

~~~~ini
[core]
	
	name: beeHome
	displayText: 蜂巢
	displayDescription: -科技等级4  \n -发射蜂群无人机战斗群协同作战,自身无攻击能力  \n 总共可携带八组蜂群无人机,每组5个 \n当有蜂群无人机被摧毁时,可手动消耗资源进行装填
	class: CustomUnitMetadata
	price: 4100,population=50,materials=100,pertroleum=90
	maxHp: 1100
	mass: 8000
	techLevel: 3
	experimental: false
	buildSpeed: 60s
	radius: 20
	isBio: false
	isBug: false
	numBitsOnDeath: 10
	hideScorchMark: false
	tags:land, beeHome
	transportSlotsNeeded:6
	fogOfWarSightRange:16
	maxShield:1000
	startShieldAtZero:true
	shieldRegen:0
	energyNeedsToRechargeToFull:true
	maxTransportingUnits:8
	transportUnitsRequireTag:bee
	transportUnitsKeepBuiltUnits:true
	transportUnitsHealBy:0.1
	transportUnitsAddUnloadOption:false
	transportUnitsBlockAirAndWaterUnits:false
	experimental:true
	borrowResourcesWhileAlive:beeHomeCount=-1

[canBuild_1]
	name:bee
	isLocked:if self.resource(type="beeHomeCount")*8==self.resource(type="beeCount") or self.transportingCount(equalTo=8) or self.transportingCount(greaterThan=8)
	isLockedMessage:蜂群数量达到目前上限,请建造更多蜂巢!\n或该蜂巢已满,请在其他蜂巢建造!
	price:3000,population=0,materials=20,pertroleum=20,beeCount=-1
	addResources:beeCount=-1
[graphics]
	imageScale: 0.9
	total_frames: 1
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  Wreck.png
	image_turret: Turret_1.png
	scaleTurretImagesTo:40
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:2
	shadowOffsetY:0

[attack]
	canAttack: true
	canAttackFlyingUnits: true
	canAttackLandUnits: true
	canAttackUnderwaterUnits: false
	turretMultiTargeting: true
	turretTurnSpeed: 1.8
	maxAttackRange: 350
	
	# turretMultiTargeting:true
# [turret_1]
# #120mmcannon
# 	x: -5
# 	y: -14
# 	slave:true
# 	attachedTo:base
# 	projectile:1
# 	shoot_sound: tank_firing
# 	shoot_sound_vol:0.7
# 	size:35
# 	recoilOffset: -1
# 	shoot_light:yellow
# 	recoilOutTime: 5
# 	recoilReturnTime: 5
# 	canShoot:true
# 	canAttackFlyingUnits: true
# 	image:power.png
# 	delay:6
# 	energyUsage:1

[turret_base]
	x:0
	y:5
	canShoot:false
	image:Turret_1.png 
[turret_beePort]
	x:0
	y:2
	canShoot:true
	image:SweepTurret1.png
	# idleSweepDelay:90
	# idleSpin:3
	size:5
	image_drawOffsetX:-1.2
	image_drawOffsetY:1
	slave:true
	attachedTo:base
	projectile:1
	shoot_sound:missile_fire
	shoot_sound_vol:0.7
	delay:220
	canAttackCondition:if self.transportingCount(greaterThan=0) and not self.transportingUnitWithTags(includes='beeback')
	# and self.resource(type='beeHomeCount')<self.resource(type=beeCount)
[projectile_1]
	#torpedo
	directDamage:0
	life: 100
	speed: 5
	targetSpeed:0
	targetSpeedAcceleration:0.1
	drawSize: .5
	explodeOnEndOfLife: true
	color:black
	image:beeH.png
	lightSize:.5
	lightColor: yellow
	trailEffect:true
	leadTargetingSpeedCalculation:1
	# ballistic:true
	# ballistic_delaymove_height:1
	# ballistic_height:30
	targetGround:true
	targetGroundSpread:2
	initialUnguidedSpeedHeight:1
	initialUnguidedSpeedY:-1
	unloadUpToXUnitsFromSource:1

[hiddenAction_beeBase]
	autoTriggerOnEvent:created
	addUnitsIntoTransport:beeT*8
[action_pro]
	text:手动部署
	description:手动部署蜂群
	displayType:action
	buildSpeed:3s
	alwaysSinglePress:true
	fireTurretXAtGround:beePort
	buildSpeed:2s
	allowMultipleInQueue:false
	isLocked:if self.transportingCount(lessThan=1)
	# isLockedAlt:if self.transportingUnitWithTags(includes='beeback') and not self.transportingUnitWithTags(includes='bee')
	isLockedMessage:所有可用蜂群已全部出动
[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
# [hiddenAction_为运载的单位充能]
# 	autoTrigger:if self.hp() > 0
# 	takeResources:energy=-3
# 	takeResources_includeParent:true
# 	showMessageToPlayer:充能中。。
# 	takeResources_maxUnits:-100

[hiddenAction_装未满]
	autoTrigger:if self.transportingCount(lessThan=8)
	convertTo:beeHomeNoFull
[movement]
	movementType: LAND
	moveSpeed: .9
	moveAccelerationSpeed: 0.005
	moveDecelerationSpeed: 0.02
	joinsGroupFormations: true

	maxTurnSpeed:1
	moveSlidingMode :false
	moveIgnoringBody:false

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3

# 将运载的单位作为附属单位
[attachment_0]
	isVisible:false

	x:0
	y:0
	idleDir: 0
	isUnselectable: true
	canAttack: false
	addTransportedUnits: true
	setDrawLayerOnBottom:true
	deattachIfWantingToMove:true
	keepAliveWhenParentDies:false
	canBeAttackedAndDamaged:false

[attachment_1]
	isVisible:false

	x:0
	y:0
	idleDir: 0
	isUnselectable: true
	canAttack: false
	addTransportedUnits: true
	setDrawLayerOnBottom:true
	deattachIfWantingToMove:true
	keepAliveWhenParentDies:false
	canBeAttackedAndDamaged:false

[attachment_2]
	isVisible:false

	x:0
	y:0
	idleDir: 0
	isUnselectable: true
	canAttack: false
	addTransportedUnits: true
	setDrawLayerOnBottom:true
	deattachIfWantingToMove:true
	keepAliveWhenParentDies:false
	canBeAttackedAndDamaged:false

[attachment_3]
	isVisible:false

	x:0
	y:0
	idleDir: 0
	isUnselectable: true
	canAttack: false
	addTransportedUnits: true
	setDrawLayerOnBottom:true
	deattachIfWantingToMove:true
	keepAliveWhenParentDies:false
	canBeAttackedAndDamaged:false

[attachment_4]
	isVisible:false

	x:0
	y:0
	idleDir: 0
	isUnselectable: true
	canAttack: false
	addTransportedUnits: true
	setDrawLayerOnBottom:true
	deattachIfWantingToMove:true
	keepAliveWhenParentDies:false
	canBeAttackedAndDamaged:false

[attachment_5]
	isVisible:false

	x:0
	y:0
	idleDir: 0
	isUnselectable: true
	canAttack: false
	addTransportedUnits: true
	setDrawLayerOnBottom:true
	deattachIfWantingToMove:true
	keepAliveWhenParentDies:false
	canBeAttackedAndDamaged:false

[attachment_6]
	isVisible:false

	x:0
	y:0
	idleDir: 0
	isUnselectable: true
	canAttack: false
	addTransportedUnits: true
	setDrawLayerOnBottom:true
	deattachIfWantingToMove:true
	keepAliveWhenParentDies:false
	canBeAttackedAndDamaged:false

[attachment_7]
	isVisible:false

	x:0
	y:0
	idleDir: 0
	isUnselectable: true
	canAttack: false
	addTransportedUnits: true
	setDrawLayerOnBottom:true
	deattachIfWantingToMove:true
	keepAliveWhenParentDies:false
	canBeAttackedAndDamaged:false
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T4/蜂巢/beeHomeNoFull.ini`

~~~~ini
[core]
	
	name: beeHomeNoFull
	showInEditor:false
	displayText: 蜂巢
	displayDescription: -科技等级4  \n -发射蜂群无人机战斗群协同作战,自身无攻击能力  \n 总共可携带八组蜂群无人机,每组5个 \n当有蜂群无人机被摧毁时,可手动消耗资源进行装填
	class: CustomUnitMetadata
	price: 4100,population=50,materials=100,pertroleum=90
	maxHp: 1100
	mass: 8000
	techLevel: 3
	experimental: false
	buildSpeed: 60s
	radius: 20
	isBio: false
	isBug: false
	numBitsOnDeath: 10
	hideScorchMark: false
	tags:land, beeHomeNoFull
	transportSlotsNeeded:6
	fogOfWarSightRange:16
	maxShield:1000
	startShieldAtZero:true
	shieldRegen:0
	energyNeedsToRechargeToFull:true
	maxTransportingUnits:8
	transportUnitsRequireTag:bee
	transportUnitsKeepBuiltUnits:true
	transportUnitsHealBy:0.1
	transportUnitsAddUnloadOption:false
	transportUnitsBlockAirAndWaterUnits:false
	experimental:true
	borrowResourcesWhileAlive:beeHomeCount=-1

[canBuild_1]
	name:bee
	isLocked:if self.resource(type="beeHomeCount")*8==self.resource(type="beeCount") or self.transportingCount(equalTo=8) or self.transportingCount(greaterThan=8)
	isLockedMessage:蜂群数量达到目前上限,请建造更多蜂巢!\n或该蜂巢已满,请在其他蜂巢建造!
	price:3000,population=0,materials=20,pertroleum=20,beeCount=-1
	addResources:beeCount=-1
[graphics]
	imageScale: 0.9
	total_frames: 1
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  Wreck.png
	image_turret: Turret_1.png
	scaleTurretImagesTo:40
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:2
	shadowOffsetY:0

[attack]
	canAttack: true
	canAttackFlyingUnits: true
	canAttackLandUnits: true
	canAttackUnderwaterUnits: false
	turretMultiTargeting: true
	turretTurnSpeed: 1.8
	maxAttackRange: 350
	
	# turretMultiTargeting:true
# [turret_1]
# #120mmcannon
# 	x: -5
# 	y: -14
# 	slave:true
# 	attachedTo:base
# 	projectile:1
# 	shoot_sound: tank_firing
# 	shoot_sound_vol:0.7
# 	size:35
# 	recoilOffset: -1
# 	shoot_light:yellow
# 	recoilOutTime: 5
# 	recoilReturnTime: 5
# 	canShoot:true
# 	canAttackFlyingUnits: true
# 	image:power.png
# 	delay:6
# 	energyUsage:1

[turret_base]
	x:0
	y:5
	canShoot:false
	image:Turret_1.png 
[turret_beePort]
	x:0
	y:2
	canShoot:true
	image:SweepTurret1.png
	# idleSweepDelay:90
	# idleSpin:3
	size:5
	image_drawOffsetX:-1.2
	image_drawOffsetY:1
	slave:true
	attachedTo:base
	projectile:1
	shoot_sound:missile_fire
	shoot_sound_vol:0.7
	delay:220
	canAttackCondition:if self.transportingCount(greaterThan=0) and not self.transportingUnitWithTags(includes='beeback')
	# and self.resource(type='beeHomeCount')<self.resource(type=beeCount)
[projectile_1]
	#torpedo
	directDamage:0
	life: 100
	speed: 5
	targetSpeed:0
	targetSpeedAcceleration:0.1
	drawSize: .5
	explodeOnEndOfLife: true
	color:black
	image:beeH.png
	lightSize:.5
	lightColor: yellow
	trailEffect:true
	leadTargetingSpeedCalculation:1
	# ballistic:true
	# ballistic_delaymove_height:1
	# ballistic_height:30
	targetGround:true
	targetGroundSpread:2
	initialUnguidedSpeedHeight:1
	initialUnguidedSpeedY:-1
	unloadUpToXUnitsFromSource:1

# [hiddenAction_beeBase]
# 	autoTriggerOnEvent:created
# 	addUnitsIntoTransport:bee*8
[action_pro]
	text:手动部署
	description:手动部署蜂群
	displayType:action
	buildSpeed:3s
	alwaysSinglePress:true
	fireTurretXAtGround:beePort
	buildSpeed:2s
	allowMultipleInQueue:false
	isLocked:if self.transportingCount(lessThan=1)
	# isLockedAlt:if self.transportingUnitWithTags(includes='beeback') and not self.transportingUnitWithTags(includes='bee')
	isLockedMessage:所有可用蜂群已全部出动
[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
# [hiddenAction_为运载的单位充能]
# 	autoTrigger:if self.hp() > 0
# 	takeResources:energy=-3
# 	takeResources_includeParent:true
# 	showMessageToPlayer:充能中。。
# 	takeResources_maxUnits:-100
[hiddenAction_装载满]
	autoTrigger:if self.transportingCount(equalTo=8)
	convertTo:beeHome
[movement]
	movementType: LAND
	moveSpeed: .9
	moveAccelerationSpeed: 0.005
	moveDecelerationSpeed: 0.02
	joinsGroupFormations: true

	maxTurnSpeed:1
	moveSlidingMode :false
	moveIgnoringBody:false

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3
	upgradedFrom:beeHome


# 将运载的单位作为附属单位
[attachment_0]
	isVisible:false

	x:0
	y:0
	idleDir: 0
	isUnselectable: true
	canAttack: false
	addTransportedUnits: true
	setDrawLayerOnBottom:true
	deattachIfWantingToMove:true
	keepAliveWhenParentDies:false
	canBeAttackedAndDamaged:false

[attachment_1]
	isVisible:false

	x:0
	y:0
	idleDir: 0
	isUnselectable: true
	canAttack: false
	addTransportedUnits: true
	setDrawLayerOnBottom:true
	deattachIfWantingToMove:true
	keepAliveWhenParentDies:false
	canBeAttackedAndDamaged:false

[attachment_2]
	isVisible:false

	x:0
	y:0
	idleDir: 0
	isUnselectable: true
	canAttack: false
	addTransportedUnits: true
	setDrawLayerOnBottom:true
	deattachIfWantingToMove:true
	keepAliveWhenParentDies:false
	canBeAttackedAndDamaged:false

[attachment_3]
	isVisible:false

	x:0
	y:0
	idleDir: 0
	isUnselectable: true
	canAttack: false
	addTransportedUnits: true
	setDrawLayerOnBottom:true
	deattachIfWantingToMove:true
	keepAliveWhenParentDies:false
	canBeAttackedAndDamaged:false

[attachment_4]
	isVisible:false

	x:0
	y:0
	idleDir: 0
	isUnselectable: true
	canAttack: false
	addTransportedUnits: true
	setDrawLayerOnBottom:true
	deattachIfWantingToMove:true
	keepAliveWhenParentDies:false
	canBeAttackedAndDamaged:false

[attachment_5]
	isVisible:false

	x:0
	y:0
	idleDir: 0
	isUnselectable: true
	canAttack: false
	addTransportedUnits: true
	setDrawLayerOnBottom:true
	deattachIfWantingToMove:true
	keepAliveWhenParentDies:false
	canBeAttackedAndDamaged:false

[attachment_6]
	isVisible:false

	x:0
	y:0
	idleDir: 0
	isUnselectable: true
	canAttack: false
	addTransportedUnits: true
	setDrawLayerOnBottom:true
	deattachIfWantingToMove:true
	keepAliveWhenParentDies:false
	canBeAttackedAndDamaged:false

[attachment_7]
	isVisible:false

	x:0
	y:0
	idleDir: 0
	isUnselectable: true
	canAttack: false
	addTransportedUnits: true
	setDrawLayerOnBottom:true
	deattachIfWantingToMove:true
	keepAliveWhenParentDies:false
	canBeAttackedAndDamaged:false
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T4/蜂巢/蜂群无人机/bee.ini`

~~~~ini

[core]
name: bee
class: CustomUnitMetadata
price: 800
maxHp: 20
mass: 500
displayText: “蜂群”无人机-战斗群
displayDescription: -无人机战斗群 \n非常灵活,火力一般,但数量可观\n拥有较弱的装甲,落单后会自杀式攻击
techLevel: 1
tags: bee,air
buildSpeed: 6s
availableInDemo: true
radius: 13
displayRadius: 13
fogOfWarSightRange: 20
isBio: false
energyMax:100

builtFrom_1_name: commandCenter
builtFrom_1_pos:  2

builtFrom_2_name: landFactory
builtFrom_2_pos:  1.1
borrowResourcesWhileAlive:beeCount=-1


[graphics]
    total_frames: 1
    image:        base1.png
    image_wreak:  base_dead.png
    image_turret: beeH.png
    scaleImagesTo: 10
    scaleTurretImagesTo: 20
    lock_body_rotation_with_main_turret: true
    #AUTO
    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1
    splastEffect: true
    #dustEffect: true
    movementEffect: CUSTOM:scoutTrail
    movementEffectRate: 14


[attack]
    canAttack: true
    canAttackFlyingUnits: true
    canAttackLandUnits:   true
    canAttackUnderwaterUnits: false
    turretSize: 5
    turretTurnSpeed: 3
    maxAttackRange: 80
    shootDelay: 30

[turret_1]
    invisible: true
    x: 0
    y: 0

    projectile: 1
    size: 7
    turnSpeed: 4

    shoot_sound:tank_firing
    shoot_sound_vol:0.5
    shoot_flame:small
    shoot_light:#FFccCCEE

[arm_1]
    image_end:beeH.png
    lockMovement:true
    # attach_x:8
    # attach_y:8
    x:0
    y:0
    drawOverBody:true
    spinRate:10
    
[projectile_1]
    directDamage: 10
    life: 70
    speed: 7
    frame: 5
    mutatorX_ifUnitWithTags:curable
    mutatorX_directDamageMultiplier:2


[effect_scoutTrail]

    createWhenOverLiquid: false

    createWhenZoomedOut: false
    priority:low


    life: 50
    fadeOut: true
    attachedToUnit: false
    color: #FFFFFF
    fadeInTime:5
    scaleFrom: 0.7
    scaleTo: 3.2
    alpha: 0.9
    drawUnderUnits:true
    ySpeedRelative:-0.1
    xSpeedRelativeRandom:0.2

    atmospheric: true

    stripIndex:dust


[movement]
    movementType: AIR
    moveSpeed: 2.0
    moveAccelerationSpeed: 0.1
    moveDecelerationSpeed: 0.1


    targetHeight: 20
    targetHeightDrift: 1
    reverseSpeedPercentage:1
    maxTurnSpeed: 2.2
    turnAcceleration: 0.1


[attachment_1]
    x:10
    y:10
    onCreateSpawnUnitOf:bee2
    keepAliveWhenParentDies:true
    rotateWithParent:true
    resetRotationWhenNotAttacking:true
    canBeAttackedAndDamaged:true
    # onParentTeamChangeKeepCurrentTeam:true
    # prioritizeParentsMainTarget:true
    deattachIfWantingToMove:true

[attachment_2]
    x:10
    y:-10
    onCreateSpawnUnitOf:bee2
    keepAliveWhenParentDies:true
    rotateWithParent:true
    resetRotationWhenNotAttacking:true
    canBeAttackedAndDamaged:true
    # onParentTeamChangeKeepCurrentTeam:true
    # prioritizeParentsMainTarget:true
    deattachIfWantingToMove:true

[attachment_3]
    x:-10
    y:10
    onCreateSpawnUnitOf:bee2
    keepAliveWhenParentDies:true
    rotateWithParent:true
    resetRotationWhenNotAttacking:true
    canBeAttackedAndDamaged:true
    # onParentTeamChangeKeepCurrentTeam:true
    # prioritizeParentsMainTarget:true
    deattachIfWantingToMove:true

[attachment_4]
    x:-10
    y:-10
    onCreateSpawnUnitOf:bee2
    keepAliveWhenParentDies:true
    rotateWithParent:true
    resetRotationWhenNotAttacking:true
    canBeAttackedAndDamaged:true
    # onParentTeamChangeKeepCurrentTeam:true
    # prioritizeParentsMainTarget:true
    deattachIfWantingToMove:true    
[hiddenAction_装载状态]
    autoTrigger:if self.hasParent()
    convertTo:beeT
[hiddenAction_强制返航]
    autoTrigger:if self.energy() <= 32
    convertTo:beeBack 
    # addResources:beeCount=-1
[hiddenAction_消耗能量]
    autoTrigger:if not self.hasParent()
    addEnergy: -2
# [hiddenAction_补充能量]
#     autoTrigger:if not self.isFlying()
#     addEnergy: 2
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T4/蜂巢/蜂群无人机/bee2.ini`

~~~~ini

[core]
name: bee2
	showInEditor:false
class: CustomUnitMetadata
price: 800
maxHp: 10
mass: 50
displayText: “蜂群”无人机-无队列
displayDescription: -无人机战斗群 \n非常灵活,火力一般,但数量可观\n拥有较弱的装甲
techLevel: 1
tags: bee2,air
buildSpeed: 3s
availableInDemo: true
radius: 11
displayRadius: 13
fogOfWarSightRange: 20
isBio: false
energyMax:100

builtFrom_1_name: commandCenter
builtFrom_1_pos:  2

builtFrom_2_name: landFactory
builtFrom_2_pos:  1.1

[graphics]
    total_frames: 1
    image:        base1.png
    image_wreak:  base_dead.png
    image_turret: beeH.png
    scaleImagesTo: 10
    scaleTurretImagesTo: 20
    lock_body_rotation_with_main_turret: true
    #AUTO
    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1
    splastEffect: true
    #dustEffect: true
    movementEffect: CUSTOM:scoutTrail
    movementEffectRate: 14


[attack]
    canAttack: true
    canAttackFlyingUnits: true
    canAttackLandUnits:   true
    canAttackUnderwaterUnits: false
    turretSize: 5
    turretTurnSpeed: 3
    maxAttackRange: 80
    shootDelay: 30

[turret_1]
    invisible: true
    x: 0
    y: 0

    projectile: 1
    size: 7
    turnSpeed: 4

    shoot_sound:tank_firing
    shoot_sound_vol:0.5
    shoot_flame:small
    shoot_light:#FFccCCEE

[arm_1]
    image_end:beeH.png
    lockMovement:true
    # attach_x:8
    # attach_y:8
    x:0
    y:0
    drawOverBody:true
    spinRate:10
    
[projectile_1]
    directDamage: 10
    life: 70
    speed: 7
    frame: 5
    mutatorX_ifUnitWithTags:curable
    mutatorX_directDamageMultiplier:2

[hiddenAction_noQueen]
    autoTrigger:if not self.hasParent()
    convertTo:bee3
[effect_scoutTrail]

createWhenOverLiquid: false

createWhenZoomedOut: false
priority:low


life: 50
fadeOut: true
attachedToUnit: false
color: #FFFFFF
fadeInTime:5
scaleFrom: 0.7
scaleTo: 3.2
alpha: 0.9
drawUnderUnits:true
ySpeedRelative:-0.1
xSpeedRelativeRandom:0.2

atmospheric: true

stripIndex:dust


[movement]
movementType: AIR
moveSpeed: 1.8
moveAccelerationSpeed: 0.1
moveDecelerationSpeed: 0.1


targetHeight: 20
targetHeightDrift: 1
reverseSpeedPercentage:1
maxTurnSpeed: 2.2
turnAcceleration: 0.1
[hiddenAction_消耗能量]
    autoTrigger:if self.energy() > 0 and not self.hasParent()
    addEnergy: -2
[hiddenAction_能量耗尽]
    autoTrigger:if self.energy() == 0
    addResources:hp = -500

[ai]
upgradedFrom:bee
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T4/蜂巢/蜂群无人机/bee3.ini`

~~~~ini

[core]
name: bee3
showInEditor:false
class: CustomUnitMetadata
price: 800
maxHp: 50
mass: 50
displayText: “蜂群”无人机-无队列
displayDescription: -无人机战斗群 \n自杀式攻击\n拥有较弱的装甲
techLevel: 1
tags: bee3,air
buildSpeed: 3s
availableInDemo: true
radius: 11
displayRadius: 13
fogOfWarSightRange: 20
isBio: false

builtFrom_1_name: commandCenter
builtFrom_1_pos:  2

builtFrom_2_name: landFactory
builtFrom_2_pos:  1.1
energyMax:100

[graphics]
    total_frames: 1
    image:        base1.png
    image_wreak:  base_dead.png
    image_turret: beeH.png
    scaleImagesTo: 10
    scaleTurretImagesTo: 20
    lock_body_rotation_with_main_turret: true
    #AUTO
    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1
    splastEffect: true
    #dustEffect: true
    movementEffect: CUSTOM:scoutTrail
    movementEffectRate: 14


[attack]
    canAttack: true
    canAttackFlyingUnits: true
    canAttackLandUnits:   true
    canAttackUnderwaterUnits: false
    turretSize: 5
    turretTurnSpeed: 3
    maxAttackRange: 3
    shootDelay: 30
    dieOnAttack:true
    isMelee:true
    meleeEngangementDistance:300

[turret_1]
    invisible: true
    x: 0
    y: 0

    projectile: 1
    size: 7
    turnSpeed: 4

    shoot_sound:tank_firing
    shoot_sound_vol:0.5
    shoot_flame:small
    shoot_light:#FFccCCEE

[arm_1]
    image_end:beeH.png
    lockMovement:true
    # attach_x:8
    # attach_y:8
    x:0
    y:0
    drawOverBody:true
    spinRate:10

    
[projectile_1]
    directDamage: 250
    life: 70
    speed: 7
    frame: 5
    drawSize:0
    mutatorX_ifUnitWithTags:building
    mutatorX_directDamageMultiplier:.2

[effect_scoutTrail]

createWhenOverLiquid: false

createWhenZoomedOut: false
priority:low


life: 50
fadeOut: true
attachedToUnit: false
color: #FFFFFF
fadeInTime:5
scaleFrom: 0.7
scaleTo: 3.2
alpha: 0.9
drawUnderUnits:true
ySpeedRelative:-0.1
xSpeedRelativeRandom:0.2

atmospheric: true

stripIndex:dust


[movement]
movementType: AIR
moveSpeed: 2.2
moveAccelerationSpeed: 0.1
moveDecelerationSpeed: 0.1


targetHeight: 20
targetHeightDrift: 1
reverseSpeedPercentage:1
maxTurnSpeed: 2.5
turnAcceleration: 0.05


[hiddenAction_消耗能量]
    autoTrigger:if self.energy() > 0 and not self.hasParent()
    addEnergy: -2
[hiddenAction_能量耗尽]
    autoTrigger:if self.energy() == 0
    addResources:hp = -500
[ai]
upgradedFrom:bee
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T4/蜂巢/蜂群无人机/beeBack.ini`

~~~~ini

[core]
name: beeBack
showInEditor:false
class: CustomUnitMetadata
price: 800
maxHp: 20
mass: 500
displayText: “蜂群”无人机-战斗群(强制返航中)
displayDescription: -无人机战斗群 \n非常灵活,火力一般,但数量可观\n拥有较弱的装甲,落单后会自杀式攻击
techLevel: 1
tags: bee,beeBack,air
buildSpeed: 6s
availableInDemo: true
radius: 13
displayRadius: 13
fogOfWarSightRange: 20
isBio: false
energyMax:100
startEnergyAtZero:true

# 不能接受指令
canNotBeGivenOrdersByPlayer:true
builtFrom_1_name: commandCenter
builtFrom_1_pos:  2

builtFrom_2_name: landFactory
builtFrom_2_pos:  1.1
borrowResourcesWhileAlive:beeCount=-1

[graphics]
    total_frames: 1
    image:        base1.png
    image_wreak:  base_dead.png
    image_turret: beeH.png
    scaleImagesTo: 10
    scaleTurretImagesTo: 20
    lock_body_rotation_with_main_turret: true
    #AUTO
    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1
    splastEffect: true
    #dustEffect: true
    movementEffect: CUSTOM:scoutTrail
    movementEffectRate: 14


[attack]
    canAttack: true
    canAttackFlyingUnits: true
    canAttackLandUnits:   true
    canAttackUnderwaterUnits: false
    turretSize: 5
    turretTurnSpeed: 3
    maxAttackRange: 80
    shootDelay: 30

[turret_1]
    invisible: true
    x: 0
    y: 0

    projectile: 1
    size: 7
    turnSpeed: 4

    shoot_sound:tank_firing
    shoot_sound_vol:0.5
    shoot_flame:small
    shoot_light:#FFccCCEE

[arm_1]
    image_end:beeH.png
    lockMovement:true
    # attach_x:8
    # attach_y:8
    x:0
    y:0
    drawOverBody:true
    spinRate:10
[projectile_1]
    directDamage: 10
    life: 70
    speed: 7
    frame: 5
    mutatorX_ifUnitWithTags:curable
    mutatorX_directDamageMultiplier:2


[effect_scoutTrail]

    createWhenOverLiquid: false

    createWhenZoomedOut: false
    priority:low


    life: 50
    fadeOut: true
    attachedToUnit: false
    color: #FFFFFF
    fadeInTime:5
    scaleFrom: 0.7
    scaleTo: 3.2
    alpha: 0.9
    drawUnderUnits:true
    ySpeedRelative:-0.1
    xSpeedRelativeRandom:0.2

    atmospheric: true

    stripIndex:dust


[movement]
    movementType: AIR
    moveSpeed: 2.2
    moveAccelerationSpeed: 0.1
    moveDecelerationSpeed: 0.1


    targetHeight: 20
    targetHeightDrift: 1
    reverseSpeedPercentage:1
    maxTurnSpeed: 2.2
    turnAcceleration: 0.1


[attachment_1]
    x:10
    y:10
    onCreateSpawnUnitOf:bee2
    keepAliveWhenParentDies:false
    rotateWithParent:true
    resetRotationWhenNotAttacking:true
    canBeAttackedAndDamaged:true
    # onParentTeamChangeKeepCurrentTeam:true
    # prioritizeParentsMainTarget:true
    deattachIfWantingToMove:true

[attachment_2]
    x:10
    y:-10
    onCreateSpawnUnitOf:bee2
    keepAliveWhenParentDies:false
    rotateWithParent:true
    resetRotationWhenNotAttacking:true
    canBeAttackedAndDamaged:true
    # onParentTeamChangeKeepCurrentTeam:true
    # prioritizeParentsMainTarget:true
    deattachIfWantingToMove:true

[attachment_3]
    x:-10
    y:10
    onCreateSpawnUnitOf:bee2
    keepAliveWhenParentDies:false
    rotateWithParent:true
    resetRotationWhenNotAttacking:true
    canBeAttackedAndDamaged:true
    # onParentTeamChangeKeepCurrentTeam:true
    # prioritizeParentsMainTarget:true
    deattachIfWantingToMove:true

[attachment_4]
    x:-10
    y:-10
    onCreateSpawnUnitOf:bee2
    keepAliveWhenParentDies:false
    rotateWithParent:true
    resetRotationWhenNotAttacking:true
    canBeAttackedAndDamaged:true
    # onParentTeamChangeKeepCurrentTeam:true
    # prioritizeParentsMainTarget:true
    deattachIfWantingToMove:true    



[hiddenAction_强制返航]
    autoTrigger:if self.energy() != 100
    alwaysSinglePress:true
    clearAllWaypoints:true
    addWaypoint_type:loadInto
    addWaypoint_prepend:true
    addWaypoint_target_nearestUnit_tagged:beeHomeNoFull
    addWaypoint_target_nearestUnit_team:own

[hiddenAction_装载状态]
    autoTrigger:if not self.isFlying() and self.hasParent()
    convertTo:beeT   

[hiddenAction_消耗能量]

    autoTrigger:if self.energy() > 0
    addEnergy: -2

[hiddenAction_能量耗尽]
    autoTrigger:if self.energy() == 0
    addResources:hp = -500
[ai]
upgradedFrom:bee
~~~~

#### `mods/未定计划1.0alpha/Units/Army/land/T4/蜂巢/蜂群无人机/beeTransparted.ini`

~~~~ini

[core]
name: beeT
	showInEditor:false
class: CustomUnitMetadata
price: 800
maxHp: 20
mass: 500
displayText: “蜂群”无人机-战斗群
displayDescription: -无人机战斗群 \n非常灵活,火力一般,但数量可观\n拥有较弱的装甲,落单后会自杀式攻击
techLevel: 1
tags: bee
buildSpeed: 6s
availableInDemo: true
radius: 13
displayRadius: 13
fogOfWarSightRange: 20
isBio: false
energyMax:100

builtFrom_1_name: commandCenter
builtFrom_1_pos:  2

builtFrom_2_name: landFactory
builtFrom_2_pos:  1.1
borrowResourcesWhileAlive:beeCount=-1

[graphics]
    isVisible:false
    total_frames: 1
    image:        base1.png
    image_wreak:  base_dead.png
    image_turret: beeH.png
    scaleImagesTo: 10
    scaleTurretImagesTo: 20
    lock_body_rotation_with_main_turret: true
    #AUTO
    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1
    splastEffect: true
    #dustEffect: true
    movementEffect: CUSTOM:scoutTrail
    movementEffectRate: 14


[attack]
    canAttack: false
    canAttackFlyingUnits: true
    canAttackLandUnits:   true
    canAttackUnderwaterUnits: false
    turretSize: 5
    turretTurnSpeed: 3
    maxAttackRange: 80
    shootDelay: 30

[turret_1]
    invisible: true
    x: 0
    y: 0

    projectile: 1
    size: 7
    turnSpeed: 4

    shoot_sound:tank_firing
    shoot_sound_vol:0.5
    shoot_flame:small
    shoot_light:#FFccCCEE

[arm_1]
    image_end:beeH.png
    lockMovement:true
    # attach_x:8
    # attach_y:8
    x:0
    y:0
    drawOverBody:true
    spinRate:10
[projectile_1]
    directDamage: 10
    life: 70
    speed: 7
    frame: 5
    mutatorX_ifUnitWithTags:curable
    mutatorX_directDamageMultiplier:2


[effect_scoutTrail]

    createWhenOverLiquid: false

    createWhenZoomedOut: false
    priority:low


    life: 50
    fadeOut: true
    attachedToUnit: false
    color: #FFFFFF
    fadeInTime:5
    scaleFrom: 0.7
    scaleTo: 3.2
    alpha: 0.9
    drawUnderUnits:true
    ySpeedRelative:-0.1
    xSpeedRelativeRandom:0.2

    atmospheric: true

    stripIndex:dust


[movement]
    movementType: AIR
    moveSpeed: 2.0
    moveAccelerationSpeed: 0.1
    moveDecelerationSpeed: 0.1


    targetHeight: 20
    targetHeightDrift: 1
    reverseSpeedPercentage:1
    maxTurnSpeed: 2.2
    turnAcceleration: 0.1


[attachment_1]
    x:10
    y:10
    onCreateSpawnUnitOf:bee2
    keepAliveWhenParentDies:false
    rotateWithParent:true
    resetRotationWhenNotAttacking:true
    canBeAttackedAndDamaged:true
    # onParentTeamChangeKeepCurrentTeam:true
    # prioritizeParentsMainTarget:true
    deattachIfWantingToMove:true
    isVisible:false
    canBeAttackedAndDamaged:false


[attachment_2]
    x:10
    y:-10
    onCreateSpawnUnitOf:bee2
    keepAliveWhenParentDies:false
    rotateWithParent:true
    resetRotationWhenNotAttacking:true
    canBeAttackedAndDamaged:true
    # onParentTeamChangeKeepCurrentTeam:true
    # prioritizeParentsMainTarget:true
    deattachIfWantingToMove:true
    isVisible:false
    canBeAttackedAndDamaged:false


[attachment_3]
    x:-10
    y:10
    onCreateSpawnUnitOf:bee2
    keepAliveWhenParentDies:false
    rotateWithParent:true
    resetRotationWhenNotAttacking:true
    canBeAttackedAndDamaged:true
    # onParentTeamChangeKeepCurrentTeam:true
    # prioritizeParentsMainTarget:true
    deattachIfWantingToMove:true
    isVisible:false
    canBeAttackedAndDamaged:false


[attachment_4]
    x:-10
    y:-10
    onCreateSpawnUnitOf:bee2
    keepAliveWhenParentDies:false
    rotateWithParent:true
    resetRotationWhenNotAttacking:true
    canBeAttackedAndDamaged:true
    # onParentTeamChangeKeepCurrentTeam:true
    # prioritizeParentsMainTarget:true
    deattachIfWantingToMove:true   
    isVisible:false
    canBeAttackedAndDamaged:false


[hiddenAction_出动状态]
    autoTrigger:if not self.hasParent()
    convertTo:bee
# [hiddenAction_强制返航]
#     autoTrigger:if self.energy() < 30
#     convertTo:beeBack 
#     # addResources:beeCount=-1
# [hiddenAction_消耗能量]
#     autoTrigger:if self.isFlying()
#     addEnergy: -2
[hiddenAction_补充能量]
    autoTrigger:if not self.isFlying()
    addEnergy: 4
[ai]
upgradedFrom:bee
~~~~

#### `mods/未定计划1.0alpha/Units/Army/sea/T1/海警船/seePolice.ini`

~~~~ini
[core]

	name: seePolice
	displayText: 海警船
	displayDescription: -科技等级1 \n -对地、对空 \n -轻型侦查船 机动灵活
	class: CustomUnitMetadata
	price: 900,population=10,materials=10,pertroleum=5
	maxHp: 4000
	mass: 2000
	maxShield:1000
	shieldRegen:0
	# techLevel: 1
	experimental: false
	buildSpeed: 15s
	radius: 12
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:sea,light
	transportSlotsNeeded:3
	fogOfWarSightRange:25
	

[graphics]
	imageScale: 0.7
	total_frames: 1
	teamColoringMode:disabled
	image: Body.png
	image_wreak:  dead.png
	image_turret: Turrets.png
	scaleTurretImagesTo:30
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:1
	shadowOffsetY:0
	splastEffect:true

[attack]
	canAttack: true
	canAttackFlyingUnits: true
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false

	isFixedFiring: false
	turretMultiTargeting: true
	turretTurnSpeed: 2.2
	maxAttackRange: 120
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: 0
	y: 10
	shoot_flame: smoke
	shoot_light:#927604	
	projectile:1
	shoot_sound: tank_firing
	shoot_sound_vol:1
	size:15
	recoilOffset: -1
	recoilOutTime: 3
	recoilReturnTime: 3
	canAttackFlyingUnits: false
	delay:40
	image_drawOffsetY:5

	
[projectile_1]
	#torpedo
	directDamage: 200
	life: 200
	speed: 7
	targetSpeed:0
	targetSpeedAcceleration:0.1
	drawSize: 0.1
	trailEffect: true
	image: 炮弹.png
	explodeOnEndOfLife: true
	mutatorX_ifUnitWithTags:building
	mutatorX_directDamageMultiplier:0.4
	# spawnUnit:tank*5


[movement]
	movementType: WATER

	moveSpeed: 1.5
	moveAccelerationSpeed: 0.02
	moveDecelerationSpeed: 0.04
	joinsGroupFormations: true

	maxTurnSpeed:1.5
	moveSlidingMode :true
	moveIgnoringBody:false
	targetHeightDrift:0.2
[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000

	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0

	alwaysSinglePress:true

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/sea/T2/小型鱼雷艇/smallTorpedoBoat.ini`

~~~~ini
[core]

	name: smallTorpedoBoat
	displayText: 小型鱼雷艇
	displayDescription: -科技等级2 \n -只能攻击与水接触的部队 \n -轻型反舰船
	class: CustomUnitMetadata
	price: 900,population=10,materials=8,pertroleum=5
	maxHp: 4500
	mass: 2000
	maxShield:1000
	shieldRegen:0
	# techLevel: 1
	experimental: false
	buildSpeed: 12s
	radius: 12
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:sea,small
	transportSlotsNeeded:3
	fogOfWarSightRange:25
	

[graphics]
	imageScale: 0.7
	total_frames: 1
	teamColoringMode:disabled
	image: Bodys.png
	image_wreak:  dead.png
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:1
	shadowOffsetY:0
	splastEffect:true

[attack]
	
	canAttack: true
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: true
	canAttackNotTouchingWaterUnits:false
	isFixedFiring: false
	turretMultiTargeting: true
	turretTurnSpeed: 1
	maxAttackRange: 210
	# isFixedFiring:true
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: 5
	y: 0
	invisible:true
	projectile:1
	shoot_sound: tank_firing
	shoot_sound_vol:2
	size:1
	# recoilOffset: -1
	# recoilOutTime: 3
	# recoilReturnTime: 3
	# canAttackFlyingUnits: false
	canAttackNotTouchingWaterUnits:false
	delay:600
	# image_drawOffsetY:5
[turret_2]
	copyFrom:1
	x:-5
	y:0
	warmup:30
	linkDelayWithTurret:1

[projectile_1]
	#torpedo
	directDamage: 1000
	life: 120
	speed: 1
	targetSpeed:4
	targetSpeedAcceleration:0.03
	# turnSpeed:1.8
	drawSize: 0.8
	trailEffect: true
	image: 炮弹1.png
	explodeOnEndOfLife: true
	mutatorX_ifUnitWithTags:building
	mutatorX_directDamageMultiplier:0.4
	# spawnUnit:tank*5
	trailEffect:true
	# trailEffectRate:1
	lightSize:0.4
	lightColor:#9CCDC4
	leadTargetingSpeedCalculation:10
	turnSpeed:0.7
	drawUnderUnits:true
	# turnSpeedWhenNear:0.5

[effect_1]
	image:waketail.png
	drawUnderUnits:true
	atmospheric:true
	yOffsetRelative:10
	total_frames:1
	scaleFrom:0.1
	scaleTo:0.5
	alpha:0.1
[movement]
	movementType: WATER

	moveSpeed: 1.2
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.02
	joinsGroupFormations: true

	maxTurnSpeed:1.0
	moveSlidingMode :true
	moveIgnoringBody:false
	targetHeightDrift:0.2
[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000

	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0

	alwaysSinglePress:true

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/sea/T2/轻型潜艇/smallSubSea.ini`

~~~~ini
[core]
	copyFrom:smallSubSea_common.ini
	name: smallSubSeaUpinWater
	overrideAndReplace:NONE
	showInEditor:true
	

[graphics]


[attack]
	


[movement]
	movementType: WATER

	moveSpeed: 0.8
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.02
	joinsGroupFormations: true

	maxTurnSpeed:0.7
	moveSlidingMode :true
	moveIgnoringBody:false
	targetHeightDrift:0.2
	reverseSpeedPercentage:0.9
	
[ai]
upgradedFrom: smallWater




[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/sea/T2/轻型潜艇/smallSubSea_common.ini`

~~~~ini
[core]
	# dont_load:true
	name: smallWater
	displayText: 轻型潜艇
	displayDescription: -科技等级2 \n -只能攻击与水接触的部队 \n -轻型潜艇
	class: CustomUnitMetadata
	price: 900,population=10,materials=8,pertroleum=5
	maxHp: 2500
	mass: 1000
	maxShield:1000
	showInEditor:false
	shieldRegen:0
	# techLevel: 1
	experimental: false
	buildSpeed: 12s
	radius: 12
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:sea,light
	transportSlotsNeeded:3
	fogOfWarSightRange:25
	

# [ai]
# 	upgradedFrom:smallWater

[graphics]
	imageScale: 0.7
	total_frames: 1
	teamColoringMode:disabled
	image: Bodys.png
	image_wreak:  dead.png
	#shadowOffsetX:1
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:1
	shadowOffsetY:0
	splastEffect:true

[attack]
	
	canAttack: true
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: true
	canAttackNotTouchingWaterUnits:false
	isFixedFiring: false
	turretMultiTargeting: true
	turretTurnSpeed: 1
	maxAttackRange: 230
	# isFixedFiring:true
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: 5
	y: 0
	invisible:true
	projectile:1
	shoot_sound: tank_firing
	shoot_sound_vol:2
	size:1
	# recoilOffset: -1
	# recoilOutTime: 3
	# recoilReturnTime: 3
	# canAttackFlyingUnits: false
	canAttackNotTouchingWaterUnits:false
	delay:300
	# image_drawOffsetY:5
# [turret_2]
# 	copyFrom:1
# 	x:-5
# 	y:0
# 	warmup:30
# 	linkDelayWithTurret:1


[projectile_1]
	#torpedo
	directDamage: 1000
	life: 120
	speed: 1
	targetSpeed:4
	targetSpeedAcceleration:0.03
	# turnSpeed:1.8
	drawSize: 0.8
	trailEffect: true
	image: 炮弹1.png
	explodeOnEndOfLife: true
	mutatorX_ifUnitWithTags:building
	mutatorX_directDamageMultiplier:0.4
	# spawnUnit:tank*5
	trailEffect:true
	# trailEffectRate:1
	lightSize:0.4
	lightColor:#9CCDC4
	leadTargetingSpeedCalculation:10
	turnSpeed:0.7
	drawUnderUnits:true
	# turnSpeedWhenNear:0.5

[effect_1]
	image:waketail.png
	drawUnderUnits:true
	atmospheric:true
	yOffsetRelative:10
	total_frames:1
	scaleFrom:0.1
	scaleTo:0.5
	alpha:0.1
[movement]
	movementType: WATER

	moveSpeed: 0.8
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.02
	joinsGroupFormations: true

	maxTurnSpeed:0.7
	moveSlidingMode :true
	moveIgnoringBody:false
	targetHeightDrift:0.2
	

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000

	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0

	alwaysSinglePress:true

[action_Dive]
	text: 下潜
	canPlayerCancel:true
	convertTo:smallSubSeaUpinWater_underWater
	displayType:action
	alwaysSinglePress:true
	buildSpeed:1s
	isActive:if not self.isUnderwater()
[action_Fllow]
	text: 上浮
	canPlayerCancel:true
	convertTo:smallSubSeaUpinWater
	displayType:action
	alwaysSinglePress:true
	buildSpeed:1s
	isActive:if self.isUnderwater()
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/sea/T2/轻型潜艇/smallSubSeaUnderWater.ini`

~~~~ini
[core]
	copyFrom:smallSubSea_common.ini
	name: smallSubSeaUpinWater_underWater
	overrideAndReplace:NONE
	

[graphics]


[attack]
	

	maxAttackRange: 120
	# isFixedFiring:true
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: 5
	y: 0
	invisible:true
	projectile:1
	shoot_sound: tank_firing
	shoot_sound_vol:2
	size:1
	# recoilOffset: -1
	# recoilOutTime: 3
	# recoilReturnTime: 3
	# canAttackFlyingUnits: false
	canAttackNotTouchingWaterUnits:false
	delay:240
	# image_drawOffsetY:5
# [turret_2]
# 	copyFrom:1
# 	x:-5
# 	y:0
# 	warmup:30
# 	linkDelayWithTurret:1



[movement]
	movementType: WATER

	moveSpeed: 0.5
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.02
	joinsGroupFormations: true

	maxTurnSpeed:0.6
	moveSlidingMode :true
	moveIgnoringBody:false
	targetHeightDrift:0.2
	targetHeight:-8
	reverseSpeedPercentage:0.9


[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000

	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0

	alwaysSinglePress:true



[hiddenAction_侦查状态]
	autoTrigger:if numberOfUnitsInEnemyTeam(withTag="sea",lessThan=1, withinRange=100) and numberOfUnitsInEnemyTeam(withTag="air",lessThan=1, withinRange=80) and numberOfUnitsInEnemyTeam(withTag="light",lessThan=1, withinRange=200)
	convertTo:smallSubSeaUpinWater_underWater_submarine

[ai]
upgradedFrom: smallSubSeaUpinWater


[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/sea/T2/轻型潜艇/smallSubSeaUnderWaterCannot.ini`

~~~~ini
[core]
	copyFrom:smallSubSea_common.ini
	name: smallSubSeaUpinWater_underWater_submarine
	canNotBeDirectlyAttacked:true
	overrideAndReplace:NONE
	

[graphics]


[attack]
	

	maxAttackRange: 120
	# isFixedFiring:true
	# turretMultiTargeting:true
[turret_1]
#120mmcannon
	x: 5
	y: 0
	invisible:true
	projectile:1
	shoot_sound: tank_firing
	shoot_sound_vol:2
	size:1
	# recoilOffset: -1
	# recoilOutTime: 3
	# recoilReturnTime: 3
	# canAttackFlyingUnits: false
	canAttackNotTouchingWaterUnits:false
	delay:240
	# image_drawOffsetY:5
# [turret_2]
# 	copyFrom:1
# 	x:-5
# 	y:0
# 	warmup:30
# 	linkDelayWithTurret:1



[movement]
	movementType: WATER

	moveSpeed: 0.5
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.02
	joinsGroupFormations: true

	maxTurnSpeed:0.6
	moveSlidingMode :true
	moveIgnoringBody:false
	targetHeightDrift:0.2
	targetHeight:-8
	reverseSpeedPercentage:0.9

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000

	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0

	alwaysSinglePress:true


[hiddenAction_侦查状态]
	autoTrigger:if numberOfUnitsInEnemyTeam(withTag="sea",greaterThan=0, withinRange=100) or numberOfUnitsInEnemyTeam(withTag="air",greaterThan=0, withinRange=80) or numberOfUnitsInEnemyTeam(withTag="light",greaterThan=-10, withinRange=200)
	convertTo:smallSubSeaUpinWater_underWater

[ai]
upgradedFrom: smallSubSeaUpinWater


[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/sea/T3/“卫士”级驱逐舰/TorpedoBoat.ini`

~~~~ini
[core]

	name: TorpedoBoat
	displayText: “卫士”级驱逐舰
	displayDescription: -科技等级3 \n -兼顾反潜防空多种职责 \n -重型驱逐舰
	class: CustomUnitMetadata
	price: 4000,population=50,materials=50,pertroleum=60
	maxHp: 25000
	mass: 19999
	maxShield:1000
	shieldRegen:0
	# techLevel: 1
	experimental: false
	buildSpeed: 30s
	radius: 50
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:sea
	transportSlotsNeeded:3
	fogOfWarSightRange:25
	energyMax:200
	energyRegen:0.1
	

[graphics]
	imageScale: 1.5
	total_frames: 1
	teamColoringMode:disabled
	image: Bodys.png
	image_wreak:  dead.png
	#shadowOffsetX:1
	image_turret:Turrets.png
	turretImageScale:0.6
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:1
	shadowOffsetY:0
	splastEffect:true

[attack]
	
	canAttack: true
	canAttackFlyingUnits: true
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: true
	
	isFixedFiring: false
	turretMultiTargeting: true
	turretTurnSpeed: 1
	maxAttackRange: 300
	# isFixedFiring:true
	# turretMultiTargeting:true
	turretMultiTargeting:true
	stopTargetingAfterFiring:true

[turret_land]
	x:0
	y:42
	shoot_flame: smoke
	shoot_light:#927604	
	image_drawOffsetY:5
	size:15
	recoilOffset: -1
	recoilOutTime: 3
	recoilReturnTime: 3
	canAttackFlyingUnits: false
	canAttackLandUnits:true
	canAttackUnderwaterUnits:false
	delay:70
	projectile:2
	shoot_sound: tank_firing
	shoot_sound_vol:1
	limitingRange:150


[turret_1]
#120mmcannon
	x: 5
	y: 10
	invisible:true
	projectile:1
	shoot_sound: tank_firing
	shoot_sound_vol:2
	size:1
	# recoilOffset: -1
	# recoilOutTime: 3
	# recoilReturnTime: 3
	canAttackFlyingUnits: false
	canAttackNotTouchingWaterUnits:false
	delay:500
	# image_drawOffsetY:5
	canAttackCondition:if self.energy() >= 100
	turnSpeed:100
	canAttackNotTouchingWaterUnits:false
	limitingRange:260

[turret_2]
	copyFrom:1
	x:-5
	y:10
	warmup:30
	linkDelayWithTurret:1
[turret_3]
	copyFrom:1
	x:5
	y:-10
	warmup:50
	linkDelayWithTurret:1



[turret_missile]
	invisible:true
	x:0
	y:-20
	warmup:0
	linkDelayWithTurret:1
	projectile:missile
	canShoot:true
	canAttackFlyingUnits:true
	canAttackLandUnits:true
	canAttackUnderwaterUnits:false
	canAttackNotTouchingWaterUnits:true
	limitingMinRange:100
	shoot_sound:missile_fire
	shoot_sound_vol:1.1
	turnSpeed:10
	delay:360
	shoot_light:#F9F2E9

[turret_7]
	copyFrom:missile
	x:0
	y:-25
	warmup:10
[turret_8]
	copyFrom:7
	x:0
	y:-30
	warmup:20
	
[turret_9]
	copyFrom:8
	x:0
	y:-35
	warmup:30






[projectile_2]
	#torpedo
	directDamage: 400
	life: 130
	speed: 9
	drawSize: 0.7
	image: 炮弹.png
	explodeOnEndOfLife:true
	mutatorX_ifUnitWithTags:building
	mutatorX_directDamageMultiplier:0.4
[projectile_1]
	#torpedo
	directDamage: 500
	areaDamage:700
	life: 150
	# autoTargetingOnDeadTargetLead:10
	speed: 0.5
	targetSpeed:2.7
	targetSpeedAcceleration:0.04
	# turnSpeed:1.8
	drawSize: 1.0
	trailEffect: true
	image: 炮弹1.png
	explodeOnEndOfLife: true
	# spawnUnit:tank*5
	trailEffect:true
	# trailEffectRate:1
	lightSize:0.4
	lightColor:#9CCDC4
	leadTargetingSpeedCalculation:10
	turnSpeed:0.8
	drawUnderUnits:true
	# turnSpeedWhenNear:0.5
	# autoTargetingOnDeadTarget:true
[projectile_3]
	#torpedo
	directDamage: 500
	areaDamage:1000
	life: 120
	speed: 1
	targetSpeed:4
	targetSpeedAcceleration:0.03
	# turnSpeed:1.8
	drawSize: 1.0
	trailEffect: true
	image: 炮弹1.png
	explodeOnEndOfLife: true
	# spawnUnit:tank*5
	trailEffect:true
	# trailEffectRate:1
	lightSize:0.4
	lightColor:#9CCDC4
	leadTargetingSpeedCalculation:10
	turnSpeed:2
	drawUnderUnits:true
	# turnSpeedWhenNear:0.5
	# autoTargetingOnDeadTarget:true
[projectile_missile]

	life:200
	explodeOnEndOfLife:true
	autoTargetingOnDeadTarget:true
	directDamage:100
	areaDamage:900
	speed:0
	targetSpeed:4
	ballistic:true
	ballistic_delaymove_height:30
	ballistic_height:70
	speedSpread:1
	trailEffect:true
	trailEffectRate:10
	
	# lightSize:5
	# lightColor:#FFC000
	# lightCastOnGround:true
	initialUnguidedSpeedHeight:1
	gravity:1.1
	
	turnSpeed:1
	wobbleAmplitude:0.1
	wobbleFrequency:0.8
	image:pao.png
	color:yellow
	drawSize:0.7

[effect_1]
	image:waketail.png
	drawUnderUnits:true
	atmospheric:true
	yOffsetRelative:10
	total_frames:1
	scaleFrom:0.1
	scaleTo:0.5
	alpha:0.1
[movement]
	movementType: WATER

	moveSpeed: 0.6
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.02
	joinsGroupFormations: true

	maxTurnSpeed:0.5
	moveSlidingMode :true
	moveIgnoringBody:false
	reverseSpeedPercentage:0.9
	targetHeightDrift:0.2
	
[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000

	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0

	alwaysSinglePress:true

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3

[action_发射鱼雷]
	isVisible:false
	text:发射鱼雷
	description:向目标位置全弹发射一轮鱼雷
	buildSpeed:2s
	alwaysSinglePress:true
	isLocked:if self.energy() <= 190
	isLockedMessage:鱼雷未装填满，无法进行全弹发射
	whenBuilding_cannotMove:true
	addEnergy:-200
	fireTurretXAtGround:1
	fireTurretXAtGround_onlyOverPassableTileOf:WATER
	displayType:action
	fireTurretXAtGround_withProjectile:3
	alsoTriggerAction:1
	fireTurretXAtGround_count:2
[hiddenAction_1]	
	buildSpeed:0.2s
	fireTurretXAtGround:2
	fireTurretXAtGround_onlyOverPassableTileOf:WATER
	displayType:action
	fireTurretXAtGround_withProjectile:3
	alsoTriggerAction:2
[hiddenAction_2]
	buildSpeed:0.2s	
	fireTurretXAtGround:3
	fireTurretXAtGround_onlyOverPassableTileOf:WATER
	displayType:action
	fireTurretXAtGround_withProjectile:3





	

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/sea/T3/“海妖”无人机母舰/haiyao.ini`

~~~~ini
[core]

	name: haiyao
	displayText: “海妖”级无人机母舰
	displayDescription: -科技等级3 \n通过部署海上无人机蜂群 - \n -中型无人机航空母舰
	class: CustomUnitMetadata
	price: 5100,population=60,materials=55,pertroleum=80
	maxHp: 30000
	mass: 29999
	maxShield:1000
	shieldRegen:0
	# techLevel: 1
	experimental: false
	buildSpeed: 30s
	radius: 50
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:sea,airport
	transportSlotsNeeded:3
	fogOfWarSightRange:25
	energyMax:300
	energyRegen:0.1
	energyNeedsToRechargeToFull:true
	energyRegenWhenRecharging:2.3
	
[canBuild_bee]
	name:bee


# forceNano:true
[graphics]
	imageScale: 1.5
	total_frames: 1
	teamColoringMode:disabled
	image: Bodys.png
	image_wreak:  dead.png
	#shadowOffsetX:1
	image_turret:Turrets.png
	turretImageScale:0.6
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:1
	shadowOffsetY:0
	splastEffect:true

[attack]
	
	canAttack: true
	canAttackFlyingUnits: true
	canAttackLandUnits:   false
	canAttackUnderwaterUnits: false
	
	isFixedFiring: false
	turretTurnSpeed: 1
	maxAttackRange: 260
	# isFixedFiring:true
	# turretMultiTargeting:true
	turretMultiTargeting:true
	stopTargetingAfterFiring:true

[turret_land]
	x:0
	y:42
	shoot_flame: smoke
	shoot_light:#927604	
	image_drawOffsetY:5
	size:15
	recoilOffset: -1
	recoilOutTime: 3
	recoilReturnTime: 3
	canAttackFlyingUnits: true
	canAttackLandUnits:false
	canAttackUnderwaterUnits:false
	delay:50
	projectile:2
	shoot_sound: large_gun_fire2
	shoot_sound_vol:1
	turnSpeed:3


[projectile_2]
	#torpedo
	directDamage: 50
	areaDamage: 100
	life: 150
	speed: 8.5
	drawSize: .8
	image: 炮弹.png
	explodeOnEndOfLife:true
	mutatorX_ifUnitWithTags:light,small,building
	mutatorX_directDamageMultiplier:1.7


[effect_1]
	image:waketail.png
	drawUnderUnits:true
	atmospheric:true
	yOffsetRelative:10
	total_frames:1
	scaleFrom:0.1
	scaleTo:0.5
	alpha:0.1
[movement]
	movementType: WATER

	moveSpeed: 0.35
	moveAccelerationSpeed: 0.005
	moveDecelerationSpeed: 0.02
	joinsGroupFormations: true

	maxTurnSpeed:0.5
	moveSlidingMode :true
	moveIgnoringBody:false
	targetHeightDrift:0.2
	reverseSpeedPercentage:0.9

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000

	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0

	alwaysSinglePress:true

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3





	

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Army/sea/T3/“海妖”无人机母舰/waterBoom/seabird.ini`

~~~~ini
[core]
	name: seabird_common
	displayText: “海鸟”无人僚机
	displayDescription: -由航母搭载的多用途无人僚机 \n-必须至少一个飞机空位，才能建造
	class: CustomUnitMetadata
	price: 2800,population=30,materials=30,pertroleum=25
	maxHp: 900
	mass: 9999
	borrowResourcesWhileAlive:plant=1
	experimental: false
	showInEditor:false
	buildSpeed: 35s
	radius: 8
	shieldRenderRadius:20
	displayRadius:20
	isBio: false
	isBug: false
	hideScorchMark: false
	tags:air,aircraft,light
	fogOfWarSightRange:30
	explodeOnDeathGroundCollision:true
	energyMax:1300
	energyNeedsToRechargeToFull:true
	dieOnZeroEnergy:true
	numBitsOnDeath:15
	explodeOnDeath:true
	explodeTypeOnDeath:normal
	effectOnDeathGroundCollision:full_down_of_dying*10
	transportUnitsRequireTag:airport
	buildSpeed:20s
	# isLocked:if self.resource(type="plant") <= 0


[graphics]
	imageScale: 0.4
	total_frames: 1
	teamColoringMode:disabled
	image: Bodys.png
	image_wreak:  dead.png
	lock_body_rotation_with_main_turret: false
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:1
	shadowOffsetY:0
	movementEffect:moving_smooking
	movementEffectRate:1

[effect_moving_smooking]
# frameIndex:0
life:50

attachedToUnit:false
atmospheric:true
stripIndex:0
# Image:炮弹.png
yOffsetRelative:-20
scaleFrom:0.8
scaleTo:0.5
# drawUnderUnits:true
ySpeedRelative:-0.1
alpha:1.1
fadeOut:true
fadeInTime:5
color:#FFFFFF
# ySpeedAbsolute:-0.1

[effect_full_down_of_dying]
life:60
attachedToUnit:false
stripIndex:1
yOffsetAbsolute:0
dirOffsetRandom:45
ySpeedAbsolute:-1.5
scaleFrom:1.5
scaleTo:3
# alsoEmitEffects:full_down_of_dying
xSpeedAbsoluteRandom:0.5

[attack]
	
	canAttack: true
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: true
	
	isFixedFiring: false
	turretTurnSpeed: 100
	maxAttackRange: 300

[turret_1]
	x:-5
	y:0
	size:0
	canAttackFlyingUnits: false
	canAttackLandUnits:true
	canAttackUnderwaterUnits:false
	delay:100
	projectile:1
	shoot_sound: large_gun_fire2
	shoot_sound_vol:1
[turret_2]
	x:5
	y:0
	size:0
	canAttackFlyingUnits: false
	canAttackLandUnits:true
	canAttackUnderwaterUnits:false
	delay:100
	projectile:1
	shoot_sound: large_gun_fire2
	shoot_sound_vol:1
	warmup:50
[turret_3]
	x:5
	y:0
	size:0
	canAttackFlyingUnits: false
	canAttackLandUnits:true
	canAttackUnderwaterUnits:false
	delay:100
	projectile:1
	shoot_sound: large_gun_fire2
	shoot_sound_vol:1
	warmup:30
[turret_4]
	x:5
	y:0
	size:0
	canAttackFlyingUnits: false
	canAttackLandUnits:true
	canAttackUnderwaterUnits:false
	delay:100
	projectile:1
	shoot_sound: large_gun_fire2
	shoot_sound_vol:1
	warmup:90



[projectile_1]
	directDamage: 80
	areaDamage: 50
	life: 100
	speed: 6
	drawSize: 2
	explodeOnEndOfLife:true
	mutatorX_ifUnitWithTags:light,small
	mutatorX_directDamageMultiplier:1.5
	trailEffect:true
	trailEffectRate:0.5
	mutatorX_ifUnitWithTags:basic,building 
	mutatorX_directDamageMultiplier:0.5


[movement]
	movementType: AIR
	moveSpeed: 2.8
	moveAccelerationSpeed: 0.3
	moveDecelerationSpeed: 0.0001
	maxTurnSpeed:0.7
	turnAcceleration: 0.5
	moveIgnoringBody:true
	moveIgnoringBody:false
	targetHeight:40
	slowDeathFall:true
	fallingAccelerationDead:9
	targetHeightDrift:1
	moveSlidingMode:false
	reverseSpeedPercentage:0.1
	moveSlidingDir:180


[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0

	alwaysSinglePress:true

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3



# [hiddenAction_recycle]
# autoTriggerOnEvent:destroyed
# addResources:plant=1
~~~~

#### `mods/未定计划1.0alpha/Units/Army/sea/T3/“海妖”无人机母舰/waterBoom/seabird_back.ini`

~~~~ini
[core]
	name: seabird_back
	displayText: “海鸟”无人僚机
	displayDescription: -由航母搭载的多用途无人僚机
	class: CustomUnitMetadata
	showInEditor:false
	energyRegen:-0.1
	copyFrom:seabird.ini

[attack]
	canAttack: false
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: true
	isFixedFiring: false
	turretTurnSpeed: 100
	maxAttackRange: 280


[movement]
	movementType: AIR
	moveSpeed: 2.9
	moveAccelerationSpeed: 0.3
	moveDecelerationSpeed: 0.0001
	maxTurnSpeed:2.5
	turnAcceleration: 0.5
	moveIgnoringBody:true
	moveIgnoringBody:false
	targetHeight:40
	slowDeathFall:true
	fallingAccelerationDead:9
	targetHeightDrift:1
	moveSlidingMode:false
	reverseSpeedPercentage:0.1
	moveSlidingDir:180

[ai]
	upgradedFrom:seabird_common

[hiddenAction_toBack]
	autoTrigger:if self.hasParent()
	convertTo:seabird_transporting
[hiddenAction_haveFly]
	autoTrigger:if not self.hasActiveWaypoint(type="loadInto")
	convertTo:seabird_flying

[hiddenAction_target01]
autoTrigger:if distanceBetween(self, activeWaypointTarget) <= 150 and distanceBetween(self, activeWaypointTarget) >= 0 and not self.isAttacking() and not self.hasActiveWaypoint(type="loadInto") and not self.tags(includes="backToAirport")
clearActiveWaypoint:true
addWaypoint_target_mapMustBeReachable:true
addWaypoint_type:move
addWaypoint_position_relativeOffsetFromSelf:120,200

[hiddenAction_target02]
autoTrigger:if not self.isMoving() and not self.isAttacking() and not self.tags(includes="backToAirport")
clearActiveWaypoint:true
addWaypoint_target_mapMustBeReachable:true
addWaypoint_type:move
addWaypoint_position_relativeOffsetFromSelf:120,200

[hiddenAction_autoBack]
	autoTrigger:if self.resource(type="energy") <= 300
	convertTo:seabird_backStrenth
	clearAllWaypoints:true
~~~~

#### `mods/未定计划1.0alpha/Units/Army/sea/T3/“海妖”无人机母舰/waterBoom/seabird_backStrenth.ini`

~~~~ini
[core]
	name: seabird_backStrenth
	displayText: “海鸟”无人僚机
	displayDescription: -由航母搭载的多用途无人僚机
	class: CustomUnitMetadata
	showInEditor:false
	energyRegen:-0.04
	copyFrom:seabird.ini
	canNotBeGivenOrdersByPlayer:true
	# isUnselectable:true

[attack]
	canAttack: true
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: true
	isFixedFiring: false
	turretTurnSpeed: 100
	maxAttackRange: 280


[movement]
	movementType: AIR
	moveSpeed: 2.8
	moveAccelerationSpeed: 0.3
	# moveDecelerationSpeed: 0.0001
	maxTurnSpeed:4
	turnAcceleration: 1
	moveIgnoringBody:true
	moveIgnoringBody:false
	targetHeight:40
	slowDeathFall:true
	fallingAccelerationDead:9
	targetHeightDrift:1
	moveSlidingMode:false
	reverseSpeedPercentage:0.1
	moveSlidingDir:180

[ai]
	upgradedFrom:seabird_common

[hiddenAction_target02]
autoTrigger:if not self.isMoving() and not self.isAttacking() and not self.tags(includes="backToAirport")
clearActiveWaypoint:true
addWaypoint_target_mapMustBeReachable:true
addWaypoint_type:move
addWaypoint_position_relativeOffsetFromSelf:120,200

[hiddenAction_toBack]
	autoTrigger:if self.hasParent()
	convertTo:seabird_NoFull
	clearAllWaypoints:true

[hiddenAction_autoBack_examine]
	autoTrigger:if not self.hasParent()
	# clearAllWaypoints:true
	addWaypoint_type:loadInto
	addWaypoint_target_nearestUnit_tagged:airport
	addWaypoint_target_nearestUnit_team:own
	addWaypoint_target_mapMustBeReachable:true
~~~~

#### `mods/未定计划1.0alpha/Units/Army/sea/T3/“海妖”无人机母舰/waterBoom/seabird_flying.ini`

~~~~ini
[core]
	name: seabird_flying
	displayText: “海鸟”无人僚机
	displayDescription: -由航母搭载的多用途无人僚机
	class: CustomUnitMetadata
	showInEditor:true
	energyRegen:-0.4
	copyFrom:seabird.ini

[attack]
	
	canAttack: true
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: true
	isFixedFiring: false
	turretTurnSpeed: 100
	maxAttackRange: 280


[movement]
	movementType: AIR
	moveSpeed: 2.9
	moveAccelerationSpeed: 0.3
	moveDecelerationSpeed: 0.0001
	maxTurnSpeed:0.7
	turnAcceleration: 0.5
	moveIgnoringBody:true
	moveIgnoringBody:false
	targetHeight:40
	slowDeathFall:true
	fallingAccelerationDead:9
	targetHeightDrift:1
	moveSlidingMode:false
	reverseSpeedPercentage:0.1
	moveSlidingDir:180
	joinsGroupFormations:true

[ai]
	upgradedFrom:seabird_common

[hiddenAction_back]
	autoTrigger:if self.resource(type="energy") <= 300
	clearAllWaypoints:true
	convertTo:seabird_backStrenth
[hiddenAction_backA]
	autoTrigger:if (distanceBetween(self, transporting) < 100 and self.hasActiveWaypoint(type="loadInto"))
	convertTo:seabird_back
[hiddenAction_toBack]
	autoTrigger:if self.hasParent()
	convertTo:seabird_transporting

[hiddenAction_target01]
autoTrigger:if distanceBetween(self, activeWaypointTarget) <= 150 and distanceBetween(self, activeWaypointTarget) >= 0 and not self.isAttacking() and not self.hasActiveWaypoint(type="loadInto") and not self.tags(includes="backToAirport")
clearActiveWaypoint:true
addWaypoint_target_mapMustBeReachable:true
addWaypoint_type:move
addWaypoint_position_relativeOffsetFromSelf:120,200

[hiddenAction_target02]
autoTrigger:if not self.isMoving() and not self.isAttacking() and not self.tags(includes="backToAirport")
clearActiveWaypoint:true
addWaypoint_target_mapMustBeReachable:true
addWaypoint_type:move
addWaypoint_position_relativeOffsetFromSelf:120,200
~~~~

#### `mods/未定计划1.0alpha/Units/Army/sea/T3/“海妖”无人机母舰/waterBoom/seabird_NoFull.ini`

~~~~ini
[core]
	name: seabird_NoFull
	displayText: “海鸟”无人僚机
	displayDescription: -由航母搭载的多用途无人僚机 \n-油没加完无法起飞
	class: CustomUnitMetadata
	showInEditor:false
	energyRegen:0.3
	copyFrom:seabird.ini
	tags:backToAirport
	selfRegenRate:0.05
	canNotBeGivenOrdersByPlayer:true
	# isUnselectable:true

[attack]
	
	canAttack: false
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: true
	isFixedFiring: false
	turretTurnSpeed: 100
	maxAttackRange: 280

[graphics]
	imageScale: 0.4
	total_frames: 1
	teamColoringMode:disabled
	image: Bodys.png
	image_wreak:  dead.png
	lock_body_rotation_with_main_turret: false
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:1
	shadowOffsetY:0

[movement]
	movementType: NONE
	moveSpeed: 0
	moveAccelerationSpeed: 5
	moveDecelerationSpeed: 5
	maxTurnSpeed:0
	turnAcceleration: 0.5
	moveIgnoringBody:true
	moveIgnoringBody:false
	targetHeight:0
	slowDeathFall:true
	fallingAccelerationDead:9
	targetHeightDrift:1
	moveSlidingMode:false
	reverseSpeedPercentage:0.1
	moveSlidingDir:180

[ai]
	upgradedFrom:seabird_common

[hiddenAction_flying]
	autoTrigger:if not self.hasParent()
	alsoTriggerAction:Control

[hiddenAction_Control]
	autoTrigger:if self.hasActiveWaypoint()
	clearAllWaypoints:true
	addWaypoint_type:loadInto
	addWaypoint_target_nearestUnit_tagged:airport 
	addWaypoint_target_nearestUnit_team:own
	addWaypoint_target_mapMustBeReachable:true

[hiddenAction_changeToEnergy]
	autoTrigger:if self.resource(type="energy") >= 800
	convertTo:seabird_transporting
~~~~

#### `mods/未定计划1.0alpha/Units/Army/sea/T3/“海妖”无人机母舰/waterBoom/seabird_transporting.ini`

~~~~ini
[core]
	name: seabird_transporting
	displayText: “海鸟”无人僚机
	displayDescription: -由航母搭载的多用途无人僚机
	class: CustomUnitMetadata
	showInEditor:false
	energyRegen:0.3
	copyFrom:seabird.ini
	tags:backToAirport
	selfRegenRate:0.05

[attack]
	
	canAttack: true
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: true
	isFixedFiring: false
	turretTurnSpeed: 100
	maxAttackRange: 280

[graphics]
	imageScale: 0.4
	total_frames: 1
	teamColoringMode:disabled
	image: Bodys.png
	image_wreak:  dead.png
	lock_body_rotation_with_main_turret: false
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:1
	shadowOffsetY:0

[movement]
	movementType: AIR
	moveSpeed: 1
	moveAccelerationSpeed: 5
	moveDecelerationSpeed: 5
	maxTurnSpeed:0.7
	turnAcceleration: 0.5
	moveIgnoringBody:true
	moveIgnoringBody:false
	targetHeight:40
	slowDeathFall:true
	fallingAccelerationDead:9
	targetHeightDrift:1
	moveSlidingMode:false
	reverseSpeedPercentage:0.1
	moveSlidingDir:180

[ai]
	upgradedFrom:seabird_common
[hiddenAction_takeFly]
	autoTrigger:if self.hasActiveWaypoint()
	disconnectFromParent:true
	alsoTriggerAction:flying
[hiddenAction_flying]
	autoTrigger:if not self.hasParent()
	convertTo:seabird_flying
# [hiddenAction_setOut]
# 	autoTrigger:if self

[hiddenAction_changeToEnergy]
	autoTrigger:if self.resource(type="energy") < 800
	convertTo:seabird_NoFull
~~~~

#### `mods/未定计划1.0alpha/Units/Army/sea/T3/“长剑”级护卫舰/waterBoom/waterBoom.ini`

~~~~ini
[core]

	name: waterBoom
	displayText: 深水炸弹
	displayDescription: -由舰艇布置的致命水中炸弹，对过路船只造成巨量伤害
	class: CustomUnitMetadata
	price: 1000,population=10,materials=10,pertroleum=10
	maxHp: 10000
	mass: 99999
	# techLevel: 1
	experimental: false
	buildSpeed: 8s
	radius: 8
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:sea,light,boom
	fogOfWarSightRange:0
	energyMax:300
	energyRegen:0.1
	energyNeedsToRechargeToFull:true
	energyRegenWhenRecharging:2.3
	# isUnselectable:true
	canNotBeDirectlyAttacked:true
	canNotBeGivenOrdersByPlayer:true
	disableAllUnitCollisions:true
	isBuilding:true

[graphics]
	imageScale: 0.3
	total_frames: 1
	teamColoringMode:disabled
	image: Bodys.png
	image_wreak:  dead.png
	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:1
	shadowOffsetY:0
	splastEffect:true

[attack]
	
	canAttack: true
	canAttackFlyingUnits: false
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: true
	
	isFixedFiring: false
	turretTurnSpeed: 100
	maxAttackRange: 35
	dieOnAttack:true	

[turret_land]
	x:0
	y:0
	size:0
	canAttackFlyingUnits: false
	canAttackLandUnits:true
	canAttackUnderwaterUnits:true
	delay:50
	projectile:1
	shoot_sound: large_gun_fire2
	shoot_sound_vol:1
	



[projectile_1]
	directDamage: 1000
	areaDamage: 1000
	life: 100
	speed: 10
	drawSize: 0
	explodeOnEndOfLife:true
	mutatorX_ifUnitWithTags:light,small
	mutatorX_directDamageMultiplier:1.5


[movement]
	movementType: WATER
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	maxTurnSpeed:0
	moveSlidingMode :true
	moveIgnoringBody:false
	targetHeightDrift:0.2
	targetHeight:-10

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000

	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0

	alwaysSinglePress:true

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3
~~~~

#### `mods/未定计划1.0alpha/Units/Army/sea/T3/“长剑”级护卫舰/yataghanBoat.ini`

~~~~ini
[core]

	name: yataghanBoat
	displayText: “长剑”级护卫舰
	displayDescription: -科技等级3 \n -主要担任海上护盾的职责，攻击其他海上舰艇或近海陆地兵种及设施，并且能布置水雷 \n -重型护卫舰
	class: CustomUnitMetadata
	price: 4500,population=50,materials=50,pertroleum=60
	maxHp: 39000
	mass: 29999
	maxShield:1000
	shieldRegen:0
	# techLevel: 1
	experimental: false
	buildSpeed: 30s
	radius: 50
	isBio: false
	isBug: false
	numBitsOnDeath: 5
	hideScorchMark: false
	tags:sea
	transportSlotsNeeded:3
	fogOfWarSightRange:25
	energyMax:300
	energyRegen:0.1
	energyNeedsToRechargeToFull:true
	energyRegenWhenRecharging:2.3
	isBuilder:true
	canRepairBuildings:true
	canRepairUnits:false
	autoRepair:false
	canReclaimResources:true
	canReclaimUnitsOnlyWithTags:boom
	canRepairUnitsOnlyWithTags:boom	
	
[canBuild_waterBoom]
	name:waterBoom

[canBuild_reclaim]
	name:reclaim
	pos:-1
# forceNano:true
[graphics]
	imageScale: 1.5
	total_frames: 1
	teamColoringMode:disabled
	image: Bodys.png
	image_wreak:  dead.png
	#shadowOffsetX:1
	image_turret:Turrets.png
	turretImageScale:0.6
	#shadowOffsetY:1

	lock_body_rotation_with_main_turret: false
	dustEffect:true
	dustEffectReverse:true
	image_shadow:AUTO
	shadowOffsetX:1
	shadowOffsetY:0
	splastEffect:true

[attack]
	
	canAttack: true
	canAttackFlyingUnits: true
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false
	
	isFixedFiring: false
	turretMultiTargeting: true
	turretTurnSpeed: 1
	maxAttackRange: 260
	# isFixedFiring:true
	# turretMultiTargeting:true
	turretMultiTargeting:true
	stopTargetingAfterFiring:true

[turret_land]
	x:0
	y:42
	shoot_flame: smoke
	shoot_light:#927604	
	image_drawOffsetY:5
	size:15
	recoilOffset: -1
	recoilOutTime: 3
	recoilReturnTime: 3
	canAttackFlyingUnits: false
	canAttackLandUnits:true
	canAttackUnderwaterUnits:false
	delay:50
	projectile:2
	shoot_sound: large_gun_fire2
	shoot_sound_vol:1
	energyUsage:100
[turret_reliem]
	x:0
	y:5
	invisible:true
	turnSpeed:500
	copyFrom:land
	isMainNanoTurret:true
	canAttack:false


[projectile_2]
	#torpedo
	directDamage: 1000
	areaDamage: 300
	life: 150
	speed: 8.5
	drawSize: 1
	image: 炮弹.png
	explodeOnEndOfLife:true
	mutatorX_ifUnitWithTags:light,small,building
	mutatorX_directDamageMultiplier:1.7


[effect_1]
	image:waketail.png
	drawUnderUnits:true
	atmospheric:true
	yOffsetRelative:10
	total_frames:1
	scaleFrom:0.1
	scaleTo:0.5
	alpha:0.1
[movement]
	movementType: WATER

	moveSpeed: 0.35
	moveAccelerationSpeed: 0.005
	moveDecelerationSpeed: 0.02
	joinsGroupFormations: true

	maxTurnSpeed:0.2
	moveSlidingMode :true
	moveIgnoringBody:false
	targetHeightDrift:0.2
	reverseSpeedPercentage:0.9

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000

	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0

	alwaysSinglePress:true

[ai]
	buildPriority:0.1
	useAsAttacker:true
	noneInBaseExtraPriority:0.1
	maxEachBase:3





	

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/airport/airportT1.ini`

~~~~ini

[core]

	name: airport-T1-NoFull
	displayText: 机场-T1
	displayDescription:  -停靠飞机，提供飞机空位，为停靠飞机进行加油和修复

	class: CustomUnitMetadata
	borrowResourcesWhileAlive:plant=-5
	price: 2500,population=20,materials=20,pertroleum=30
	maxHp: 23000
	mass: 9000
	generation_resources:-2,materials=-0.01,population=0.02,pertroleum=-0.015
	energyMax: 800
	energyRegen: 0.5
	energyNeedsToRechargeToFull: true
	footprint: -6,-2,6,2
	constructionFootprint:  -7,-3,7,3
	techLevel: 1
	buildSpeed: 20s
	radius: 90
	buildingSelectionOffset: -6
	isBuilding: true
	isBio: false
	numBitsOnDeath: 12
	fogOfWarSightRange:10
	tags: building,factory,airport
	exit_x: 0
	exit_y: 10
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true
	maxTransportingUnits:5
	transportUnitsKeepBuiltUnits:true
	transportUnitsAddUnloadOption:false
	transportUnitsBlockAirAndWaterUnits:false
	transportUnitsCanUnloadUnits:false
	transportUnitsHealBy:0.05
[action_1]
	convertTo: airport-T2-NoFull
	displayType: action
	price:  4000,population=50,materials=50,pertroleum=50
	text: 升级
	isLockedMessage:科技等级不够，请提高基地等级
	buildSpeed: 45s
	isLocked:if self.resource(type="grade") < 3
	ai_isHighPriority:true

# [canBuild_units]
# name:

[graphics]
	total_frames: 1
	imageScale:0.9
	image: 机场.png
	image_wreak: dead.png
	image_turret: NONE
	image_shadow: NONE

[attack]
	canAttack: false
	canAttackFlyingUnits: false
	canAttackLandUnits:   false
	canAttackUnderwaterUnits: false
	turretSize: 1
	turretTurnSpeed: 1
	maxAttackRange: 0
	shootDelay: 1s

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1

[movement]
	movementType: building 	
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	maxTurnSpeed: 0
	turnAcceleration: 0

[ai]
buildPriority: 0.6
noneGlobalExtraPriority: 0.7
maxEachBase: 1
maxGlobal:8
noneInBaseExtraPriority: 0.3

[attachment_1]
x:-100
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_2]
x:-50
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
# deattachIfWantingToMove:true

[attachment_3]
x:0
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
# deattachIfWantingToMove:true

[attachment_4]
x:50
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
# deattachIfWantingToMove:true

[attachment_5]
x:100
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
# deattachIfWantingToMove:true

[hiddenAction_change]
autoTrigger:if self.transportingCount() == 5
convertTo:airport-T1-Full

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/airport/airportT1Full.ini`

~~~~ini

[core]

	name: airport-T1-Full
	displayText: 机场-T1
	displayDescription: -停靠飞机，提供飞机空位，为停靠飞机进行加油和修复

	class: CustomUnitMetadata
	borrowResourcesWhileAlive:plant=-5
	price: 2500,population=20,materials=20,pertroleum=30
	maxHp: 23000
	mass: 9000
	generation_resources:-2,materials=-0.01,population=0.02,pertroleum=-0.02
	energyMax: 800
	energyRegen: 0.5
	energyNeedsToRechargeToFull: true
	footprint: -6,-2,6,2
	constructionFootprint:  -7,-3,7,3
	# buildingToFootprintOffsetX:0
	# buildingToFootprintOffsetY:0
	techLevel: 1
	buildSpeed: 20s
	radius: 90
	buildingSelectionOffset: -6
	isBuilding: true
	isBio: false
	numBitsOnDeath: 12
	fogOfWarSightRange:10
	showInEditor:false
	tags: building,factory
	exit_x: 0
	exit_y: 10
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true
	maxTransportingUnits:5
	transportUnitsKeepBuiltUnits:true
	transportUnitsAddUnloadOption:false
	# transportUnitsRequireTag:aircraft
	transportUnitsBlockAirAndWaterUnits:false
	transportUnitsCanUnloadUnits:false
	transportUnitsHealBy:0.05
[action_1]
	convertTo: airport-T2-NoFull
	displayType: action
	price:  7000,population=50,materials=50,pertroleum=50
	text: 升级
	isLockedMessage:科技等级不够，请提高基地等级
	buildSpeed: 45s
	isLocked:if self.resource(type="grade") < 3
	ai_isHighPriority:true

# [canBuild_units]
# name:

[graphics]
	total_frames: 1
	imageScale:0.9
	image: 机场.png
	image_wreak: dead.png
	image_turret: NONE
	image_shadow: NONE

[attack]
	canAttack: false
	canAttackFlyingUnits: false
	canAttackLandUnits:   false
	canAttackUnderwaterUnits: false
	turretSize: 1
	turretTurnSpeed: 1
	maxAttackRange: 0
	shootDelay: 1s

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1

[movement]
	movementType: building 	
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	maxTurnSpeed: 0
	turnAcceleration: 0

[ai]
buildPriority: 0.6
noneGlobalExtraPriority: 0.7
maxEachBase: 1
maxGlobal:8
noneInBaseExtraPriority: 0.3

[attachment_1]
x:-100
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_2]
x:-50
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_3]
x:0
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_4]
x:50
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_5]
x:100
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[hiddenAction_change]
autoTrigger:if self.transportingCount() < 5
convertTo:airport-T1-NoFull

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/airport/airportT2.ini`

~~~~ini

[core]

	name: airport-T2-NoFull
	displayText_zh: 机场-T2
	displayDescription:-停靠飞机，提供飞机空位，为停靠飞机进行加油和修复
	class: CustomUnitMetadata
	borrowResourcesWhileAlive:plant=-10

	price: 2501,population=20,materials=10,pertroleum=5
	maxHp: 29000
	mass: 9000
	maxTransportingUnits:10
	copyFrom:airportT1.ini
	transportUnitsCanUnloadUnits:false
	transportUnitsHealBy:0.05

[action_1]
	isVisible:false
	displayType: action
	price:  15000,population=200,materials=120,pertroleum=120
	text: 升级
	isLockedMessage:科技等级不够，请提高基地等级
	buildSpeed: 65s
	isLocked:if self.resource(type="grade") <= 4
	ai_isHighPriority:true
[ai]
	upgradedFrom:airport-T1-NoFull


[attachment_1]
x:-100
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_2]
x:-50
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_3]
x:0
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_4]
x:50
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_5]
x:100
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true
[attachment_6]
x:-100
y:-20
height:1
idleDir:0
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_7]
x:-50
y:-20
height:1
idleDir:0
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_8]
x:0
y:-20
height:1
idleDir:0
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_9]
x:50
y:-20
height:1
idleDir:0
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_10]
x:100
y:-20
height:1
idleDir:0
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[hiddenAction_change]
autoTrigger:if self.transportingCount() == 10
convertTo:airport-T2-Full

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/airport/airportT2Full.ini`

~~~~ini

[core]

	name: airport-T2-Full
	displayText_zh: 机场-T2
	displayDescription: -停靠飞机，提供飞机空位，为停靠飞机进行加油和修复
	class: CustomUnitMetadata
	showInEditor:false
	borrowResourcesWhileAlive:plant=-10

	price: 2501,population=20,materials=10,pertroleum=5
	maxHp: 29000
	mass: 9000
	maxTransportingUnits:10
	copyFrom:airportT1.ini
	tags: building,factory
	transportUnitsCanUnloadUnits:false
	transportUnitsHealBy:0.05
[canBuild_Army]
	name:seabird_backStrenth
[action_1]
	isVisible:false
	# convertTo: airport-T3
	displayType: action
	price:  7000,population=80,materials=80,pertroleum=90
	text: 升级
	isLockedMessage:科技等级不够，请提高基地等级
	buildSpeed: 65s
	isLocked:if self.resource(type="grade") <= 4
	ai_isHighPriority:true
[ai]
	upgradedFrom:airport-T1-NoFull


[attachment_1]
x:-100
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_2]
x:-50
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_3]
x:0
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_4]
x:50
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_5]
x:100
y:20
height:1
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_6]
x:-100
y:-20
height:1
idleDir:0
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_7]
x:-50
y:-20
height:1
idleDir:0
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_8]
x:0
y:-20
height:1
idleDir:0 	
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_9]
x:50
y:-20
height:1
idleDir:0
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_10]
x:100
y:-20
height:1
idleDir:0
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[hiddenAction_change]
autoTrigger:if self.transportingCount() < 10
convertTo:airport-T2-NoFull

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/airport/airportT3.ini`

~~~~ini
[core]
	dont_load:true
	name: airport-T3
	displayText_zh: 机场-T3
	displayDescription: -生产飞机并提供飞机空位 /n-为停靠飞机进行加油和修复
	class: CustomUnitMetadata
	borrowResourcesWhileAlive:plant=-10

	price: 2502,population=20,materials=10,pertroleum=5
	maxHp: 30000
	mass: 9000
	maxTransportingUnits:10
	
	copyFrom:airportT1.ini
[canBuild_Army]
	name:seabird_backStrenth
[action_1]
	isVisible:false
	isActive:false
	convertTo: airport-T3
	displayType: action
	price:  7000,population=80,materials=80,pertroleum=90
	text: 升级
	isLockedMessage:科技等级不够，请提高基地等级
	buildSpeed: 65s
	isLocked:if self.resource(type="grade") < 4
	ai_isHighPriority:true
[ai]
	upgradedFrom:airport-T2


[attachment_1]
x:-100
y:20
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_2]
x:-50
y:20
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_3]
x:0
y:20
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_4]
x:50
y:20
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_5]
x:100
y:20
idleDir:180
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true
[attachment_6]
x:-100
y:-20
idleDir:0
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_7]
x:-50
y:-20
idleDir:0
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_8]
x:0
y:-20
idleDir:0
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_9]
x:50
y:-20
idleDir:0
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[attachment_10]
x:100
y:-20
idleDir:0
lockRotation:true
isVisible:true
addTransportedUnits:true
setDrawLayerOnTop:true
canAttack:false
isUnselectable:false
deattachIfWantingToMove:true

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/重型机枪塔/turret_t1 copy.ini`

~~~~ini

[core]
    overrideAndReplace: c_turret_t1
    name:test01
    displayText:machineTurret
    displayText_zh: test
    price: 1
    maxHp: 999999
    mass:9999
    radius:100
    techLevel: 2
    buildSpeed: 1500s
    isBuilding:true
    tags:building,defender
    energyMax:2500
    energyNeedsToRechargeToFull:true
    energyRegen:0.1
    energyRegenWhenRecharging:2
    constructionFootprint:-1,-1,1,1
    generation_resources:999,population=99,materials=99,pertroleum=99
    autoRepair:true
    isBuilding:true
    nanoRange:1000
    nanoRepairSpeed:5
    selfRegenRate:0

[graphics]
    total_frames: 1
    image:body.png
    image_wreak:Turret.png
    image_turret: Turret.png

    #scaleImagesTo: 20
    scaleTurretImagesTo: 45
    #AUTO
    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1

[attack]
    canAttack: true
    canAttackFlyingUnits: true
    canAttackLandUnits:   true
    canAttackUnderwaterUnits: false
    turretSize: 25
    turretTurnSpeed: 6
    maxAttackRange: 600
    shootDelay: 3

[movement]
movementType:NONE

[turret_base]
    x:0
    y:0
    isMainNanoTurret:true
    invisible:true
[turret_1]
    x: 0
    y: 0
    shoot_sound:tank_firing
    shoot_sound_vol:1.1
    shoot_flame:small
    shoot_light:#FFEECCCC
    idleSweepAngle:40
    idleSweepDelay:210
    idleSweepSpeed:0.2
    recoilOffset: -0.5
    recoilOutTime: 6
    recoilReturnTime: 12
    size:34
    delay:2
    shoot_light:yellow
    energyUsage:2
    barrelOffsetX_onOddShots: 0
    aimOffsetSpread:0.3
    # isMainNanoTurret:true
    # canShoot:false
    projectile:2
    # canRepairBuildings:
[turret_2]
    copyFrom:1
    isMainNanoTurret:false
    canShoot:true
    slave:true
    invisible:true
    x: 0
    y: 0
    warmup:30
    attachedTo:1
    delay:4
[turret_3]
    invisible:true
    copyFrom:2
    x: 0
    y: 0
    warmup:60
    attachedTo:1
    delay:4
[turret_4]
    invisible:true
    copyFrom:2
    x: 0
    y: 0
    size:0
    warmup:60
    attachedTo:1
    delay:4
    energyUsage:1
    projectile:2
    canAttackFlyingUnits:false

# [turret_5]
#     invisible:true
#     copyFrom:2
#     x: 0
#     y: 0
#     warmup:60

[projectile_1]
    directDamage: 0
    areaDamage:500
    life: 200
    speed: 7
    frame: 1
    areaRadius:100
    lightSize:5
    lightColor: yellow
    drawSize: 1
    image:炮弹.png
    # turnSpeed:0
    # turnSpeedWhenNear:0
    # leadTargetingSpeedCalculation:0.5
    # targetGround:true
[projectile_2]
    directDamage:0
    areaDamage:1
    life: 200
    areaRadius:5000
    speed: 8
    frame: 1
    lightSize:.2
    lightColor: yellow
    drawSize: .7
    image:炮弹.png
    # turnSpeed:0.4
    # turnSpeedWhenNear:0.5
    # targetGround:true
    leadTargetingSpeedCalculation:10

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/合成油工厂/OilPlant-T2.ini`

~~~~ini

[core]
	name: OilPlant T2
	class: CustomUnitMetadata
	displayDescription: -Produce income
	displayText: 合成油工厂 T2
	displayDescription_zh: -缓慢合成石油
	price: 1000,population=5,materials=5
	maxHp: 17000
	mass: 9000
	techLevel: 1
	buildSpeed: 10s
	radius: 16
	generation_resources:-5,population=0.1,materials=-0.03,pertroleum=0.3
	isBuilding: true
	isBio: false
	numBitsOnDeath: 5
	tags:building
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true
	footprint: -2,-2,1,1
	constructionFootprint: -2,-2,2,2
	buildingToFootprintOffsetY:-1
	buildingToFootprintOffsetX:-1
	displayFootprint:-2,-2,1,1

#----Actions----

[hiddenAction_ai]
	autoTrigger: if self.isControlledByAI()
	requireConditional: if self.isControlledByAI()
	addResources: 10

[graphics]
	total_frames: 1
	teamColorsOnTurret: false
	imageScale: 1
	
	image:  FuelDepot2.png
	image_wreak:  NONE
	image_turret: NONE
	#AUTO
	image_shadow: NONE
	shadowOffsetX:0
	shadowOffsetY:0

[attack]
	canAttack: false
	canAttackFlyingUnits: true
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false
	turretSize: 0
	turretTurnSpeed: 6
	maxAttackRange: 0
	shootDelay: 80


[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
	[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1

[movement]
	movementType: NONE
	moveSpeed: 0
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.01
	maxTurnSpeed: 0
	turnAcceleration: 0.1

[ai]
	buildPriority: 0.8
	recommendedInEachBaseNum:1
	noneGlobalExtraPriority: 0.9
	noneInBaseExtraPriority:1
	maxEachBase: 4
	upgradedFrom:OilPlant T1

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/合成油工厂/OilPlant.ini`

~~~~ini

[core]
	name: OilPlant T1
	class: CustomUnitMetadata

	displayDescription: -Produce income
	displayText: 合成油工厂 T1
	displayDescription_zh: -缓慢合成石油

	price: 5000,population=10,materials=15
	maxHp: 10000
	mass: 9000

	techLevel: 1
	buildSpeed: 40s

	radius: 16
	generation_resources:-2,population=0.1,pertroleum=0.1,materials=-0.01
	footprint: -2,-2,1,1
	constructionFootprint: -2,-2,2,2
	buildingToFootprintOffsetY:-1
	buildingToFootprintOffsetX:-1
	displayFootprint:-2,-2,1,1
	
	isBuilding: true
	isBio: false
	numBitsOnDeath: 5

	tags:building	
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true
#----Actions----
# [hiddenAction_资源返还]
# autoTriggerOnEvent:destroyed
# addResources:BP=2

[hiddenAction_ai]
	autoTrigger: if self.isControlledByAI()
	requireConditional: if self.isControlledByAI()
	addResources: 10
#----/Actions----	
[graphics]
	total_frames: 1
	teamColorsOnTurret: false
	imageScale: 1
	image:  FuelDepot.png
	image_wreak:  NONE
	image_turret: NONE

	#AUTO
	image_shadow: NONE
	shadowOffsetX:0
	shadowOffsetY:0


[attack]
	canAttack: false
	canAttackFlyingUnits: true
	canAttackLandUnits:   true
	canAttackUnderwaterUnits: false

	turretSize: 0
	turretTurnSpeed: 6


	maxAttackRange: 0
	shootDelay: 80


[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
	[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1

[movement]
	movementType: NONE
	moveSpeed: 0
	moveAccelerationSpeed: 0.01
	moveDecelerationSpeed: 0.01
	maxTurnSpeed: 0
	turnAcceleration: 0.1


[ai]
	buildPriority: 0.9
	recommendedInEachBaseNum:4
	noneGlobalExtraPriority: 0.9
	noneInBaseExtraPriority:1
	maxEachBase: 4

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除

[action_upgrade]
	text: 升级为T2
	displayType: upgrade
	description: 提升2倍产油
	price: 15000, population=300,materials=200
	isLocked: if self.resource(type="grade", lessThan=4)
	convertTo:OilPlant T2
	isLockedMessage: 科技等级不足请提升基地等级！
	buildSpeed: 80s
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/地狱之塔/TowerOfHell.ini`

~~~~ini

[core]
    name:ToweOfHell
    displayText:machineTurret
    displayText_zh: 地狱之塔-单头
    price: 36000,population=700,materials=500,pertroleum=500
    maxHp: 60000
    mass:9000
    radius:20
    techLevel: 1
    buildSpeed: 80s
    isBuilding:true
    tags:building,defender
    footprint: -1,0,0,1
    constructionFootprint: -1,0,1,2
    displayFootprint:-1,-1,1,1
    buildingToFootprintOffsetX:10
    buildingToFootprintOffsetY:-10
    displayDescription: 伤害会持续提高，秒伤30~1500


[graphics]
total_frames: 1
image:Tower2.png
image_wreak:Tower_dead.png
image_turret: Turrets.png

#scaleImagesTo: 20
#scaleTurretImagesTo: 9
#AUTO
image_shadow: AUTO
shadowOffsetX:2
shadowOffsetY:1

[attack]
canAttack: true
canAttackFlyingUnits: true
canAttackLandUnits:   true
canAttackUnderwaterUnits: false
turretSize: 25
turretTurnSpeed: 6
maxAttackRange: 300

[movement]
movementType:NONE

[turret_1]
    invisible:true
    x: 0
    y: 0
    shoot_sound:firing3
    shoot_sound_vol:0.3
    shoot_flame:small
    shoot_light:#FFEECCCC
    idleDir:2
    turnSpeed:0
    image_drawOffsetY:20
    canAttack:false
[attachment_Turret]
    x:0
    y:20
    onCreateSpawnUnitOf:ToweOfHellTurret
    # isVisible:true
    isUnselectable:true
    setDrawLayerOnTop:true
    canBeAttackedAndDamaged:false
    
[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1
    
# [action_多头模式]
#     buildSpeed:0.5s
#     alwaysSinglePress:true
#     description:切换为多目标模式
#     addEnergy:300
#     isLocked:if self.isAttacking()
#     isLockedMessage:正在使用， 无法切换形态
#     convertTo:ToweOfManyHell

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(laterThanSeconds=3)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/地狱之塔/TowerOfManyHell.ini`

~~~~ini

[core]
    name:ToweOfManyHell
    displayText:machineTurret
    displayText_zh: 地狱之塔-多头
    price: 10000,population=50,materials=50,pertroleum=1000
    maxHp: 20000
    mass:9000
    radius:20
    techLevel: 1
    buildSpeed: 80s
    isBuilding:true
    tags:building,defender
    footprint: -1,-1,1,2
    constructionFootprint: -1,-1,1,1
    displayDescription: 伤害会持续提高，秒伤30~1500


[graphics]
total_frames: 1
image:Tower2.png
image_wreak:Tower_dead.png
image_turret: Turrets.png

#scaleImagesTo: 20
#scaleTurretImagesTo: 9
#AUTO
image_shadow: AUTO
shadowOffsetX:2
shadowOffsetY:1

[attack]
canAttack: true
canAttackFlyingUnits: false
canAttackLandUnits:   true
canAttackUnderwaterUnits: false
turretSize: 25
turretTurnSpeed: 6

maxAttackRange: 800

[movement]
movementType:NONE

[turret_1]
    invisible:true
    x: 0
    y: 0
    shoot_sound:firing3
    shoot_sound_vol:0.3
    shoot_flame:small
    shoot_light:#FFEECCCC
    idleDir:2
    turnSpeed:0
    image_drawOffsetY:20
    canAttack:false
[attachment_Turret]
    x:0
    y:20
    onCreateSpawnUnitOf:ToweOfHellTurrets
    # isVisible:true
    isUnselectable:true
    setDrawLayerOnTop:true
    canBeAttackedAndDamaged:false
    
[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
[action_单头模式]
    buildSpeed:0.5s
    alwaysSinglePress:true
    description:切换为单一目标模式
    addEnergy:300
    isLocked:if self.isAttacking()
    isLockedMessage:正在使用， 无法切换形态
    convertTo:ToweOfHell

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(laterThanSeconds=3)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/地狱之塔/Turret.ini`

~~~~ini

[core]
    name:ToweOfHellTurret
    displayText:machineTurret
    displayText_zh: 地狱之塔-单头的头
    price: 1,population=50,materials=50,pertroleum=1000
    maxHp: 20000
    mass:9000
    radius:20
    techLevel: 1
    buildSpeed: 80s
    tags:building,defender
    isBuilding:true
    energyMax:300
    autoTriggerCooldownTime:0.1s


    [graphics]
    total_frames: 3
    image: Turrets.png
    default_frame:0
    #scaleImagesTo: 20
    #scaleTurretImagesTo: 9
    #AUTO
    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1
    disableLowHpFire:true
    disableLowHpSmoke:true

[attack]
    canAttack: true
    canAttackFlyingUnits: true
    canAttackLandUnits:   true
    canAttackUnderwaterUnits: false
    turretSize: 25
    turretTurnSpeed: 6
    maxAttackRange: 305
    shootDelay: 18

[movement]
    movementType:NONE

[turret_1]
    x: 0
    y: 0
    invisible:true
    shoot_sound:第一阶段.wav
    shoot_sound_vol:0.5
    shoot_flame:none
    turnSpeed:100
    size:1
    delay:0.5s


[projectile_1]
    directDamage: 120
    life: 32
    speed: 6
    frame: 1
    laserEffect:true
    instant:true
    color: yellow
    instantReuseLast: true
    disableLeadTargeting:true
    image:炮弹2.png
    beamImage: 炮弹2.png
    beamImageEnd:   SHARED:beam1_end.png
    beamImageStart: SHARED:beam1_start.png
    beamImageStartRotated:true
    beamImageEndRotated:true
    beamImageOffsetRate:2
    explodeEffect:none
    flameWeapon:true
    instantReuseLast_alsoChangeTurretAim:false
    drawSize:0.1
[hiddenAction_攻击时间计算]
    autoTrigger:if self.isAttacking()
    addEnergy:-15


[hiddenAction_伤害提高]
    autoTrigger:if self.energy() <= 0
    convertTo:ToweOfHellTurret2
    # showMessageToPlayer:我操你妈s
    addEnergy:300
    playSoundAtUnit:红温_1.wav
    
[hiddenAction_恢复]
    autoTrigger:if not self.isAttacking()
    addEnergy:300

[animation_1]
    onActions:idle, attack
    body_0.8s: {frame: 3}
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/地狱之塔/Turret2.ini`

~~~~ini

[core]
    name:ToweOfHellTurret2
    displayText:machineTurret
    displayText_zh: 地狱之塔-单头的头
    
    price: 1,population=50,materials=50,pertroleum=1000
    maxHp: 20000
    mass:9000
    radius:20
    techLevel: 1
    buildSpeed: 80s
    tags:building,defender
    isBuilding:true
    energyMax:300
    autoTriggerCooldownTime:0.1s


[graphics]
    total_frames: 3
    image: Turrets.png
    default_frame:0
    # scaleImagesTo: 30
    #scaleTurretImagesTo: 9
    #AUTO
    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1
    disableLowHpFire:true
    disableLowHpSmoke:true

[attack]
    canAttack: true
    canAttackFlyingUnits: true
    canAttackLandUnits:   true
    canAttackUnderwaterUnits: false
    turretSize: 25
    turretTurnSpeed: 6
    maxAttackRange: 305
    shootDelay: 18

[movement]
    movementType:NONE

[turret_1]
    x: 0
    y: 0
    invisible:true
    shoot_sound:第二阶段.wav
    shoot_sound_vol:0.5
    shoot_flame:none
    turnSpeed:100
    size:1
    delay:0.5s
    # warmup:10
    # warmupNoReset:true
    # warmupCallDownRate:1
    # shoot_light: yellow


[projectile_1]
    directDamage: 280
    life: 32
    speed: 6
    frame: 1
    laserEffect:true
    instant:true
    color: yellow
    instantReuseLast: true
    disableLeadTargeting:true
    image:炮弹1.png
    beamImage: 炮弹1.png
    beamImageEnd:   SHARED:beam1_end.png
    beamImageStart: SHARED:beam1_start.png
    # beamImageStartRotated:true
    # beamImageEndRotated:true
    beamImageOffsetRate:5
    explodeEffect:none
    flameWeapon:true
    instantReuseLast_alsoChangeTurretAim:false
    drawSize:5

[hiddenAction_攻击时间计算]
    autoTrigger:if self.isAttacking()
    addEnergy:-8

[hiddenAction_伤害提高]
    autoTrigger:if self.energy() <= 0
    convertTo:ToweOfHellTurret3
    # showMessageToPlayer:我操你妈
    addEnergy:300
    playSoundAtUnit:彻底红温.wav
    
[hiddenAction_恢复]
autoTrigger:if not self.isAttacking() or attacking.hp <= 5
    autoTriggerOnEvent:killedAnyUnit
    addEnergy:300
    convertTo:ToweOfHellTurret

[animation_1]
    onActions:idle, attack
    body_0.8s: {frame: 3}
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/地狱之塔/Turret3.ini`

~~~~ini

[core]
    name:ToweOfHellTurret3
    displayText:machineTurret
    displayText_zh: 地狱之塔-单头的头
    price: 1,population=50,materials=50,pertroleum=1000
    maxHp: 20000
    mass:9000
    radius:20
    techLevel: 1
    buildSpeed: 80s
    tags:building,defender
    isBuilding:true
    energyMax:300
    autoTriggerCooldownTime:0.1s

[graphics]
    total_frames: 3
    image: Turrets.png
    default_frame:0
    # scaleImagesTo: 40
    #scaleTurretImagesTo: 9
    #AUTO
    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1
    disableLowHpFire:true
    disableLowHpSmoke:true

[attack]
    canAttack: true
    canAttackFlyingUnits: true
    canAttackLandUnits:   true
    canAttackUnderwaterUnits: false
    turretSize: 25
    turretTurnSpeed: 6
    maxAttackRange: 305
    shootDelay: 1

[movement]
    movementType:NONE

[turret_1]
    x: 0
    y: 0
    invisible:true
    shoot_sound:第三阶段.wav
    shoot_sound_vol:0.2
    shoot_flame:none
    turnSpeed:100
    size:1
    delay:0.1s
    # warmup:10
    # warmupNoReset:true
    # warmupCallDownRate:1
    # shoot_light:yellow


[projectile_1]
    directDamage: 1500
    life: 32
    speed: 0.1
    frame: 4
    laserEffect:true
    instant:true
    color: yellow
    instantReuseLast: true
    disableLeadTargeting:true
    image:炮弹6.png
    beamImage: 炮弹6.png
    beamImageEnd:   SHARED:beam1_end.png
    beamImageStart: SHARED:beam1_start.png
    beamImageStartRotated:true
    # beamImageEndRotated:true
    beamImageOffsetRate:2
    explodeEffect:none
    flameWeapon:true
    instantReuseLast_alsoChangeTurretAim:false
    
    drawSize:1


    
[hiddenAction_恢复]
    autoTrigger:if not self.isAttacking() or attacking.hp <= 5
    autoTriggerOnEvent:killedAnyUnit
    addEnergy:300
    convertTo:ToweOfHellTurret

[animation_1]
    onActions:idle, attack
    body_0.8s: {frame: 3}
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/地狱之塔/Turrets.ini`

~~~~ini

[core]
    name:ToweOfHellTurrets
    displayText:machineTurret
    displayText_zh: 地狱之塔-多头的头
    price: 1,population=50,materials=50,pertroleum=1000
    maxHp: 20000
    mass:9000
    radius:20
    techLevel: 1
    buildSpeed: 80s
    tags:building,defender
    isBuilding:true
    energyMax:300

[graphics]
    total_frames: 3
    image: Turrets.png
    default_frame:0
    # scaleImagesTo: 40
    #scaleTurretImagesTo: 9
    #AUTO
    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1
    disableLowHpFire:true
    disableLowHpSmoke:true

[attack]
    canAttack: true
    canAttackFlyingUnits: true
    canAttackLandUnits:   true
    canAttackUnderwaterUnits: false
    turretSize: 25
    turretTurnSpeed: 6
    maxAttackRange: 800
    shootDelay: 18
    turretMultiTargeting:true

[movement]
    movementType:NONE

[turret_1]
    x: 0
    y: 0
    invisible:true
    shoot_sound:第一阶段.wav
    shoot_sound_vol:0.5
    shoot_flame:none
    turnSpeed:100
    size:1
    delay:0.5s
    canOnlyAttackUnitsWithoutTags:af02,af03
    # warmup:10
    # warmupNoReset:true
    # warmupCallDownRate:1
[turret_2]
    x: 0
    y: 0
    copyFrom:1
    canAttackCondition:if numberOfUnitsInEnemyTeam(greaterThan=1, withinRange=800)
[turret_3]
    x: 0
    y: 0
    copyFrom:1
    canAttackCondition:if numberOfUnitsInEnemyTeam(greaterThan=2, withinRange=800)
[turret_4]
    x: 0
    y: 0
    copyFrom:1
    canAttackCondition:if numberOfUnitsInEnemyTeam(greaterThan=3, withinRange=800)
[turret_5]
    x: 0
    y: 0
    copyFrom:1
    canAttackCondition:if numberOfUnitsInEnemyTeam(greaterThan=4, withinRange=800)

[projectile_1]
    directDamage: 200
    life: 32
    speed: 6
    frame: 1
    laserEffect:true
    instant:true
    color: yellow
    instantReuseLast: true
    disableLeadTargeting:true
    image:炮弹2.png
    beamImage: 炮弹2.png
    beamImageEnd:   SHARED:beam1_end.png
    beamImageStart: SHARED:beam1_start.png
    beamImageStartRotated:true
    beamImageEndRotated:true
    beamImageOffsetRate:4
    explodeEffect:none
    drawSize:1


    
[animation_1]
    onActions:idle, attack
    body_0.8s: {frame: 3}
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/基地/BBT1.ini`

~~~~ini

[core]
	overrideAndReplace: commandCenter
	name: BBT1
	displayText: Headquarters
	displayDescription: -Main structure \n -Generates credits
	displayText_zh: 基地T1
	displayDescription_zh: -核心建筑 \n -产生资金、人口、物资\n资金上限2w
	class: CustomUnitMetadata
	generation_resources: 9, population=0.4,materials=0.3
	borrowResourcesWhileBuilt:population=-50,materials=-50,pertroleum=-10,grade=-2
	price: 2000
	maxHp: 100000
	mass: 9000
	footprint: -1,-1,1,1
	constructionFootprint: -1,-1,1,2
	buildingToFootprintOffsetY:5
	techLevel: 1
	buildSpeed: 60s
	radius: 30
	buildingSelectionOffset: 0

	isBuilding: true
	isBio: false
	# 死亡产生碎片
	numBitsOnDeath: 12
	explodeTypeOnDeath:building
	# 视野
	fogOfWarSightRange:20
	tags: building,basic
	exit_x: 0
	exit_y: 10
	# canBuild_1_name:builderM
	# canBuild_1_pos:1
	# canBuild_2_name:builde
	# canBuild_2_pos:1
	maxShield:5000
	shieldRegen:0.1
	# startShieldAtZero:true

[canBuild_basical]
name:builderM, setRally
forceNano:false

[hiddenAction_ai]
	autoTrigger: if self.isControlledByAI()
	requireConditional: if self.isControlledByAI()
	addResources: 15

# [hiddenAction_资源返还]
# autoTriggerOnEvent:destroyed
# setResourcesWithLogic:credits=0,population=0,materials=0,pertroleum=0,grade=0
# buildSpeed:0.5s

[hiddenAction_limit_1]
	# autoTrigger:if self.resource(type="population",greaterThan=300) 
	autoTrigger:if self.resource(type="population") >= self.resource(type="materials")*2 and self.resource(type="materials") > 0 and self.resource(type="population")  > 0
	showMessageToPlayer:人口超过阈值，资源获取下降
	addResources:-2
	addResourcesWithLogic:population=-self.resource(type="materials")
	buildSpeed:0.1s
[hiddenAction_limit_1_1]
	# autoTrigger:if self.resource(type="population",greaterThan=300) 
	autoTrigger:if self.resource(type="population") >= self.resource(type="materials")*2 and self.resource(type="materials") <= 0 and self.resource(type="population")  > 0
	showMessageToPlayer:人口超过阈值，资源获取下降
	addResources:-2
	addResourcesWithLogic:population=self.resource(type="materials")
	buildSpeed:0.1s

[hiddenAction_limit_2]
	autoTrigger:if self.resource(type="credits") > self.resource(type="materials")*2000
	showMessageToPlayer:通货膨胀
	addResourcesWithLogic:credits=-self.resource(type="materials")*80,materials=self.resource(type="credits")*0.0001
	buildSpeed:0.1s

# [hiddenAction_limit_3]
# autoTrigger:if self.resource(type="credits") < self.resource(type="materials")*80
# showMessageToAllPlayers:通货膨胀：供过于求
# addResourcesWithLogic:materials=-self.resource(type="credits")/5000
# buildSpeed:1s

[hiddenAction_limit_self]
	autoTrigger:if self.resource(type="credits") > 20000
	setResourcesWithLogic:credits=20000
	buildSpeed:0.1s

[hiddenAction_promote]
	autoTrigger:if self.resource(type="population") <= self.resource(type="materials")/1.5
	showMessageToPlayer:资源非常多，促进人口增长
	addResourcesWithLogic:population=self.resource(type="materials")*0.1,materials=-self.resource(type="population")*0.03
	buildSpeed:0.1s
[hiddenAction_limit_3]
	autoTrigger:if self.resource(type="population") > 500 and self.resource(type="population") > 0
	showMessageToPlayer:人口超过多，增长减缓
	addResourcesWithLogic:population=-self.resource(type="materials")*0.1,materials=-self.resource(type="population")*0.2


[action_2]
	convertTo:  BBT2
	text:  People s Republic of China
	text_zh: 升级 T2
	displayType: upgrade
	buildSpeed: 10s
	price: 5000, population=50,materials=25
	addResources:grade=3
	highPriorityQueue: true
	ai_isHighPriority:true

# [action_test01]
# 	text:test01
# 	setResourcesWithLogic:credits=10000000
# 	buildSpeed:0.5s
# [action_test02]
# 	text:test02
# 	setResourcesWithLogic:population=0
# 	buildSpeed:0.5s
# [action_test03]
# 	text:test03
# 	setResourcesWithLogic:materials=0
# 	buildSpeed:0.5s
#----BUILDS----
	
#----/BUILDS----

[graphics]
	total_frames: 5
	imageScale:0.8
	image: HQFRCH.png
	image_back: HQBack.png
	image_wreak: HQWreck.png
	image_turret: NONE
	image_shadow: NONE

	animation_idle_start: 0
	animation_idle_end: 4
	animation_idle_speed: 10

	animation_idle_pingPong: false


[attack]
	canAttack: false
	canAttackFlyingUnits: false
	canAttackLandUnits:   false
	canAttackUnderwaterUnits: false
	turretSize: 0
	turretTurnSpeed: 0
	maxAttackRange: 0
	shootDelay: 0

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110) 
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	addResourcesWithLogic:shield=100
	# alwaysSinglePress:true
# [hiddenAction_sheildOut]
# 	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
# 	# spawnUnits:tank
# 	# nearestUnit(withinRange=100).addResources:shield=200
# 	setResourcesWithLogic:shield=0
# 	alwaysSinglePress:true
	
[movement]
	movementType: NONE
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	maxTurnSpeed: 0
	turnAcceleration: 0

[ai]
	buildPriority: 0.1
	noneGlobalExtraPriority: 0.9
	maxEachBase: 1
	noneInBaseExtraPriority: 0.1
	ai_upgradePriority: 0.2

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/基地/BBT2.ini`

~~~~ini

[core]

	name: BBT2
	displayText: Headquarters
	displayDescription: -Main structure \n -Generates credits
	displayText_zh: 基地T2
	displayDescription_zh: -核心建筑 \n -产生资金、人口、物资\n资金上限5w
	class: CustomUnitMetadata
	generation_resources: 10, population=0.7,materials=0.4
	borrowResourcesWhileBuilt:population=-50,materials=-50,pertroleum=-10
	price: 2000
	maxHp: 150000
	mass: 9000
	footprint: -1,-1,1,1
	constructionFootprint: -1,-1,1,2
	buildingToFootprintOffsetY:5
	techLevel: 1
	buildSpeed: 60s
	radius: 30
	buildingSelectionOffset: 0

	isBuilding: true
	isBio: false
	# 死亡产生碎片
	numBitsOnDeath: 12
	# 视野
	fogOfWarSightRange:20
	tags: building,basic
	exit_x: 0
	exit_y: 10
	maxShield:5000
	shieldRegen:0.1
	# startShieldAtZero:true
[canBuild_basic]
name:builderM, setRally

[hiddenAction_ai]
autoTrigger: if self.isControlledByAI()
requireConditional: if self.isControlledByAI()
addResources: 15

# [hiddenAction_资源返还]
# autoTriggerOnEvent:destroyed
# setResourcesWithLogic:credits=0,population=0,materials=0,pertroleum=0,grade=0
# buildSpeed:0.5s

[hiddenAction_limit_1]
	# autoTrigger:if self.resource(type="population",greaterThan=300) 
	autoTrigger:if self.resource(type="population") >= self.resource(type="materials")*2 and self.resource(type="materials") > 0 and self.resource(type="population")  > 0
	showMessageToPlayer:人口超过阈值，资源获取下降
	addResources:-2
	addResourcesWithLogic:population=-self.resource(type="materials"),materials=-self.resource(type="population")*0.01
	buildSpeed:0.1s
[hiddenAction_limit_1_1]
	# autoTrigger:if self.resource(type="population",greaterThan=300) 
	autoTrigger:if self.resource(type="population") >= self.resource(type="materials")*2 and self.resource(type="materials") <= 0 and self.resource(type="population")  > 0
	showMessageToPlayer:人口超过阈值，资源获取下降
	addResources:-2
	addResourcesWithLogic:population=self.resource(type="materials")
	buildSpeed:0.1s

[hiddenAction_limit_2]
autoTrigger:if self.resource(type="credits") > self.resource(type="materials")*3000
showMessageToPlayer:通货膨胀
addResourcesWithLogic:credits=-self.resource(type="materials")*80,materials=self.resource(type="credits")*0.0001
buildSpeed:0.1s

# [hiddenAction_limit_3]
# autoTrigger:if self.resource(type="credits") < self.resource(type="materials")*80
# showMessageToAllPlayers:通货膨胀：供过于求
# addResourcesWithLogic:materials=-self.resource(type="credits")/5000
# buildSpeed:1s

[hiddenAction_limit_self]
autoTrigger:if self.resource(type="credits") > 50000
setResourcesWithLogic:credits=50000
buildSpeed:0.1s

[hiddenAction_promote]
autoTrigger:if self.resource(type="population") <= self.resource(type="materials")/1.5
showMessageToPlayer:资源非常多，促进人口增长
addResourcesWithLogic:population=self.resource(type="materials")*0.1,materials=-self.resource(type="population")*0.03
buildSpeed:0.1s

[hiddenAction_limit_3]
	autoTrigger:if self.resource(type="population") > 750
	showMessageToPlayer:人口超过多，增长减缓
	addResourcesWithLogic:population=-self.resource(type="materials")*0.1,materials=-self.resource(type="population")*0.2
[action_2]
convertTo:  BBT3
text:  People s Republic of China
text_zh: 升级 T3
displayType: upgrade
buildSpeed: 15s
price: 10000, population=75,materials=50
highPriorityQueue: true
ai_isHighPriority:true
addResources:grade=1

#----BUILDS----
	
#----/BUILDS----

[graphics]
	total_frames: 5
	imageScale:0.8
	image: HQFRCH.png
	image_back: HQBack.png
	image_wreak: HQWreck.png
	image_turret: NONE
	image_shadow: NONE

	animation_idle_start: 0
	animation_idle_end: 4
	animation_idle_speed: 10

	animation_idle_pingPong: false


[attack]
canAttack: false
canAttackFlyingUnits: false
canAttackLandUnits:   false
canAttackUnderwaterUnits: false
turretSize: 1
turretTurnSpeed: 1
maxAttackRange: 0
shootDelay: 1s

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	addResourcesWithLogic:shield=100
	# alwaysSinglePress:true
# [hiddenAction_sheildOut]
# 	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
# 	# spawnUnits:tank
# 	# nearestUnit(withinRange=100).addResources:shield=200
# 	setResourcesWithLogic:shield=0
# 	alwaysSinglePress:true
	
[movement]
	movementType: BUILDING
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	maxTurnSpeed: 0
	turnAcceleration: 0

[ai]
buildPriority: 0.1
noneGlobalExtraPriority: 0.9
maxEachBase: 1
noneInBaseExtraPriority: 0.1
ai_upgradePriority: 0.2
upgradedFrom:BBT1

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/基地/BBT3.ini`

~~~~ini

[core]

	name: BBT3
	displayText: Headquarters
	displayDescription: -Main structure \n -Generates credits
	displayText_zh: 基地T3
	displayDescription_zh: -核心建筑 \n -产生资金、人口、物资\n资金上限7w
	class: CustomUnitMetadata
	generation_resources: 12, population=0.9,materials=0.7
	borrowResourcesWhileBuilt:population=-50,materials=-50,pertroleum=-10
	price: 2000
	maxHp: 200000
	mass: 9000
	footprint: -1,-1,1,1
	constructionFootprint: -1,-1,1,2
	buildingToFootprintOffsetY:5
	techLevel: 1
	buildSpeed: 60s
	radius: 30
	buildingSelectionOffset: 0

	isBuilding: true
	isBio: false
	# 死亡产生碎片
	numBitsOnDeath: 12
	# 视野
	fogOfWarSightRange:20
	tags: building,basic
	exit_x: 0
	exit_y: 10
	maxShield:5500
	shieldRegen:0.15
	# startShieldAtZero:true
[canBuild_basic]
name:builderM,setRally

[hiddenAction_ai]
autoTrigger: if self.isControlledByAI()
requireConditional: if self.isControlledByAI()
addResources: 15

# [hiddenAction_资源返还]
# autoTriggerOnEvent:destroyed
# setResourcesWithLogic:credits=0,population=0,materials=0,pertroleum=0,grade=0
# buildSpeed:0.5s

[hiddenAction_limit_1]
	# autoTrigger:if self.resource(type="population",greaterThan=300) 
	autoTrigger:if self.resource(type="population") >= self.resource(type="materials")*2 and self.resource(type="materials") > 0 and self.resource(type="population")  > 0
	showMessageToPlayer:人口超过阈值，资源获取下降
	addResources:-2
	addResourcesWithLogic:population=-self.resource(type="materials"),materials=-self.resource(type="population")*0.03
	buildSpeed:0.1s
[hiddenAction_limit_1_1]
	# autoTrigger:if self.resource(type="population",greaterThan=300) 
	autoTrigger:if self.resource(type="population") >= self.resource(type="materials")*2 and self.resource(type="materials") <= 0 and self.resource(type="population")  > 0
	showMessageToPlayer:人口超过阈值，资源获取下降
	addResources:-2
	addResourcesWithLogic:population=self.resource(type="materials")
	buildSpeed:0.1s

[hiddenAction_limit_2]
autoTrigger:if self.resource(type="credits") > self.resource(type="materials")*4000
showMessageToPlayer:通货膨胀
addResourcesWithLogic:credits=-self.resource(type="materials")*80,materials=self.resource(type="credits")*0.0001
buildSpeed:0.1s

# [hiddenAction_limit_3]
# autoTrigger:if self.resource(type="credits") < self.resource(type="materials")*80
# showMessageToAllPlayers:通货膨胀：供过于求
# addResourcesWithLogic:materials=-self.resource(type="credits")/5000
# buildSpeed:1s

[hiddenAction_limit_self]
autoTrigger:if self.resource(type="credits") > 70000
setResourcesWithLogic:credits=70000
buildSpeed:0.1s

[hiddenAction_promote]
autoTrigger:if self.resource(type="population") <= self.resource(type="materials")/1.5
showMessageToPlayer:资源非常多，促进人口增长
addResourcesWithLogic:population=self.resource(type="materials")*0.1,materials=-self.resource(type="population")*0.03

[hiddenAction_limit_3]
	autoTrigger:if self.resource(type="population") > 1000
	showMessageToPlayer:人口超过多，增长减缓
	addResourcesWithLogic:population=-self.resource(type="materials")*0.1,materials=-self.resource(type="population")*0.2
[action_2]
convertTo:  BBT4
text:  People s Republic of China
text_zh: 升级 T4
displayType: upgrade
buildSpeed: 20s
price: 20000, population=100,materials=80
highPriorityQueue: true
ai_isHighPriority:true
addResources:grade=1

#----BUILDS----
	
#----/BUILDS----

	[graphics]
	total_frames: 5
	imageScale:0.8
	image: HQFRCH.png
	image_back: HQBack.png
	image_wreak: HQWreck.png
	image_turret: NONE
	image_shadow: NONE

	animation_idle_start: 0
	animation_idle_end: 4
	animation_idle_speed: 10

	animation_idle_pingPong: false


[attack]
canAttack: false
canAttackFlyingUnits: false
canAttackLandUnits:   false
canAttackUnderwaterUnits: false
turretSize: 1
turretTurnSpeed: 1
maxAttackRange: 0
shootDelay: 1s

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	addResourcesWithLogic:shield=100
	# alwaysSinglePress:true
# [hiddenAction_sheildOut]
# 	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
# 	# spawnUnits:tank
# 	# nearestUnit(withinRange=100).addResources:shield=200
# 	setResourcesWithLogic:shield=0
# 	alwaysSinglePress:true
	
[movement]
	movementType: BUILDING
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	maxTurnSpeed: 0
	turnAcceleration: 0

[ai]
buildPriority: 0.1
noneGlobalExtraPriority: 0.9
maxEachBase: 1
noneInBaseExtraPriority: 0.1
ai_upgradePriority: 0.2
upgradedFrom:BBT1


[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/基地/BBT4.ini`

~~~~ini

[core]

	name: BBT4
	displayText: Headquarters
	displayDescription: -Main structure \n -Generates credits
	displayText_zh: 基地T4
	displayDescription_zh: -核心建筑 \n -产生资金、人口、物资\n资金上限10w
	class: CustomUnitMetadata
	generation_resources: 15, population=1.1,materials=0.9
	borrowResourcesWhileBuilt:population=-50,materials=-50,pertroleum=-10
	price: 2000
	maxHp: 250000
	mass: 9000
	footprint: -1,-1,1,1
	constructionFootprint: -1,-1,1,2
	#buildingToFootprintOffsetX:10
	buildingToFootprintOffsetY:5
	techLevel: 1
	buildSpeed: 60s
	radius: 30
	buildingSelectionOffset: 0

	isBuilding: true
	isBio: false
	# 死亡产生碎片
	numBitsOnDeath: 12
	# 视野
	fogOfWarSightRange:20
	tags: building,basic
	exit_x: 0
	exit_y: 10
	maxShield:6000
	shieldRegen:0.2
	# startShieldAtZero:true
[canBuild_basic]
name:builderM,setRally

[hiddenAction_ai]
autoTrigger: if self.isControlledByAI()
requireConditional: if self.isControlledByAI()
addResources: 15

# [hiddenAction_资源返还]
# autoTriggerOnEvent:destroyed
# setResourcesWithLogic:credits=0,population=0,materials=0,pertroleum=0,grade=0


[hiddenAction_limit_1]
	# autoTrigger:if self.resource(type="population",greaterThan=300) 
	autoTrigger:if self.resource(type="population") >= self.resource(type="materials")*2 and self.resource(type="materials") > 0 and self.resource(type="population")  > 0
	showMessageToPlayer:人口超过阈值，资源获取下降
	addResources:-2
	addResourcesWithLogic:population=-self.resource(type="materials"),materials=-self.resource(type="population")*0.04
	buildSpeed:0.1s
[hiddenAction_limit_1_1]
	# autoTrigger:if self.resource(type="population",greaterThan=300) 
	autoTrigger:if self.resource(type="population") >= self.resource(type="materials")*2 and self.resource(type="materials") <= 0 and self.resource(type="population")  > 0
	showMessageToPlayer:人口超过阈值，资源获取下降
	addResources:-2
	addResourcesWithLogic:population=self.resource(type="materials")
	buildSpeed:0.1s

[hiddenAction_limit_2]
autoTrigger:if self.resource(type="credits") > self.resource(type="materials")*5000
showMessageToPlayer:通货膨胀
addResourcesWithLogic:credits=-self.resource(type="materials")*80,materials=self.resource(type="credits")*0.0001
buildSpeed:0.1s

# [hiddenAction_limit_3]
# autoTrigger:if self.resource(type="credits") < self.resource(type="materials")*80
# showMessageToAllPlayers:通货膨胀：供过于求
# addResourcesWithLogic:materials=-self.resource(type="credits")/5000
# buildSpeed:1s

[hiddenAction_limit_self]
autoTrigger:if self.resource(type="credits") > 100000
setResourcesWithLogic:credits=100000
buildSpeed:0.1s

[hiddenAction_promote]
autoTrigger:if self.resource(type="population") <= self.resource(type="materials")/1.5
showMessageToPlayer:资源非常多，促进人口增长
addResourcesWithLogic:population=self.resource(type="materials")*0.1,materials=-self.resource(type="population")*0.03

[hiddenAction_limit_3]
autoTrigger:if self.resource(type="population") > 1500
showMessageToPlayer:人口超过多，增长减缓
addResourcesWithLogic:population=-self.resource(type="materials")*0.1,materials=-self.resource(type="population")*0.2


[graphics]
total_frames: 5
imageScale:0.8
image: HQFRCH.png
image_back: HQBack.png
image_wreak: HQWreck.png
image_turret: NONE
image_shadow: NONE

animation_idle_start: 0
animation_idle_end: 4
animation_idle_speed: 10

animation_idle_pingPong: false


[attack]
canAttack: false
canAttackFlyingUnits: false
canAttackLandUnits:   false
canAttackUnderwaterUnits: false
turretSize: 1
turretTurnSpeed: 1
maxAttackRange: 0
shootDelay: 1s

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	addResourcesWithLogic:shield=100
	# alwaysSinglePress:true
# [hiddenAction_sheildOut]
# 	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
# 	# spawnUnits:tank
# 	# nearestUnit(withinRange=100).addResources:shield=200
# 	setResourcesWithLogic:shield=0
# 	alwaysSinglePress:true
	
[movement]
	movementType: BUILDING
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	maxTurnSpeed: 0
	turnAcceleration: 0

[ai]
buildPriority: 0.1
noneGlobalExtraPriority: 0.9
maxEachBase: 1
noneInBaseExtraPriority: 0.1
ai_upgradePriority: 0.2
upgradedFrom:BBT1


[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/机械工厂/CH_Factory.ini`

~~~~ini

[core]

	name: CH_Factory
	displayText: Factory
	displayDescription: -Create vehicles \n
	displayText_zh: 机械制造厂 T1
	displayDescription_zh: -生产装甲车辆 \n注意：会消耗资源

	class: CustomUnitMetadata

	price: 1000,population=10,materials=10,pertroleum=5
	maxHp: 20000
	mass: 9000
	generation_resources:-1,materials=-0.01,population=0.02,pertroleum=-0.001
	
	
	energyMax: 800
	energyRegen: 0.5
	energyNeedsToRechargeToFull: true
	
	#footprint used for collisions with units (left, up, right, down)
	footprint: -1,-1,1,1
	#used for placement, and placement of other buildings
	constructionFootprint: -1,-1,1,2

	buildingToFootprintOffsetX:11
	buildingToFootprintOffsetY:10
	techLevel: 1
	buildSpeed: 10s
	

	radius: 20
	
	buildingSelectionOffset: -6

	isBuilding: true
	isBio: false
	numBitsOnDeath: 12

	fogOfWarSightRange:10
						
	tags: building,factory
	
	exit_x: 0
	exit_y: 10

	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true
[action_1]
	convertTo: CH_Factory-t2
	displayType: action
	price:  1500,population=30,materials=20,pertroleum=10
	text: 升级
	isLockedMessage:科技等级不够，请提高基地等级
	buildSpeed: 15s
	isLocked:if self.resource(type="grade") < 2
	ai_isHighPriority:true

[canBuild_units]
name:builder,aoxia,setRally

	[graphics]
	total_frames: 1
	imageScale:0.8
	image: CH_Factory.png
	image_back: CH_FactoryBack.png
	image_wreak: FactoryWreck.png
	image_turret: NONE
	image_shadow: NONE

[attack]
canAttack: false
canAttackFlyingUnits: false
canAttackLandUnits:   false
canAttackUnderwaterUnits: false
turretSize: 1
turretTurnSpeed: 1
maxAttackRange: 0
shootDelay: 1s


[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1
	
[movement]
	movementType: BUILDING
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	maxTurnSpeed: 0
	turnAcceleration: 0

[ai]
buildPriority: 0.6
noneGlobalExtraPriority: 0.7
maxEachBase: 1
maxGlobal:8
noneInBaseExtraPriority: 0.3
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/机械工厂/CH_FactoryT2.ini`

~~~~ini

[core]

	name: CH_Factory-t2
	displayText: Factory
	displayDescription: -Create vehicles \n
	displayText_zh: 机械制造厂 T2
	displayDescription_zh: -生产装甲车辆 \n注意：会消耗资源

	class: CustomUnitMetadata

	price: 1001,population=20,materials=10,pertroleum=5
	maxHp: 22000
	mass: 9000
	generation_resources:-2,materials=-0.01,population=0.02,pertroleum=-0.002
	
    


	energyMax: 800
	energyRegen: 0.5
	energyNeedsToRechargeToFull: true
	
	#footprint used for collisions with units (left, up, right, down)
	footprint: -1,-1,1,1
	#used for placement, and placement of other buildings
	constructionFootprint: -1,-1,1,2

	buildingToFootprintOffsetX:11
	buildingToFootprintOffsetY:10
	techLevel: 1
	buildSpeed: 10s

	radius: 20
	
	buildingSelectionOffset: -6
	isBuilding: true
	isBio: false
	numBitsOnDeath: 12

	fogOfWarSightRange:10
						
	tags: building,factory

	exit_x: 0
	exit_y: 10
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true
[action_1]
	convertTo: CH_Factory-t3
    displayType: action
    price:  3000,population=60,materials=40,pertroleum=40
    text: 升级
    buildSpeed: 25s
	isLocked:if self.resource(type="grade")<3
	isLockedMessage:科技等级不够，请提高基地等级
	ai_isHighPriority:true

[canBuild_1_units]
	name:builder,aoxia,huixiniu,lieshou,TD155,setRally,gongbing,liangqi,toAir,airBack

	[graphics]
	total_frames: 1
	imageScale:0.8
	image: CH_Factory2.png
	image_back: CH_FactoryBack.png
	image_wreak: FactoryWreck.png
	image_turret: NONE
	image_shadow: NONE

[attack]
canAttack: false
canAttackFlyingUnits: false
canAttackLandUnits:   false
canAttackUnderwaterUnits: false
turretSize: 1
turretTurnSpeed: 1
maxAttackRange: 0
shootDelay: 1s


[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1
[movement]
	movementType: BUILDING
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	maxTurnSpeed: 0
	turnAcceleration: 0

[ai]
buildPriority: 0.6
noneGlobalExtraPriority: 0.7
maxEachBase: 1
noneInBaseExtraPriority: 0.3
maxGlobal:8
upgradedFrom:CH_Factory
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/机械工厂/CH_FactoryT3.ini`

~~~~ini

[core]

	name: CH_Factory-t3
	displayText: Factory
	displayDescription: -Create vehicles \n
	displayText_zh: 机械制造厂 T3
	displayDescription_zh: -生产装甲车辆 \n注意：会消耗资源

	class: CustomUnitMetadata

	price: 1002,population=20,materials=10,pertroleum=5
	maxHp: 24000
	mass: 9000
	generation_resources:-3,materials=-0.02,population=0.03,pertroleum=-0.01
	
	energyMax: 800
	energyRegen: 0.5
	energyNeedsToRechargeToFull: true
	
	#footprint used for collisions with units (left, up, right, down)
	footprint: -1,-1,1,1
	#used for placement, and placement of other buildings
	constructionFootprint: -1,-1,1,2

	buildingToFootprintOffsetX:11
	buildingToFootprintOffsetY:10
	techLevel: 1
	buildSpeed: 10s

	radius: 20
	
	buildingSelectionOffset: -6

	isBuilding: true
	isBio: false
	numBitsOnDeath: 12

	fogOfWarSightRange:10
						
	tags: building,factory

	exit_x: 0
	exit_y: 10
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true
[action_1]
	convertTo: CH_Factory-t4
    displayType: action
    price:  6000,population=80,materials=80,pertroleum=80
    text: 升级
	isLockedMessage:科技等级不够，请提高基地等级
    buildSpeed: 45s
	isLocked:if self.resource(type="grade")<4
	ai_isHighPriority:true

[canBuild_units]
name:builder,aoxia,huixiniu,lieshou,TD155,setRally,gongbing,liangqi,toAir,airBack,cibao,tanshe,qidun

	[graphics]
	total_frames: 1
	imageScale:0.8
	image: CH_Factory2.png
	image_back: CH_FactoryBack3.png
	image_wreak: FactoryWreck.png
	image_turret: NONE
	image_shadow: NONE

[attack]
canAttack: false
canAttackFlyingUnits: false
canAttackLandUnits:   false
canAttackUnderwaterUnits: false
turretSize: 1
turretTurnSpeed: 1
maxAttackRange: 0
shootDelay: 1s


[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1
	
[movement]
	movementType: BUILDING
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	maxTurnSpeed: 0
	turnAcceleration: 0

[ai]
buildPriority: 0.6
noneGlobalExtraPriority: 0.7
maxEachBase: 1
maxGlobal:8
noneInBaseExtraPriority: 0.3
upgradedFrom:CH_Factory
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/机械工厂/CH_FactoryT4.ini`

~~~~ini

[core]

	name: CH_Factory-t4
	displayText: Factory
	displayDescription: -Create vehicles \n
	displayText_zh: 机械制造厂 T4
	displayDescription_zh: -生产装甲车辆 \n注意：会消耗资源

	class: CustomUnitMetadata

	price: 1005,population=20,materials=10,pertroleum=5
	maxHp: 28000
	mass: 9000
	generation_resources:-1,materials=-0.02,population=0.03,pertroleum=-0.02
	
# action_1_convertTo: CH_Factory-t1
# action_1_displayType: action
# action_1_price:  3000,population=20,
# action_1_text: 升级
# action_1_buildSpeed: 40s


	energyMax: 800
	energyRegen: 0.5
	energyNeedsToRechargeToFull: true
	
	#footprint used for collisions with units (left, up, right, down)
	footprint: -1,-1,1,1
	#used for placement, and placement of other buildings
	constructionFootprint: -1,-1,1,2

	buildingToFootprintOffsetX:11
	buildingToFootprintOffsetY:10
	techLevel: 1
	buildSpeed: 10s

	radius: 20
	
	buildingSelectionOffset: -6

	isBuilding: true
	isBio: false
	numBitsOnDeath: 12

	fogOfWarSightRange:10
						
	tags: building,factory

	exit_x: 0
	exit_y: 10
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true

[canBuild_units]
name:builder,aoxia,huixiniu,lieshou,TD155,setRally,gongbing,liangqi,toAir,airBack,cibao,tanshe,qidun,beeHome

	[graphics]
	total_frames: 1
	imageScale:0.8
	image: CH_Factory4.png
	image_back: CH_FactoryBack4.png
	image_wreak: FactoryWreck.png
	image_turret: NONE
	image_shadow: NONE

[attack]
canAttack: false
canAttackFlyingUnits: false
canAttackLandUnits:   false
canAttackUnderwaterUnits: false
turretSize: 1
turretTurnSpeed: 1
maxAttackRange: 0
shootDelay: 1s


[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1
	
[movement]
	movementType: BUILDING
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	maxTurnSpeed: 0
	turnAcceleration: 0

[ai]
buildPriority: 0.6
noneGlobalExtraPriority: 0.7
maxEachBase: 1
maxGlobal:8
noneInBaseExtraPriority: 0.3
upgradedFrom:CH_Factory
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/油库/FuelDepot (1).ini`

~~~~ini

[core]
name: FuelDepotCH T2
class: CustomUnitMetadata

displayText:  Fuel depot
displayDescription: -Produce income
displayText_zh: 钻油井 T2
displayDescription_zh: -产生石油 但会消耗资源

price: 1250
maxHp: 8000
mass: 9000

placeOnlyOnResPool: true
	#footprint: -1,-1,0,0
	#constructionFootprint: -1,-1,0,0

	#buildingToFootprintOffsetX:0
	#buildingToFootprintOffsetY:0	
	#buildingSelectionOffset: -2
techLevel: 1
buildSpeed: 40s

action_1_convertTo: FuelDepotCH T3
action_1_displayType: action
action_1_price:  5000,materials=70,population=50
action_1_text: 升级
action_1_buildSpeed: 20s

radius: 16
generation_resources:-5,population=0.1,materials=-0.02,pertroleum=0.3

isBuilding: true
isBio: false
numBitsOnDeath: 5

tags:building	
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true
#----Actions----
# [hiddenAction_资源返还]
# autoTriggerOnEvent:destroyed
# addResources:BP=2

[hiddenAction_ai]
autoTrigger: if self.isControlledByAI()
requireConditional: if self.isControlledByAI()
addResources: 10
#----/Actions----	
[graphics]
total_frames: 1
teamColorsOnTurret: false
imageScale: 0.55
image:  FuelDepot2.png
image_wreak:  NONE
image_turret: NONE

#AUTO
image_shadow: NONE
shadowOffsetX:0
shadowOffsetY:0


[attack]
canAttack: false
canAttackFlyingUnits: true
canAttackLandUnits:   true
canAttackUnderwaterUnits: false

turretSize: 0
turretTurnSpeed: 6


maxAttackRange: 0
shootDelay: 80


[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
	[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1

[movement]
movementType: NONE
moveSpeed: 0
moveAccelerationSpeed: 0.01
moveDecelerationSpeed: 0.01
maxTurnSpeed: 0
turnAcceleration: 0.1



[ai]

buildPriority: 0.9
recommendedInEachBaseNum:4
noneGlobalExtraPriority: 0.9
noneInBaseExtraPriority:1
maxEachBase: 4
upgradedFrom:FuelDepotCH T1

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/油库/FuelDepot (2).ini`

~~~~ini

[core]
name: FuelDepotCH T3
class: CustomUnitMetadata

displayText:  Fuel depot
displayDescription: -Produce income
displayText_zh: 钻油井 T3
displayDescription_zh: -产生石油 但会消耗资源

price: 1500
maxHp: 10000
mass: 9000


placeOnlyOnResPool: true
	#footprint: -1,-1,0,0
	#constructionFootprint: -1,-1,0,0

	#buildingToFootprintOffsetX:0
	#buildingToFootprintOffsetY:0	
	#buildingSelectionOffset: -2
techLevel: 1
buildSpeed: 40s

radius: 16
generation_resources:-7,population=0.2,materials=-0.04,pertroleum=0.5

isBuilding: true
isBio: false
numBitsOnDeath: 5

tags:building
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true
#----Actions----
[hiddenAction_ai]
autoTrigger: if self.isControlledByAI()
requireConditional: if self.isControlledByAI()
addResources: 10
# [hiddenAction_资源返还]
# autoTriggerOnEvent:destroyed
# addResources:BP=2
#----/Actions----	
[graphics]
	total_frames: 1
	teamColorsOnTurret: false
	imageScale: 0.55
	image:  FuelDepot3.png
	image_wreak:  NONE
	image_turret: NONE

	#AUTO
	image_shadow: NONE
	shadowOffsetX:0
	shadowOffsetY:0


[attack]
canAttack: false
canAttackFlyingUnits: true
canAttackLandUnits:   true
canAttackUnderwaterUnits: false

turretSize: 0
turretTurnSpeed: 6


maxAttackRange: 0
shootDelay: 80


[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1
	
[movement]
movementType: NONE
moveSpeed: 0
moveAccelerationSpeed: 0.01
moveDecelerationSpeed: 0.01
maxTurnSpeed: 0
turnAcceleration: 0.1



[ai]

buildPriority: 0.9
recommendedInEachBaseNum:4
noneGlobalExtraPriority: 0.9
noneInBaseExtraPriority:1
maxEachBase: 4
upgradedFrom:FuelDepotCH T2

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/油库/FuelDepot.ini`

~~~~ini

[core]
	name: FuelDepotCH T1
	class: CustomUnitMetadata

	displayText:  Fuel depot
	displayDescription: -Produce income
	displayText_zh: 钻油井 T1
	displayDescription_zh: -产生石油 但会消耗资源

	price: 1000,population=5,materials=5
	maxHp: 8000
	mass: 9000
	action_1_convertTo: FuelDepotCH T2
	action_1_displayType: action
	action_1_price:  2400, population=20,materials=20
	action_1_text: 升级
	action_1_buildSpeed: 15s
	
	
placeOnlyOnResPool: true
	#footprint: -1,-1,0,0
	#constructionFootprint: -1,-1,0,0

	#buildingToFootprintOffsetX:0
	#buildingToFootprintOffsetY:0	
	#buildingSelectionOffset: -2
techLevel: 1
buildSpeed: 10s

radius: 16
generation_resources:-1,population=0.05,materials=-0.01,pertroleum=0.1

isBuilding: true
isBio: false
numBitsOnDeath: 5

tags:building

	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true
#----Actions----

[hiddenAction_ai]
autoTrigger: if self.isControlledByAI()
requireConditional: if self.isControlledByAI()
addResources: 10
# [hiddenAction_资源返还]
# autoTriggerOnEvent:destroyed
# addResources:BP=2
#----/Actions----	
# [hidden_limit]

[graphics]
total_frames: 1
teamColorsOnTurret: false
imageScale: 0.55
image:  FuelDepot.png
image_wreak:  NONE
image_turret: NONE

#AUTO
image_shadow: NONE
shadowOffsetX:0
shadowOffsetY:0


[attack]
canAttack: false
canAttackFlyingUnits: true
canAttackLandUnits:   true
canAttackUnderwaterUnits: false

turretSize: 0
turretTurnSpeed: 6


maxAttackRange: 0
shootDelay: 80


[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
	[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1

[movement]
movementType: NONE
moveSpeed: 0
moveAccelerationSpeed: 0.01
moveDecelerationSpeed: 0.01
maxTurnSpeed: 0
turnAcceleration: 0.1



[ai]

buildPriority: 0.8
recommendedInEachBaseNum:1
noneGlobalExtraPriority: 0.9
noneInBaseExtraPriority:1

maxEachBase: 2

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/炮塔/turret_all.ini`

~~~~ini

[core]
    name:outTank-all
    displayText:machineTurret
    displayText_zh: T3 - 复合机械塔
    price: 5000,population=20,materials=20,pertroleum=20
    maxHp: 70000
    mass:9000
    radius:20
    techLevel: 1
    buildSpeed: 30s
    isBuilding:true
    tags:building,defender
    energyMax:250
    energyNeedsToRechargeToFull:true
    energyRegen:0.1
    energyRegenWhenRecharging:0.8
    footprint:0,0,1,1
    constructionFootprint:-1,-1,2,2
    displayFootprint:0,0,1,1
    buildingToFootprintOffsetX:20
    buildingToFootprintOffsetY:20
    maxShield:1000
    shieldRegen:0.5

[graphics]
    total_frames: 1
    image:bunker.png
    image_wreak:dead.png
    image_turret:body2.png
    scaleImagesTo: 50
    scaleTurretImagesTo: 0.5

    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1

[attack]
canAttack: true
canAttackFlyingUnits: true
canAttackLandUnits:   true
canAttackUnderwaterUnits: false
turretSize: 25
maxAttackRange: 280
shootDelay: 18
turretMultiTargeting:true

[movement]
movementType:building

[turret_base]
    x:0
    y:0
    isMainNanoTurret:true
    invisible:true
[turret_1]
    x: 0
    y: 0
    shoot_light:#FFEECCCC
    warmup:0
    idleSweepDelay:210
    idleSweepSpeed:0.2
    recoilOffset: -0.5
    recoilOutTime: 6
    recoilReturnTime: 12
    size:10
    delay:1
    barrelOffsetX_onOddShots: 0
    aimOffsetSpread:0.1
    turnSpeed:50
    projectile:1
    limitingRange:120
    shoot_light:#353E47

[turret_2]
    x: 0
    y: 0
    shoot_sound:large_gun_fire2
    shoot_sound_vol:1.1
    warmup:0
    recoilOffset: -0.5
    recoilOutTime: 6
    recoilReturnTime: 12
    size:5
    turnSpeed:50
    delay:10
    barrelOffsetX_onOddShots: 0
    aimOffsetSpread:0.1

    projectile:2


[turret_3]
    x: 0
    y: 0
    shoot_sound:large_gun_fire2
    shoot_sound_vol:1.1
    warmup:0
    recoilOffset: -0.5
    recoilOutTime: 6
    recoilReturnTime: 12
    size:5
    turnSpeed:50
    delay:8
    barrelOffsetX_onOddShots: 0
    aimOffsetSpread:0.1

    projectile:2
[projectile_1]
    speed:1.5
    directDamage: 0
    areaDamage:30
    life: 300
    frame: 5
    drawType:3
    flameWeapon:true
    areaRadius:60
    lightSize:0.8
    lightColor: #2200ff93
    drawSize: 1
    # image:火焰.png
    targetGround:true
    targetGroundSpread:20
    speedSpread:1
    wobbleAmplitude:1
    wobbleFrequency:1
    hitSound:false
    # turnSpeed:0
[projectile_2]
    directDamage:30
    areaDamage:0
    life: 300
    speed: 8
    frame: 1
    mutatorX_directDamageMultiplier:2
    mutatorX_ifUnitWithTags:air
    lightSize:.0
    lightColor: yellow
    drawSize: .6
    image:炮弹.png


[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1

[ai]
buildPriority: 0.6
noneGlobalExtraPriority: 0.7
maxEachBase: 1
maxGlobal:8
noneInBaseExtraPriority: 0.3
upgradedFrom:outTank-T1
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/炮塔/turret_far.ini`

~~~~ini

[core]
    name:outTank-far
    displayText:machineTurret
    displayText_zh: T3 - 远程狙击塔
    price: 5000,population=20,materials=20,pertroleum=20
    maxHp: 20000
    mass:9000
    radius:20
    techLevel: 1
    buildSpeed: 30s
    isBuilding:true
    tags:building,defender
    energyMax:250
    energyNeedsToRechargeToFull:true
    energyRegen:0.1
    energyRegenWhenRecharging:0.8
    footprint:0,0,1,1
    constructionFootprint:-1,-1,2,2
    displayFootprint:0,0,1,1
    buildingToFootprintOffsetX:20
    buildingToFootprintOffsetY:20

[graphics]
    total_frames: 1
    image:bodyFar.png
    image_wreak:dead.png
    image_turret:body2.png
    scaleImagesTo: 50
    scaleTurretImagesTo: 0.5

    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1

[attack]
canAttack: true
canAttackFlyingUnits: false
canAttackLandUnits:   true
canAttackUnderwaterUnits: false
turretSize: 25
maxAttackRange: 400
shootDelay: 18

[movement]
movementType:building

[turret_base]
    x:0
    y:0
    isMainNanoTurret:true
    invisible:true
[turret_1]
    x: 0
    y: 0
    shoot_sound:large_gun_fire2
    shoot_sound_vol:1.1
    shoot_light:#FFEECCCC
    idleSweepAngle:40
    warmup:50
    idleSweepDelay:210
    idleSweepSpeed:0.2
    recoilOffset: -0.5
    recoilOutTime: 6
    recoilReturnTime: 12
    size:10
    delay:100
    shoot_light:yellow
    barrelOffsetX_onOddShots: 0
    aimOffsetSpread:0.1

    projectile:1
# [turret_2]
#     x: 0
#     y: 0
#     shoot_sound:large_gun_fire2
#     shoot_sound_vol:1.1
#     shoot_light:#FFEECCCC
#     idleSweepAngle:40
#     warmup:0
#     recoilOffset: -0.5
#     recoilOutTime: 6
#     recoilReturnTime: 12
#     size:5
#     turnSpeed:50
#     delay:10
#     shoot_light:yellow
#     barrelOffsetX_onOddShots: 0
#     aimOffsetSpread:0.1

#     projectile:2

[projectile_1]
    directDamage: 5000
    areaDamage:1000
    life: 300
    speed: 15
    frame: 1
    mutatorX_directDamageMultiplier:2
    mutatorX_ifUnitWithTags:air
    lightSize:1
    lightColor: red
    drawSize: 0.9
    image:炮弹.png
[projectile_2]
    directDamage:80
    areaDamage:0
    life: 300
    speed: 8
    frame: 1
    mutatorX_directDamageMultiplier:2
    mutatorX_ifUnitWithTags:air
    lightSize:.0
    lightColor: yellow
    drawSize: .6
    image:炮弹.png
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1

[ai]
buildPriority: 0.6
noneGlobalExtraPriority: 0.7
maxEachBase: 1
maxGlobal:8
noneInBaseExtraPriority: 0.3
upgradedFrom:outTank-T1
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/炮塔/turret_t1.ini`

~~~~ini

[core]
    overrideAndReplace: c_turret_t1
    name:outTank-T1
    displayText:machineTurret
    displayText_zh: 反坦克碉堡
    price: 3000,population=25,materials=20,pertroleum=20
    maxHp: 40000
    mass:9000
    radius:20
    techLevel: 1
    buildSpeed: 25s
    isBuilding:true
    tags:building,defender
    energyMax:250
    energyNeedsToRechargeToFull:true
    energyRegen:0.1
    energyRegenWhenRecharging:0.8
    footprint:0,0,1,1
    constructionFootprint:-1,-1,2,2
    displayFootprint:0,0,1,1
    buildingToFootprintOffsetX:20
    buildingToFootprintOffsetY:20

[graphics]
    total_frames: 1
    image:body.png
    image_wreak:dead.png
    image_turret:body.png
    scaleImagesTo: 50
    scaleTurretImagesTo: 0.5

    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1

[attack]
canAttack: true
canAttackFlyingUnits: false
canAttackLandUnits:   true
canAttackUnderwaterUnits: false
turretSize: 25
turretTurnSpeed: 1
maxAttackRange: 260
shootDelay: 18

[action_1]
	convertTo:outTank-T2
	displayType: action
	price: 6000,population=80,materials=70,pertroleum=60
	text: 升级
	isLockedMessage:科技等级不够，请提高基地等级
	buildSpeed: 45s
	isLocked:if self.resource(type="grade") < 2
	ai_isHighPriority:true

[movement]
movementType:building

[turret_base]
    x:0
    y:0
    isMainNanoTurret:true
    invisible:true
[turret_1]
    x: 0
    y: 0
    shoot_sound:large_gun_fire2
    shoot_sound_vol:1.1
    shoot_light:#FFEECCCC
    idleSweepAngle:40
    warmup:20
    idleSweepDelay:210
    idleSweepSpeed:0.2
    recoilOffset: -0.5
    recoilOutTime: 6
    recoilReturnTime: 12
    size:10
    delay:80
    shoot_light:yellow
    barrelOffsetX_onOddShots: 0
    aimOffsetSpread:0.1

    projectile:1

[projectile_1]
    directDamage: 1500
    areaDamage:100
    life: 300
    speed: 8
    frame: 1
    mutatorX_directDamageMultiplier:2
    mutatorX_ifUnitWithTags:air
    lightSize:.5
    lightColor: yellow
    drawSize: 0.8
    image:炮弹.png
[projectile_2]
    directDamage:80
    areaDamage:0
    life: 300
    speed: 8
    frame: 1
    mutatorX_directDamageMultiplier:2
    mutatorX_ifUnitWithTags:air
    lightSize:.0
    lightColor: yellow
    drawSize: .6
    image:炮弹.png
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/炮塔/turret_t2.ini`

~~~~ini

[core]
    overrideAndReplace: c_turret_t1
    name:outTank-T2
    displayText:machineTurret
    displayText_zh: 反坦克碉堡 T2
    price: 5000,population=20,materials=20,pertroleum=20
    maxHp: 60000
    mass:9000
    radius:20
    techLevel: 1
    buildSpeed: 30s
    isBuilding:true
    tags:building,defender
    energyMax:250
    energyNeedsToRechargeToFull:true
    energyRegen:0.1
    energyRegenWhenRecharging:0.8
    footprint:0,0,1,1
    constructionFootprint:-1,-1,2,2
    displayFootprint:0,0,1,1
    buildingToFootprintOffsetX:20
    buildingToFootprintOffsetY:20

[graphics]
    total_frames: 1
    image:body2.png
    image_wreak:dead.png
    image_turret:body2.png
    scaleImagesTo: 50
    scaleTurretImagesTo: 0.5

    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1

[attack]
canAttack: true
canAttackFlyingUnits: false
canAttackLandUnits:   true
canAttackUnderwaterUnits: false
turretSize: 25
maxAttackRange: 260
shootDelay: 18

[movement]
movementType:building

[turret_base]
    x:0
    y:0
    isMainNanoTurret:true
    invisible:true
[turret_1]
    x: 0
    y: 0
    shoot_sound:large_gun_fire2
    shoot_sound_vol:1.1
    shoot_light:#FFEECCCC
    idleSweepAngle:40
    warmup:20
    idleSweepDelay:210
    idleSweepSpeed:0.2
    recoilOffset: -0.5
    recoilOutTime: 6
    recoilReturnTime: 12
    size:10
    delay:40
    shoot_light:yellow
    barrelOffsetX_onOddShots: 0
    aimOffsetSpread:0.1

    projectile:1
# [turret_2]
#     x: 0
#     y: 0
#     shoot_sound:large_gun_fire2
#     shoot_sound_vol:1.1
#     shoot_light:#FFEECCCC
#     idleSweepAngle:40
#     warmup:0
#     recoilOffset: -0.5
#     recoilOutTime: 6
#     recoilReturnTime: 12
#     size:5
#     turnSpeed:50
#     delay:10
#     shoot_light:yellow
#     barrelOffsetX_onOddShots: 0
#     aimOffsetSpread:0.1

#     projectile:2
[action_1]
	convertTo:outTank-far
	displayType: action
	price:  12000,population=120,materials=100,pertroleum=80
	text: 升级
	isLockedMessage:科技等级不够，请提高基地等级
	buildSpeed: 65s
	isLocked:if self.resource(type="grade") < 3
	ai_isHighPriority:true
[action_2]
	convertTo:outTank-all
	displayType: action
	price:  12000,population=120,materials=100,pertroleum=100
	text: 升级
	isLockedMessage:科技等级不够，请提高基地等级
	buildSpeed: 65s
	isLocked:if self.resource(type="grade") < 3
	ai_isHighPriority:true

[projectile_1]
    directDamage: 1500
    areaDamage:100
    life: 300
    speed: 8
    frame: 1
    mutatorX_directDamageMultiplier:2
    mutatorX_ifUnitWithTags:air
    lightSize:.5
    lightColor: yellow
    drawSize: 0.8
    image:炮弹.png
[projectile_2]
    directDamage:80
    areaDamage:0
    life: 300
    speed: 8
    frame: 1
    mutatorX_directDamageMultiplier:2
    mutatorX_ifUnitWithTags:air
    lightSize:.0
    lightColor: yellow
    drawSize: .6
    image:炮弹.png
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1

[ai]
buildPriority: 0.6
noneGlobalExtraPriority: 0.7
maxEachBase: 1
maxGlobal:8
noneInBaseExtraPriority: 0.3
upgradedFrom:outTank-T1

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/物资补给中心/MaterialsGetting.ini`

~~~~ini

[core]
name: MaterialsGetting
class: CustomUnitMetadata

displayText:  Fuel depot
displayDescription: -Produce income
displayText_zh: 物资补给中心
displayDescription_zh: -产生物资 促进人口增长，但会消耗资金

price: 800,population=5,materials=5.5
maxHp: 8000
mass: 9000
footprint: -1,-1,0,0
constructionFootprint: -1,-1,1,1
buildingToFootprintOffsetX:10
buildingToFootprintOffsetY:10
# buildingSelectionOffset:10
displayFootprint:0,0,0,0
techLevel: 1
buildSpeed: 15s

radius: 16
generation_resources:population=0.03,materials=0.25
isBuilding: true
isBio: false
numBitsOnDeath: 5

tags:building
    maxShield:1000
    shieldRegen:0
    startShieldAtZero:true
#----Actions----
[hiddenAction_ai]
autoTrigger: if self.isControlledByAI()
requireConditional: if self.isControlledByAI()
addResources: 10

# [hiddenAction_资源返还]
# autoTriggerOnEvent:destroyed
# addResources:BP=2

#----/Actions----	
[graphics]
total_frames: 1
teamColorsOnTurret: false
imageScale: 0.5
image:  银行.png
image_wreak: 银行death.png
image_turret: NONE

#AUTO
image_shadow: NONE
shadowOffsetX:0
shadowOffsetY:0


[attack]
canAttack: false
canAttackFlyingUnits: true
canAttackLandUnits:   true
canAttackUnderwaterUnits: false

turretSize: 0
turretTurnSpeed: 6


maxAttackRange: 0
shootDelay: 80

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1
	
[movement]
movementType: NONE
moveSpeed: 0
moveAccelerationSpeed: 0.01
moveDecelerationSpeed: 0.01
maxTurnSpeed: 0
turnAcceleration: 0.1



[ai]

buildPriority: 0.7
recommendedInEachBaseNum:4
noneGlobalExtraPriority: 0.9
noneInBaseExtraPriority:1
maxEachBase: 6

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/空军工厂/空军工厂.ini`

~~~~ini

[core]
	showInEditor:false
	name: airFactory-common
	displayText: 空军工厂
	displayDescription:  -制造飞机
	class: CustomUnitMetadata
	price: 2000,population=20,materials=20,pertroleum=20
	maxHp: 20000
	mass: 9000
	generation_resources:-2,materials=-0.01,population=0.02,pertroleum=-0.005
	energyMax: 800
	energyRegen: 0.5
	energyNeedsToRechargeToFull: true
	footprint: -0,-0,1,1
	constructionFootprint:  -1,-1,1,1
	displayFootprint:-1,-1,1,1
	techLevel: 1
	buildingToFootprintOffsetX:10
	buildingToFootprintOffsetY:10
	buildSpeed: 11s
	radius: 30
	buildingSelectionOffset: -6
	isBuilding: true
	isBio: false
	numBitsOnDeath: 12
	fogOfWarSightRange:10
	tags: building,factory
	exit_x: 0
	exit_y: 10
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true
	maxTransportingUnits:0
	transportUnitsKeepBuiltUnits:true
	transportUnitsAddUnloadOption:false
	transportUnitsBlockAirAndWaterUnits:false

[graphics]
	total_frames: 1
	imageScale:0.5
	image: 机场.png
	image_wreak: dead.png
	image_turret: NONE
	image_shadow: NONE

[attack]
	canAttack: false
	canAttackFlyingUnits: false
	canAttackLandUnits:   false
	canAttackUnderwaterUnits: false
	turretSize: 1
	turretTurnSpeed: 1
	maxAttackRange: 0
	shootDelay: 1s
[canBuild_Rally]
	name:setRally
	pos:-1
[canBuild_beeBird]
	name:beeBird,zhiNGa
	pos:1
[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1

[movement]
	movementType: building 	
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	maxTurnSpeed: 0
	turnAcceleration: 0

[ai]
buildPriority: 0.6
noneGlobalExtraPriority: 0.7
maxEachBase: 1
maxGlobal:8
noneInBaseExtraPriority: 0.3

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/空军工厂/空军工厂T1.ini`

~~~~ini

[core]
	showInEditor:true
	name: airFactory-T1
	displayText_zh: 空军工厂-T1
	class: CustomUnitMetadata
	price: 2000,population=20,materials=10,pertroleum=10
	copyFrom:空军工厂.ini

[action_1]
	pos:0
	displayType: action
	convertTo:airFactory-T2
	price:  4000,population=60,materials=30,pertroleum=30
	text: 升级
	isLockedMessage:科技等级不够，请提高基地等级
	buildSpeed: 15s
	isLocked:if self.resource(type="grade") < 3
	ai_isHighPriority:true
[ai]
	upgradedFrom:airFactory-common
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/空军工厂/空军工厂T2.ini`

~~~~ini

[core]
	showInEditor:true
	name: airFactory-T2
	displayText_zh: 空军工厂-T2
	class: CustomUnitMetadata
	price: 2501,population=20,materials=10,pertroleum=5
	maxHp: 25000
	copyFrom:空军工厂.ini
[canBuild_Rally]
	name:setRally
[canBuild_seabird]
	name:seabird_backStrenth
	isLocked:if self.resource(type="plant") <= 0
	isLockedMessage:飞机空位不足！请升级或建造机场
[canBuild_aPaQi]
	name:aPaQi
[action_1]
	pos:0
	convertTo: airFactory-T3
	displayType: action
	price:  7000,population=80,materials=80,pertroleum=90
	text: 升级
	isLockedMessage:科技等级不够，请提高基地等级
	buildSpeed: 40s
	isLocked:if self.resource(type="grade") < 4
	ai_isHighPriority:true
[ai]
	upgradedFrom:airFactory-common

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/空军工厂/空军工厂T3.ini`

~~~~ini
[core]
	showInEditor:true
	name: airFactory-T3
	displayText_zh: 空军工厂-T3
	class: CustomUnitMetadata
	price: 2502,population=20,materials=10,pertroleum=5
	maxHp: 27500
	copyFrom:空军工厂.ini
[canBuild_Rally]
	name:setRally
[canBuild_seabird]
	name:seabird_backStrenth
	isLocked:if self.resource(type="plant") <= 0
	isLockedMessage:飞机空位不足！请升级或建造机场
[canBuild_aPaQi]
	name:aPaQi
[action_1]
	pos:0
	isActive:false
	convertTo: airFactory-T3
	displayType: action
	text: 升级
	ai_isHighPriority:true
[ai]
	upgradedFrom:airFactory-common

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/空气炮/airCannon.ini`

~~~~ini

[core]
    name: airCannon
    displayText: 空气炮 
    displayDescription: 针对空军的控制型防御，无实际伤害，/n但是可以360度自动旋转，/n夯爆了,部分空军的噩梦，用的好可以直接无视空军
    price: 3200,population=25,materials=20,pertroleum=20
    maxHp: 10000
    mass:9000
    radius:20
    techLevel: 1
    buildSpeed: 60s
    isBuilding:true
    tags:building,defender
    constructionFootprint:-1,-1,1,1


[graphics]
    total_frames: 1
    image:body.png
    image_wreak:dead.png
    image_turret: Turret.png

    scaleImagesTo: 45
    scaleTurretImagesTo: 20
    #AUTO
    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1

[attack]
    canAttack: true
    canAttackFlyingUnits: true
    canAttackLandUnits:   false
    canAttackUnderwaterUnits: false
    turretSize: 25
    turretTurnSpeed: 6
    maxAttackRange: 450

[movement]
    movementType:NONE

[turret_base]
    x:0
    y:0
    isMainNanoTurret:true
    invisible:true
[turret_1]
    x: 0
    y: 10
    # shoot_sound:tank_firing
    shoot_sound_vol:.1
    shoot_flame:small
    shoot_light:#FFEECCCC
    recoilOffset: -0.8
    recoilOutTime: 6
    recoilReturnTime: 12
    size:20
    delay:120

    projectile:1
    image_drawOffsetX:0
    image_drawOffsetY:10
    warmup:90
    clearTurretTargetAfterFiring:true

[projectile_1]
    deflectionPower:-1
    directDamage: 1
    areaDamage:0
    areaRadius:70
    areaExpandTime:10
    explodeOnEndOfLife:false
    pushVelocity:2
    turnSpeed:0
    life: 150
    speed: 4.5
    drawSize: 1.7
    image:空气.png
    # spawnProjectilesOnEndOfLife:1
    # spawnProjectilesOnExplode:2
    spawnProjectilesOnCreate:2*2
    turnSpeedWhenNear:1000
    explodeEffect:none
[projectile_2]
    explodeEffect:none
    deflectionPower:-1
    directDamage: 0
    areaDamage:0
    areaRadius:50
    # areaExpandTime:10
    turnSpeedWhenNear:1000
    explodeOnEndOfLife:false
    pushVelocity:7

    turnSpeed:10000
    life: 100
    speed: 5
    targetSpeed:0
    drawSize: 0
    image:none
    
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/造船厂/dockT1.ini`

~~~~ini

[core]

	name: dock-T1
	displayText: Factory
	displayDescription: -Create vehicles \n
	displayText_zh: 造船厂 T1
	displayDescription_zh: -生产海上单位 \n注意：会消耗资源

	class: CustomUnitMetadata

	price: 1200,population=10,materials=10,pertroleum=5
	maxHp: 25000
	mass: 9000
	generation_resources:-1,materials=-0.01,population=0.02,pertroleum=-0.006
	
	
	energyMax: 800
	energyRegen: 0.5
	energyNeedsToRechargeToFull: true
	
	#footprint used for collisions with units (left, up, right, down)
	footprint: -1,-1,1,2
	constructionFootprint: -2,-3,2,3

	buildingToFootprintOffsetX:11
	buildingToFootprintOffsetY:10
	techLevel: 1
	buildSpeed: 10s
	radius: 20
	buildingSelectionOffset: -6

	isBuilding: true
	isBio: false
	numBitsOnDeath: 12
	fogOfWarSightRange:10
	tags: building,factory
	exit_x: 0
	exit_y: 10
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true

[action_1]
	convertTo: dock-t2
	displayType: action
	price:  2000,population=30,materials=20,pertroleum=10
	text: 升级
	isLockedMessage:科技等级不够，请提高基地等级
	buildSpeed: 15s
	isLocked:if self.resource(type="grade") < 2
	ai_isHighPriority:true

[canBuild_units]
name:setRally,liangqi,seePolice

	[graphics]
	total_frames: 1
	imageScale:0.9
	image: DryDock.png
	image_back: DryDockBack.png
	image_wreak: DryDockWreck.png
	image_turret: NONE
	image_shadow: NONE

[attack]
canAttack: false
canAttackFlyingUnits: false
canAttackLandUnits:   false
canAttackUnderwaterUnits: false
turretSize: 1
turretTurnSpeed: 1
maxAttackRange: 0
shootDelay: 1s

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1

[movement]
	movementType: WATER 	
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	maxTurnSpeed: 0
	turnAcceleration: 0

[ai]
buildPriority: 0.6
noneGlobalExtraPriority: 0.7
maxEachBase: 1
maxGlobal:8
noneInBaseExtraPriority: 0.3
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/造船厂/dockT2.ini`

~~~~ini

[core]

	name: dock-t2
	displayText: Factory
	displayDescription: -Create vehicles \n
	displayText_zh: 造船厂 T2
	displayDescription_zh: -生产装甲车辆 \n注意：会消耗资源

	class: CustomUnitMetadata

	price: 1001,population=20,materials=10,pertroleum=5
	maxHp: 27000
	mass: 9000
	generation_resources:-2,materials=-0.02,population=0.04,pertroleum=-0.006
	energyMax: 800
	energyRegen: 0.5
	energyNeedsToRechargeToFull: true
	
	#footprint used for collisions with units (left, up, right, down)
	footprint: -1,-1,1,2
	constructionFootprint: -2,-3,2,3

	buildingToFootprintOffsetX:11
	buildingToFootprintOffsetY:10
	techLevel: 1
	buildSpeed: 10s
	radius: 20
	buildingSelectionOffset: -6
	isBuilding: true
	isBio: false
	numBitsOnDeath: 12
	fogOfWarSightRange:10
	tags: building,factory
	exit_x: 0
	exit_y: 10
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true

[action_1]
	convertTo: dock-t3
    displayType: action
    price:  3500,population=60,materials=40,pertroleum=40
    text: 升级
    buildSpeed: 30s
	isLocked:if self.resource(type="grade")<3
	isLockedMessage:科技等级不够，请提高基地等级
	ai_isHighPriority:true

[canBuild_1_units]
	name:setRally,liangqi,seePolice,smallTorpedoBoat,smallSubSeaUpinWater

	[graphics]
	total_frames: 1
	imageScale:0.9
	image: DryDockT2.png
	image_back: DryDockBackT2.png
	image_wreak: DryDockWreck.png
	image_turret: NONE
	image_shadow: NONE

[attack]
canAttack: false
canAttackFlyingUnits: false
canAttackLandUnits:   false
canAttackUnderwaterUnits: false
turretSize: 1
turretTurnSpeed: 1
maxAttackRange: 0
shootDelay: 1s


[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1
	
[movement]
	movementType: WATER
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	maxTurnSpeed: 0
	turnAcceleration: 0

[ai]
buildPriority: 0.6
noneGlobalExtraPriority: 0.7
maxEachBase: 1
noneInBaseExtraPriority: 0.3
maxGlobal:8
upgradedFrom:dock-T1
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/造船厂/dockT3.ini`

~~~~ini

[core]

	name: dock-t3
	displayText: Factory
	displayDescription: -Create vehicles \n
	displayText_zh: 造船厂 T3
	displayDescription_zh: -生产装甲车辆 \n注意：会消耗资源

	class: CustomUnitMetadata

	price: 1002,population=20,materials=10,pertroleum=5
	maxHp: 30000
	mass: 9000
	generation_resources:-3,materials=-0.02,population=0.04,pertroleum=-0.011
	
	energyMax: 800
	energyRegen: 0.5
	energyNeedsToRechargeToFull: true
	
	#footprint used for collisions with units (left, up, right, down)
	footprint: -1,-1,1,2
	constructionFootprint: -2,-3,2,3

	buildingToFootprintOffsetX:11
	buildingToFootprintOffsetY:10
	techLevel: 1
	buildSpeed: 10s

	radius: 20
	
	buildingSelectionOffset: -6

	isBuilding: true
	isBio: false
	numBitsOnDeath: 12

	fogOfWarSightRange:10
						
	tags: building,factory

	exit_x: 0
	exit_y: 10
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true
[action_1]
	convertTo: dock-t4
    displayType: action
    price:  7000,population=80,materials=80,pertroleum=80
    text: 升级
	isLockedMessage:科技等级不够，请提高基地等级
    buildSpeed: 50s
	isLocked:if self.resource(type="grade")<4
	ai_isHighPriority:true

[canBuild_units]
	name:setRally,liangqi,seePolice,smallSubSeaUpinWater,TorpedoBoat,smallTorpedoBoat

	[graphics]
	total_frames: 1
	imageScale:0.9
	image: DryDockT3.png
	image_back: DryDockBackT3.png
	image_wreak: DryDockWreck.png
	image_turret: NONE
	image_shadow: NONE

[attack]
canAttack: false
canAttackFlyingUnits: false
canAttackLandUnits:   false
canAttackUnderwaterUnits: false
turretSize: 1
turretTurnSpeed: 1
maxAttackRange: 0
shootDelay: 1s


[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1
	
[movement]
	movementType: WATER
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	maxTurnSpeed: 0
	turnAcceleration: 0

[ai]
buildPriority: 0.6
noneGlobalExtraPriority: 0.7
maxEachBase: 1
maxGlobal:8
noneInBaseExtraPriority: 0.3
upgradedFrom:dock-T1
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/造船厂/dockT4.ini`

~~~~ini

[core]

	name: dock-t4
	displayText: Factory
	displayDescription: -Create vehicles \n
	displayText_zh: 造船厂 T4
	displayDescription_zh: -生产装甲车辆 \n注意：会消耗资源

	class: CustomUnitMetadata

	price: 1005,population=20,materials=10,pertroleum=5
	maxHp: 32000
	mass: 9000
	generation_resources:-1,materials=-0.04,population=0.05,pertroleum=-0.02
	
# action_1_convertTo: CH_Factory-t1
# action_1_displayType: action
# action_1_price:  3000,population=20,
# action_1_text: 升级
# action_1_buildSpeed: 40s


	energyMax: 800
	energyRegen: 0.5
	energyNeedsToRechargeToFull: true
	
	#footprint used for collisions with units (left, up, right, down)
	footprint: -1,-1,1,2
	#used for placement, and placement of other buildings
	constructionFootprint: -2,-3,2,3

	buildingToFootprintOffsetX:11
	buildingToFootprintOffsetY:10
	techLevel: 1
	buildSpeed: 10s

	radius: 20
	
	buildingSelectionOffset: -6

	isBuilding: true
	isBio: false
	numBitsOnDeath: 12

	fogOfWarSightRange:10
						
	tags: building,factory

	exit_x: 0
	exit_y: 10
	maxShield:1000
	shieldRegen:0
	startShieldAtZero:true

[canBuild_units]
name:setRally,liangqi,seePolice,smallSubSeaUpinWater,TorpedoBoat,smallTorpedoBoat

	[graphics]
	total_frames: 1
	imageScale:0.9
	image: DryDock.png
	image_back: DryDockBack.png
	image_wreak: DryDockWreck.png
	image_turret: NONE
	image_shadow: NONE

[attack]
canAttack: false
canAttackFlyingUnits: false
canAttackLandUnits:   false
canAttackUnderwaterUnits: false
turretSize: 1
turretTurnSpeed: 1
maxAttackRange: 0
shootDelay: 1s


[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=110) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=110)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1
	
[movement]
	movementType: WATER
	moveSpeed: 0
	moveAccelerationSpeed: 0
	moveDecelerationSpeed: 0
	maxTurnSpeed: 0
	turnAcceleration: 0

[ai]
buildPriority: 0.6
noneGlobalExtraPriority: 0.7
maxEachBase: 1
maxGlobal:8
noneInBaseExtraPriority: 0.3
upgradedFrom:dock-T1
[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/重型机枪塔/turret_t1.ini`

~~~~ini

[core]
    overrideAndReplace: c_turret_t1
    name:machineTurret-T1
    displayText:machineTurret
    displayText_zh: 陆地近防炮T1
    price: 4000,population=25,materials=20,pertroleum=20
    maxHp: 25000
    mass:9000
    radius:20
    techLevel: 1
    buildSpeed: 15s
    isBuilding:true
    tags:building,defender
    energyMax:250
    energyNeedsToRechargeToFull:true
    energyRegen:0.1
    energyRegenWhenRecharging:0.8
    constructionFootprint:-1,-1,1,1


[graphics]
    total_frames: 1
    image:body.png
    image_wreak:dead.png
    image_turret: Turret.png

    scaleImagesTo: 45
    scaleTurretImagesTo: 40
    #AUTO
    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1

[attack]
canAttack: true
canAttackFlyingUnits: true
canAttackLandUnits:   false
canAttackUnderwaterUnits: false
turretSize: 25
turretTurnSpeed: 6
maxAttackRange: 280
shootDelay: 17

[movement]
movementType:NONE

[turret_base]
    x:0
    y:0
    isMainNanoTurret:true
    invisible:true
[turret_1]
    x: 0
    y: 2
    shoot_sound:tank_firing
    shoot_sound_vol:1.1
    shoot_flame:small
    shoot_light:#FFEECCCC
    idleSweepAngle:180
    idleSweepDelay:210
    idleSweepSpeed:0.2
    recoilOffset: -0.5
    recoilOutTime: 6
    recoilReturnTime: 12
    size:34
    delay:4
    shoot_light:yellow
    energyUsage:2
    barrelOffsetX_onOddShots: 0
    aimOffsetSpread:0.1
    projectile:2
    image_drawOffsetX:0
    image_drawOffsetY:10
[turret_2]
    copyFrom:1
    isMainNanoTurret:false
    canShoot:true
    slave:true
    invisible:true
    x: 0
    y: 0
    warmup:30
    attachedTo:1
    delay:4
[turret_3]
    invisible:true
    copyFrom:2
    x: 0
    y: 0
    warmup:60
    attachedTo:1
    delay:4
[turret_4]
    invisible:true
    copyFrom:2
    x: 0
    y: 0
    warmup:30
    attachedTo:1
    delay:2
    projectile:1
# [turret_5]
#     invisible:true
#     copyFrom:2
#     x: 0
#     y: 0
#     warmup:60

[projectile_1]
    directDamage: 0
    areaDamage:10
    life: 300
    speed: 8.5
    frame: 1
    mutatorX_directDamageMultiplier:2
    mutatorX_ifUnitWithTags:air
    lightSize:.6
    lightColor: yellow
    drawSize: .7
    image:炮弹.png
[projectile_2]
    directDamage:80
    areaDamage:0
    life: 300
    speed: 8.5
    frame: 1
    mutatorX_directDamageMultiplier:2
    mutatorX_ifUnitWithTags:air
    lightSize:.0
    lightColor: yellow
    drawSize: .6
    image:炮弹.png
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除

[action_upgrade]
    text: 升级
    displayType: upgrade
    convertTo: machineTurret-T2
    buildSpeed: 81s
    price:10000, population=300,materials=250,pertroleum=100
    isLocked:if self.resource(type="grade", lessThan=3)
    isLockedMessage: 科技等级不足，请提升基地等级
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/重型机枪塔/turret_t2.ini`

~~~~ini

[core]
    name:machineTurret-T2
    displayText:machineTurret
    displayText_zh: 陆地近防炮T2
    price: 4000,population=25,materials=20,pertroleum=20
    maxHp: 30000
    mass:9000
    radius:20
    techLevel: 1
    buildSpeed: 15s
    isBuilding:true
    tags:building,defender
    energyMax:500
    energyNeedsToRechargeToFull:true
    energyRegen:0.1
    energyRegenWhenRecharging:1.2
    constructionFootprint:-1,-1,1,1


[graphics]
    total_frames: 1
    image:body.png
    image_wreak:dead.png
    image_turret: Turret T2.png

    scaleImagesTo: 45
    scaleTurretImagesTo: 39
    #AUTO
    image_shadow: AUTO
    shadowOffsetX:1
    shadowOffsetY:1

[attack]
canAttack: true
canAttackFlyingUnits: true
canAttackLandUnits:   false
canAttackUnderwaterUnits: false
turretSize: 25
turretTurnSpeed: 6
maxAttackRange: 300
shootDelay: 17

[movement]
movementType:NONE

[turret_base]
    x:0
    y:0
    isMainNanoTurret:true
    invisible:true
[turret_1]
    x: 0
    y: 2
    shoot_sound:tank_firing
    shoot_sound_vol:1.1
    shoot_flame:small
    shoot_light:#FFEECCCC
    idleSweepAngle:180
    idleSweepDelay:210
    idleSweepSpeed:0.2
    recoilOffset: -0.5
    recoilOutTime: 6
    recoilReturnTime: 12
    size:34
    delay:4
    shoot_light:yellow
    energyUsage:2
    barrelOffsetX_onOddShots: 0
    aimOffsetSpread:0.1
    projectile:2
    image_drawOffsetX:0
    image_drawOffsetY:10
    canShoot:false
[turret_2]
    copyFrom:1
    isMainNanoTurret:false
    canShoot:true
    slave:true
    invisible:true
    x: 11
    y: 0
    attachedTo:1
    delay:4
[turret_3]
    invisible:true
    copyFrom:2
    x: -11
    y: 0
    attachedTo:1
    
[turret_4]
    invisible:true
    copyFrom:2
    x: 11
    y: 0
    
    attachedTo:1
    projectile:1
[turret_5]
    invisible:true
    copyFrom:2
    x: -11
    y: 0
    

[projectile_1]
    directDamage: 0
    areaDamage:10
    life: 200
    speed: 10
    frame: 1
    mutatorX_directDamageMultiplier:2
    mutatorX_ifUnitWithTags:air
    lightSize:.6
    lightColor: yellow
    drawSize: .7
    image:炮弹.png
[projectile_2]
    directDamage:60
    areaDamage:20
    life: 100
    speed: 10
    frame: 1
    mutatorX_directDamageMultiplier:2
    mutatorX_ifUnitWithTags:air
    lightSize:.0
    lightColor: yellow
    drawSize: .6
    image:炮弹.png
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除

[ai]
    upgradedFrom: machineTurret-T1
~~~~

#### `mods/未定计划1.0alpha/Units/Construction/银行/BANK.ini`

~~~~ini

[core]
name: BANK
class: CustomUnitMetadata

displayText:  Fuel depot
displayDescription: -Produce income
displayText_zh: 铸币厂
displayDescription_zh: -产生资金 但会消耗物资

price: 900,population=5,materials=3
maxHp: 8000
mass: 9000
footprint: -1,-1,0,0
constructionFootprint: -1,-1,1,1
buildingToFootprintOffsetX:10
buildingToFootprintOffsetY:10
# buildingSelectionOffset: 10
displayFootprint:-1,-1,1,1
techLevel: 1
buildSpeed: 15s

radius: 16
generation_resources:20,population=0.08,materials=0.05
isBuilding: true
isBio: false
numBitsOnDeath: 5

tags:building
#----Actions----

    maxShield:1000
    shieldRegen:0
    startShieldAtZero:true
[hiddenAction_ai]
autoTrigger: if self.isControlledByAI()
requireConditional: if self.isControlledByAI()
addResources: 10

# [hiddenAction_资源返还]
# autoTriggerOnEvent:destroyed
# addResources:BP=2

#----/Actions----	
[graphics]
total_frames: 1
teamColorsOnTurret: false
imageScale: 1.5
image:  1.png
image_wreak: 1_dead.png
image_turret: NONE

#AUTO
image_shadow: NONE
shadowOffsetX:0
shadowOffsetY:0


[attack]
canAttack: false
canAttackFlyingUnits: true
canAttackLandUnits:   true
canAttackUnderwaterUnits: false

turretSize: 0
turretTurnSpeed: 6


maxAttackRange: 0
shootDelay: 80

[hiddenAction_sheildAdd]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield", greaterThan=0, withinRange=100) and self.resource(type="shield") <= 0
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=1000
	# alwaysSinglePress:true
[hiddenAction_sheildOut]
	autoTrigger:if numberOfUnitsInTeam(withTag="shield",lessThan=1, withinRange=100)
	# spawnUnits:tank
	# nearestUnit(withinRange=100).addResources:shield=200
	setResourcesWithLogic:shield=0
	alwaysSinglePress:true
	
[hiddenAction_killSelf]
	autoTrigger:if self.resource(type="grade") == 0
	setResourcesWithLogic:hp=-1

[movement]
movementType: NONE
moveSpeed: 0
moveAccelerationSpeed: 0.01
moveDecelerationSpeed: 0.01
maxTurnSpeed: 0
turnAcceleration: 0.1



[ai]

buildPriority: 0.7
recommendedInEachBaseNum:4
noneGlobalExtraPriority: 0.9
noneInBaseExtraPriority:1
maxEachBase: 6

[hiddenAction_leveiad]
	autoTrigger: if lastDamagedBy.tags(includes='lei') and self.hasTakenDamage(withinSeconds=1) 
	# 攻击者的标签包含lei
	temporarilyAddTags:leviad
	# showMessageToAllPlayers: 标签添加-----------

[hiddenAction_removeLeviad]
	autoTrigger:if self.tags(includes='leviad') and self.hasTakenDamage(laterThanSeconds=2)
	temporarilyRemoveTags:leviad
	# showMessageToAllPlayers: 标签移除
~~~~

#### `mods/未定计划1.0alpha/Units/Test/a_amphibious_jet/a_amphibious_jet.ini`

~~~~ini

[core]
name: a_amphibiousJet
class: CustomUnitMetadata
displayText:测试

showInEditor: false


#THIS UNIT IS NOT YET USED IN-GAME (but is mostly done)
#displayLocaleKey: amphibiousJet
#overrideAndReplace: amphibiousJet


price: 1
maxHp: 530
mass: 10000

techLevel: 2
buildSpeed: 0.001

availableInDemo: false

radius: 16
#displayRadius: 11
isBio: false
#softCollisionOnAll: 3
softCollisionOnAll: 5






[action_dive]

convertTo: a_amphibiousJet_underwater
displayType: action
price:  0
text: Dive
buildSpeed: 1.5s
whenBuilding_cannotMove: true
whenBuilding_playAnimation:dive

whenBuilding_temporarilyConvertTo:c_amphibiousJet_transition

isActive: if self.isOverWater()



[animation_dive]
blendIn: 0s
arm1_.5s: {x:0, y:-5}
arm2_.5s: {x:0, y:-5}
arm1_.7s: {x:0, y:-5}
arm2_.7s: {x:0, y:-5}

arm1_1.2s: {x:-4, y:-5}
arm2_1.2s: {x:4, y:-5}


arm1_3s: {x:-4, y:-5}
arm2_3s: {x:4, y:-5}




[animation_fly]
blendIn: 0s

arm1_0s: {x:-4, y:-5}
arm2_0s: {x:4, y:-5}

arm1_.5s: {x:-4, y:-5}
arm2_.5s: {x:4, y:-5}

arm1_0.8s: {x:0, y:-5}
arm2_0.8s: {x:0, y:-5}

arm1_1.1s: {x:0, y:-5}
arm2_1.1s: {x:0, y:-5}

arm1_1.3s: {x:0, y:0}
arm2_1.3s: {x:0, y:0}

arm1_99s: {x:0, y:0}
arm2_99s: {x:0, y:0}





[graphics]
total_frames: 1

image:        amphibious_jet.png
image_wreak:  amphibious_jet_dead.png
image_turret: NONE
#scaleImagesTo: 20
#scaleTurretImagesTo: 9

image_shadow: AUTO
shadowOffsetX:1
shadowOffsetY:1


lock_body_rotation_with_main_turret: true
lock_leg_rotation_with_main_turret: true

[attack]
turretRotateWithBody: false

canAttack: true
canAttackFlyingUnits: true
canAttackLandUnits:   true
canAttackUnderwaterUnits: false

turretSize: 10
turretTurnSpeed: 4
maxAttackRange: 170
shootDelay: 110



[turret_base]
x: 0
y: 0
idleDir:0

turnSpeed: 3.9
turnSpeedAcceleration: 0.5

canShoot: false


#recoilOffset: 0.5
#recoilOutTime: 3
#recoilReturnTime: 3


[turret_wing1]
#
x: 13
y: 10
attachedTo: base
slave: true

invisible: true

projectile: lightning
turnSpeed: 5.0
turnSpeedAcceleration: 1.5

shoot_sound:lighting_burst
shoot_sound_vol:0.3
#shoot_flame:CUSTOM:sparks2*3, CUSTOM:lightSlowFade
shoot_flame:CUSTOM:lightSlowFade

#shoot_light:#FFcceeee

canShoot: true

size: 0

#energyUsage: 1

warmup:35

chargeEffectImage: SHARED:lighting_charge2.png

warmupCallDownRate: 0.3




[turret_wing2]

x: -13
y: 10

copyFrom:wing1

warmup:35

linkDelayWithTurret:wing1



[projectile_lightning]
#directDamage: 310
directDamage: 140

life: 25
instant: true
lightingEffect: true
largeHitEffect: true


shieldDamageMultiplier: 1
shieldDefectionMultiplier: 0.1

buildingDamageMultiplier: 0.5

explodeEffect:CUSTOM:lightningShock*1, CUSTOM:sparks*3

explodeEffectOnShield:CUSTOM:lightningShock*1, CUSTOM:hitLightFlash


[effect_hitLightFlash]
priority:high

image: SHARED:light_50.png
life: 17
fadeOut: true
attachedToUnit: false
color: #63e6e8

scaleFrom: 1.8
scaleTo: 1.8
alpha: 0.6
drawUnderUnits:false

[effect_lightningShock]
life: 60

xOffsetRelative: 0
yOffsetRelative: 0
hOffset: 0
dirOffset: 0
dirOffsetRandom:180

fadeInTime: 0
fadeOut: false

attachedToUnit: false


image: SHARED:lightning_shock.png
total_frames: 14
animateFrameStart: 0
animateFrameStartRandomAdd: 2
animateFrameEnd: 13
animateFramePingPong: false
animateFrameSpeed: 0.5
animateFrameSpeedRandom: 0.2

alpha:0.6

[effect_sparks]
attachedToUnit: false
life: 150
physics: true
xSpeedRelativeRandom: 1.1
ySpeedRelativeRandom: 1.1
hSpeed: 1.5
image: SHARED:spark.png
priority: verylow



[effect_sparks2]
attachedToUnit: false
life: 150
physics: true
xSpeedRelativeRandom: 0.5
ySpeedRelativeRandom: 0.5
hSpeed: 1

ySpeedRelative:2

image: SHARED:spark.png
priority: verylow

[effect_lightSlowFade]

image: SHARED:light_50.png
life: 40
fadeOut: true
attachedToUnit: true
color: #63e6e8

scaleFrom: 0.3
scaleTo: 0.2

alpha: 1.7





[arm_1]
x:12
y:8
image_end:amphibious_jet_p1.png
image_end_shadow: SHADOW:amphibious_jet_p1.png

drawOverBody:true
image_end_teamColors:true


[arm_2]
x:-12
y:8
image_end:amphibious_jet_p2.png
image_end_shadow: SHADOW:amphibious_jet_p2.png

drawOverBody:true
image_end_teamColors:true





[movement]
movementType: AIR
moveSpeed: 1
moveAccelerationSpeed: 0.03
moveDecelerationSpeed: 0.03

targetHeight:24


landOnGround: false

reverseSpeedPercentage:0


maxTurnSpeed: 3.7
turnAcceleration: 0.3

moveSlidingMode :true
moveIgnoringBody:true
moveSlidingDir:  181


slowDeathFall: false
~~~~

#### `mods/未定计划1.0alpha/Units/Test/a_amphibious_jet/a_amphibious_jet_transition.ini`

~~~~ini

[core]
name: a_amphibiousJet_transition
class: CustomUnitMetadata
showInEditor: true

copyFrom: a_amphibious_jet.ini

overrideAndReplace: NONE



[attack]

canAttack: false


[movement]
movementType: AIR
moveSpeed: 0

moveAccelerationSpeed: 0.03
moveDecelerationSpeed: 0.03


targetHeight:-2
targetHeightDrift:0.5


maxTurnSpeed: 1.5
turnAcceleration: 0.2




[ai]

#this also groups actions between units in UI
upgradedFrom: a_amphibiousJet
~~~~

#### `mods/未定计划1.0alpha/Units/Test/a_amphibious_jet/a_amphibious_jet_underwater.ini`

~~~~ini

[core]
name: a_amphibiousJet_underwater
class: CustomUnitMetadata

# showInEditor: true

copyFrom: a_amphibious_jet.ini

# overrideAndReplace: NONE


[graphics]
movementEffect:        CUSTOM:splash
#movementEffectReverse: CUSTOM:splash
#movementEffectReverseFlipEffects: true
movementEffectRate: 10



[action_dive]
isVisible:false



[action_fly]

convertTo: a_amphibiousJet_transition
displayType: action
price:  0
text: Fly
buildSpeed: 1.5s
whenBuilding_playAnimation:fly
whenBuilding_temporarilyConvertTo:a_amphibiousJet_transition

whenBuilding_cannotMove: true




[attack]

canAttackFlyingUnits: false
canAttackLandUnits:   true
canAttackUnderwaterUnits: true
canAttackNotTouchingWaterUnits: false

maxAttackRange: 100

[turret_base]

turnSpeed: 1.9
turnSpeedAcceleration: 0.3



[arm_1]
x:8
y:3

[arm_2]
x:-8
y:3



[effect_splash]

life: 80
stripIndex: effects
frameIndex: 13

scaleFrom: 0.9
scaleTo: 1.3
alpha: 0.2
atmospheric:true

fadeInTime: 3
fadeOut:true

dirOffsetRandom:180

xSpeedAbsoluteRandom: 0.1
ySpeedAbsoluteRandom: 0.1
ySpeedRelative:-0.2
hSpeed:0.1

yOffsetRelative:-5


attachedToUnit: false
drawUnderUnits:true





[movement]
movementType: WATER
moveSpeed: 0.4

moveAccelerationSpeed: 0.03
moveDecelerationSpeed: 0.03


targetHeight:-10
targetHeightDrift:0.5




maxTurnSpeed: 1.5
turnAcceleration: 0.2


[ai]

#this also groups actions between units in UI
upgradedFrom: a_amphibiousJet
~~~~

### 资源 INI 原文

#### `mods/core/resources/credits.ini`

~~~~ini
# 全局资源：资金 / Credits
# 资源系统的显示名称、颜色与可见性都在这里配置。

[global_resource]
name: credits
displayName: 资金
displayNameShort: $
displayColor: #59F2B8
hidden: false
displayWhenZero: true
displayRoundedDown: true
priority: 1
~~~~

## 新增 / 修改单位的流程

1. 从 [ASSETS.md](ASSETS.md) 选一张允许的 `.png` 贴图，不能猜路径。
2. 在 `mods/core/units/` 新建或复制一个 `<id>.ini`，不需要新建 `.tscn`。
   - `[core]`：`name`、`displayName`、`price`、`maxHp`、`mass`、`isBuilding`、`isBuilder`、`tags`
   - `[graphics]`：`image`、`imageScale`；有炮塔时加 `image_turret`；建筑可加 `image_top`
   - `[movement]`：可移动单位的 `maxSpeed` / `acceleration` / `deceleration` / `turnSpeed`
   - `[attack]` / `[turret_1]` / `[projectile_1]`：攻击单位填写射程、冷却、炮塔与抛射体
   - 建造者：`isBuilder=true` + `canBuild=extractor,landFactory` + `buildRate` / `buildContactRange`
   - 建筑：`isBuilding=true` + `footprint`，需要生产时填 `canProduction` / `producesUnit` / `productionInterval`
3. 新增资源时，在 `mods/core/resources/` 新建 `<resource>.ini`，使用 `[global_resource]` 配置名称、颜色与可见性。
4. 在 [scripts/game_map.gd](scripts/game_map.gd) 的 `_spawn_economy()` 里引用初始单位，
   或把 ID 填入生产/建造列表。
5. HUD 会根据 `canBuild` / `canProduction` 自动显示操作按钮。
6. 生产建筑会自动加入 `production_buildings` 组，用于游戏结束判定。
7. 修改后运行 `python tools/generate_mods_md.py` 刷新本文档。

## 当前素材映射

| 用途 | 素材路径 |
|---|---|
| 基地 | `res://assets/units/outpost/outpost.png` |
| 资源收集器 | `res://assets/units/extractor/extractor.png` |
| 兵工厂 | `res://assets/units/mech_factory/mechFactoryBottom.png` + `mechFactoryTop.png` |
| 建造者 | `res://assets/units/mech_engineer/body.png` |
| 坦克车体 | `res://assets/units/tanks/tank.png` |
| 坦克炮塔 | `res://assets/units/tanks/tank_turret.png` |
| 矿点 / 资源图标 | `res://assets/units/resource_deposits/crystal.png` |
| 资金图标 | `res://assets/units/resource_deposits/creditsCrate.png` |
| 抛射体 | `res://assets/units/experimental_carrier/projectile.png` |
| 尾焰 | `res://assets/units/shared/glow_sharp.png` + `spark.png` |

## 经济与规则

- 玩家初始资金：500
- 基地：每秒 +1 资金；可生产建造者
- 资源收集器：每秒 +3 资金
- 兵工厂：可生产坦克
- 建造者：可建造资源收集器 / 兵工厂
- 预建造放置不扣资源；建造者抵达工地并真正开始施工时才扣除建筑的资源造价；资源不足时建造者在工地等待。生产单位加入生产队列时按单位逐个扣款
- 建造：建筑先进入“建造中”，建造者走到 `buildContactRange` 内发射光束，按 `buildRate` 推进进度；建筑贴图从透明逐渐变实，下方显示蓝色进度条
- 建造可以中断：移动建造者会停止施工，建筑保留进度；选中建造者后右键未完成建筑可继续建造
- 多选建造者：所有选中的建造者会共同建造 / 继续建造同一建筑，施工进度按建造者数量叠加
- 修理：选中建造者后右键受损的己方建筑，建造者靠近后发射光束，按 `repairRate` 恢复生命；多个建造者可以同时修理
- 生产队列：每次点击生产按钮，为每个选中的同类生产建筑追加一个单位；一次只生产一个，完成后自动开始队列中的下一个
- 多选生产建筑：可同时下达生产指令，例如选中两个基地各生产一个建造者，最终得到两个建造者
- 生产：建筑按 `productionInterval` 推进生产进度，下方显示橙色进度条；完成后单位从建筑下方出口出现并默认向下走出
- 集结点：选中已建成的生产建筑后右键地面设置集结点，之后生产的单位会自动前往该点；只显示集结点连线，不显示圆点，选中建筑时显示直线，取消选中后隐藏连线
- 建造预览：放置模式下建筑预览跟随鼠标；可放置时为绿色，地形不可建、超出建造范围、位置被占用或资金不足时为红色
- 预建造：放置模式下按住左键拖拽可连续安排多个建造位置；按住 Shift 放置后不会退出放置模式；右键或 Esc 结束。每次放置都会加入选中建造者的建造队列，建造者按顺序逐个建造
- 预建造建筑以较低透明度显示，轮到建造时随进度淡入
- 生产按钮：普通点击生产 1 个；按住 Shift 点击一次最多加入 5 个（受当前资金限制）；按钮右上角显示当前待生产数量（包含正在生产的那一个，数量为 1 时也显示）
- 抛射物：独立于碰撞图层飞行，途中不会命中或伤害其他单位；只有抵达目标点时才会结算直接伤害/范围伤害。追踪弹会持续更新目标点，目标提前死亡时飞向最后已知位置
- 地图：64×36 格，包含雪原、冰湖、岩浆盆地、悬崖、河流与桥梁等不同区域
- 岩浆边界：单位允许最多 10 像素压入与可行走地块相邻的岩浆边缘，避免在岩浆边卡死
- 双击己方单位：选中当前相机视口内所有同类型己方单位（不是整张地图）
- 建造 / 生产操作按钮位于右侧单位面板，88×88 正方形、一排两个，显示对应建筑 / 单位的预览图；资金不足时按钮灰化且不可点击
- 资金显示为 `$当前资金 (+每秒收入)`；每秒收入为所有已建成产钱建筑的 `generation_credits / generation_delay` 之和
- 资源收集器不属于生产建筑；基地和兵工厂属于
- 某阵营所有生产建筑被摧毁后，该阵营失败
- 敌方 AI：拥有独立资金池（默认 600 起）和独立收入；会自动生产建造者、修建资源收集器/兵工厂、生产坦克
- 敌方 AI 的生产建筑会自动设置集结点，新生产的单位先到集结点集合；兵力达到阈值（默认 5）后成波进攻玩家基地
- 敌方 AI 会优先回防靠近其基地的玩家单位，并尝试重建被摧毁的资源收集器/兵工厂
- 敌方 AI 的参数位于 `scripts/enemy_commander.gd`：`starting_credits`、`collector_target`、`arsenal_target`、`attack_threshold` 等（内部变量名，实际建筑 ID 为 `extractor` / `landFactory`）

## 代码表（完整，按原表章节）

> 下面是 Excel `代码表HX` 的全部有效条目，共 17 个章节、1006 条代码。原表的 `#====` 分隔说明以引用形式保留。

目录：
1. 核心 [core]
2. 建造 [canBuild_NAME]
3. 图像 [graphics]
4. 攻击 [attack]
5. 炮塔 [turret_NAME]
6. 抛射体 [projectile_NAME]
7. 运动 [movement]
8. AI [ai]
9. 腿脚胳膊 [leg_#] / [arm_#]
10. 附属 [attachment_NAME]
11. 效果 [effect_NAME]
12. 动画 [animation_NAME]
13. 行动/动作/触发 [action_NAME] / [hiddenAction_NAME]
14. 全局资源 [global_resource_NAME]
15. 局部资源 [resource_NAME]
16. 模板 [template_NAME]
17. 注释 [comment_NAME]

### 核心 [core]

> 通用代码,多是必要的代码，如果不包括这些，可能导致错误

> 单位统计代码

> UI和图形代码

> 仅构建代码

> 杂项代码

> 运输代码

> 资源节点代码

> 资源收集器代码

> 建筑和工厂代码

> 死亡代码

> 动作代码

> Luke和我都不推荐使用的代码。不译（可以使用，但是有更好的方法）

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `name:` | 名字 | string | 定义单位原始名称，可以是中文。游戏使用它区分其它单位。如果没有在displayText或者语言文件设置显示名称，那么它也将作为单位的显示名称。<br>具体描述文件位置:assets/translationsStrings_zh.properties格式:units.单位名称.name=写单位显示的名称<br>units.单位名称.description= [[填单位显示的描述]] | name:customTank1<br>name:自定义坦克<br>name:shibainu |
| `altNames:` | 别名 | string(s) | 以逗号分隔的名称列表。像名称一样，但优先级较低，对于启用多个自定义nod有用。 | altNames:custTank1,customTank1,cTank1 |
| `class:` | 类 | string | 无实际用处，可以删除。Luke说：保留供将来使用，默认情况下必须为CustomUnitMetadata。 | class: CustomUnitMetadata |
| `strictLevel:` | 严格级别 | float | 默认值为0，忽略代码重复。设为1时如果当前单位内有重复代码，则报错。建议添加到"all-units.template"以应用于所有单位,进行统一查错。 | strictLevel:1 |
| `price:` | 价格 | int(price) | 设定单位造价，可以是负数，负数时提直接供资金。 | price: 500 |
| `mass:` | 质量 | int | 单位的“重量”定义了它与其他单位的碰撞方式，值越大，推动就越困难。 | mass: 3000 |
| `techLevel:` | 科技等级 | int | 设置单位的科技等级，共有3个级别，1级GUI显示为绿色，2、3级显示为黄色。 | techLevel: 1 |
| `buildSpeed:` | 建造速度 | float / s | 建造此单位需要的时间，填秒。以前的计算方式为：此处所填时间=1÷(60x你需要的秒)如果定义了工厂速率则需要乘以建造乘数。 | buildSpeed: 3s |
| `radius:` | 半径 | int | 单位的实际碰擦体积，也是实际的可选择范围。其光圈在displayRadius覆盖时真实体积不变。 | radius: 20 |
| `isBio:` | 是生物 | bool | 此单位是否为生物，为生物则影响死亡声音和血迹（图像在drawable/blood_mark.png，hideScorchMark：true时可以隐藏）非生物则为黑色爆炸效果。 | isBio: true |
| `isBug:` | 是虫子 | bool | 是否为虫子，用于沙盒中的单独分类。 | isBug: false |
| `isBuilder:` | 是建造者 | bool | 若需要此单位建造建筑物，则通常需要此代码。并且默认设为[ai] useAsBuilder。 | isBuilder: true |
| `streamingCost` | 流式造价 | int(price) | 就像价格，但在建造时逐渐消耗资金，如果在构建过程中资源耗尽，建造或生产队列将暂停。就像是红警中那样。铁锈默认是预先扣除资金。 | streamingCos:100 |
| `switchPriceWithStreamingCost` | 切换价格为流造价 | bool | 快捷设置为默认资金消耗方式或为流式建造方式。建议使用模板快速将一个模组为所有单位切换流资源。 | switchPriceWithStreamingCost:true |
| `maxHp:` | 生命值 | int | 单位最大生命值，默认生成时即为此值。 | maxHp: 200 |
| `selfRegenRate:` | 生命恢复速度 | float | 此数值决定每帧增加血量。游戏内默认速度下，一秒为60逻辑帧，而你看到的FPS帧数为渲染帧，所以电脑上几百帧和手机上60帧和省电模式下30帧并不影响计算。所以不要写太大。可以写负值用于自毁。 | selfRegenRate: 0.01 |
| `maxShield:` | 护盾值 | int | 单位最大护盾值，默认生成时即为此值。如果设置了startShieldAtZero:true，则初始为0. | maxShield: 500 |
| `startShieldAtZero:` | 护盾初始为0 | bool | 如果为true，则单位护盾值从0开始增加。 | startShieldAtZero: true |
| `shieldRegen:` | 护盾恢复速度 | float | 此数值决定每帧增加护盾值，游戏内一秒为60帧，所以不要写太大。可以写负值。 | shieldRegen: 0.15 |
| `energyMax:` | 能量值 | float | 默认值为0。可以用作炮塔，激光防御和行动的弹药的能量。 | energyMax: 1 |
| `energyRegen:` | 能量恢复速度 | float | 能量每帧恢复速度，游戏内一秒为60帧，所以不要写太大。可以写负值。 | energyRegen: 0.01 |
| `energyRegenWhenRecharging` | 充能时能量恢复速度 | float | 能量恢复是持续的，如果你设置了energyNeedsToRechargeToFull，那么攻击时按energyRegen恢复，耗尽时的灰条按此处设定值恢复。 | energyRegenWhenRecharging:0.1 |
| `energyStartingPercentage:` | 能量初始百分比 | float | 单位生成时所携带的能量百分比。 | energyStartingPercentage: 0.5 |
| `energyNeedsToRechargeToFull:` | 能量需要充满 | float | 若果能量耗尽，则需要完全充能才能进行攻击。 | energyNeedsToRechargeToFull: true |
| `energyDisplayName` | 能量显示名称 | string | 能量显示名称,目前似乎无效.1.15 | energyDisplayName:柴犬 |
| `armour:` | 装甲 | int | 抵消敌方攻击所造成的伤害。 | armour: 6 |
| `armourMinDamageToKeep:` | 装甲最低伤害 | int | 至少造成多少点伤害，默认为1.防止护甲太高完全打不动。 | armourMinDamageToKeep: 2 |
| `borrowResourcesWhileAlive:` | 资源活着时借用 | price | 创建时获取这些资源，删除或销毁时将其返回。例如用于电力逻辑，负数供电和正数耗电。 | borrowResourcesWhileAlive: gold=10 |
| `generation_resources:` | 资源获取 | price | 单位定时获得的资源，可自定义资源。 | generation_resources: credits=5, gold=20 |
| `generation_active:` | 资源取得条件 | logicBoolean | 获取资源条件。可用于受损时无法产出。 | generation_active: if not self.hp(lessThan=100) |
| `generation_credits:` | 资金获取 | int | 生成资源，仅用于默认的资金，也就是铁锈默认的金钱。 | generation_credits: 2 |
| `generation_delay:` | 资金获取时间 | int | 多久帧添加添加一次资源(generation_creditsvi指定数值)。默认值为40，一秒为60帧。Luke不建议使用。 | generation_delay: 40 |
| `showInEditor:` | 显示在沙盒中 | bool | 设置为false可在沙箱编辑器中隐藏此单位。 （默认为true） | showInEditor: false |
| `displayText:` | 界面显示名称 | LocaleString | 默认单位显示给玩家的单位名称。不填则显示core下的单位name。此条目依据语言设定不同会被下一条覆盖。 | displayText: Custom Tank |
| `displayText_{LANG}:` | 界面显示文本多语言 | string | 为单位名称添加多语言支持。此方法并不方便，不如设置游戏内部语言文件，建议催luke改。zh(中文通用) zh-cn(简体) zh-tw(台湾) zh-hk中文(香港) en(英语通用) ru(俄语) 其它自查(此列表并不全)，不过你应该不会闲着支持这么多语言。西班牙语（西班牙）es-ES、葡萄牙语（葡萄牙）pt-PT、日语ja、阿姆哈拉语am、爱沙尼亚语et、保加利亚语bg、冰岛语is、波兰语pl、丹麦语da、德语de、法语（法国）fr-FR、法语（加拿大）fr-CA、菲律宾语fil、芬兰语fi、韩语ko、荷兰语nl、加泰罗尼亚语ca、捷克语cs、克罗地亚语hr、拉脱维亚语lv、立陶宛语lt、罗马尼亚语ro、马来语ms、南非荷兰语af、挪威语no、葡萄牙语（巴西）pt-BR、瑞典语sv、塞尔维亚语sr、斯洛伐克语sk、斯洛文尼亚语sl、斯瓦希里语sw、泰语th、土耳其语tr、乌克兰语uk、西班牙语（拉丁美洲）es-419、希伯来语he、希腊语el、匈牙利语hu、意大利语it、印地语hi、印度尼西亚语id in、英语（美国）en-US、英语（英国）en-GB、越南语vi、祖鲁语zu | displayText_es: Tanque Personalizado<br>displayText_zh:中文名 |
| `displayDescription:` | 界面显示描述 | LocaleString | 单位显示给玩家的单位描述。 | displayDescription:-Fast movement\n炮灰 |
| `displayDescription_{LANG}:` | 界面显示描述_其它语言 | string | 为单位描述添加多语言支持。此方法并不方便，不如设置游戏内部语言文件，建议催luke改。地区码见上。 | displayDescription_es: -Movimiento rápido\n-Daño ligero |
| `displayLocaleKey:` | 界面显示内部调用 | string | 调用内部语言文件的单位名称和说明的翻译文件。 | displayLocaleKey: units.mechArtillery |
| `displayRadius:` | 单位选择时显示圆圈 | int | 修改选择单位时显示的绿色圆圈，不更改实际碰撞(radius)和可选择范围。 | displayRadius: 20 |
| `uiTargetRadius` | 为目标时半径 | int | 默认值为displayRadius。当攻击/回收/等等这个单位使用半径 | uiTargetRadius:20 |
| `shieldRenderRadius:` | 单位护盾显示半径 | int | 护盾绘制半径，默认值比半径大一点。可以设置在单位上显示更大或更小的护盾圈。 | shieldRenderRadius: 12 |
| `shieldDisplayOnlyDeflection:` | 护盾只在受攻击时显示 | bool | 隐藏护盾，只在受到攻击时显示。 | shieldDisplayOnlyDeflection: true |
| `shieldDeflectionDisplayRate:` | 护盾消失速度 | float | 默认值为4。数值越大消失越快。 | shieldDeflectionDisplayRate: 3 |
| `showOnMinimap:` | 显示在小地图上 | bool | 默认为true。如果为false，则在小地图上不显示此单位。 | showOnMinimap: false |
| `showOnMinimapToEnemies` | 显示于敌人小地图 | bool | 是否在敌人小地图上显示。目前不支持逻辑。 | showOnMinimapToEnemies:false |
| `showActionsWithMixedSelectionIfOtherUnitsHaveTag:` | 混合所选单位所显示的行为 | tags | 如果选择的单位都包含此处使用的标签，则合并“行为(action)”。比如你的步兵通过部署转化成另一个单位，在混合时可以当作同一个单位处理，不再是默认的谁都无法执行操作。例子如红警的盟军大兵在混合选中后依旧可执行部署或解除。 | showActionsWithMixedSelectionIfOtherUnitsHaveTag:tag_联系 |
| `isBuilding:` | 是建筑 | bool | 定义单位是否为建筑物。 | isBuilding: true |
| `footprint:` | 建筑碰撞范围 | ints | 填四个数值(左，上，右，下)，单位是格子，建筑默认占一格，向左和向上需要填负数，填整数在选择时有偏移。<br>四个数值可以完全颠倒，这样不会阻碍单位移动。<br>决定建筑单位碰撞体积，此区域内单位不能通过，如果在单位运动途中单位则会绕过。单位实际可选择面积使用的是radius。 | （1x1）footprint: 0,0,0,0<br>（2X2）footprint: 0,0,1,1<br>（3X3）footprint: -1,-1,1,1 |
| `constructionFootprint:` | 建筑覆盖范围 | ints | 基础规则同上，这个区域内不能建造建筑，但是单位可以通过。一般需要设定比上一个面积大。好处是即使建造的密密麻麻，单位也有路可走 | constructionFootprint: -1,-1,1,3 |
| `displayFootprint:` | 建筑选择UI | ints | 基础规则同上，用于选择单位时UI显示。不设定则默认为建筑覆盖区域。 | displayFootprint: 0,0,1,1 |
| `buildingSelectionOffset:` | 建筑UI调整 | int | 默认值为0。以像素为单位对选框额外设定。 | buildingSelectionOffset: 4 |
| `buildingToFootprintOffsetX:` | 建筑X轴偏移 | float | 设置X轴位置偏移，默认10.若设置非对称的建筑，单位会根据覆盖范围会挤在角上，这时如果要准确显示就需要额外偏移。与直接使用图像偏移的区别:<br>由于铁锈判断选中单位是根据单位体积(radius),因此图像偏移实际上单位的位置不变，会容易造成点击时的误差。而当前代码实际上是移动单位，则不会造成这个问题。 | buildingToFootprintOffsetX: 4 |
| `buildingToFootprintOffsetY:` | 建筑Y轴偏移 | float | 设置Y轴位置偏移，默认10.其它参上条 | buildingToFootprintOffsetY: 6 |
| `placeOnlyOnResPool:` | 建筑只能建造在资源池上 | bool | 通常用于提取器，会强制在资源池中进行建筑物构造。可以用于在自定义战役中限制某单位只能在某地建造。 | placeOnlyOnResPool: true |
| `selfBuildRate:` | 自动建造速度 | float | 此单位自动构造所需要的时间，目前用于虫族。计算方式为：此处所填时间=1÷(60x你需要的秒)。 | selfBuildRate: 0.0008 |
| `ignoreInUnitCapCalculation` | 不计入单位数量统计 | bool | 铁锈中有单位数量上限设定，填true时不计入统计，多用于辅助单位，建筑物的默认值为true。 | ignoreInUnitCapCalculation:true |
| `copyFrom:` | 复制数据自 | file(s) (ini) | 加载其它文件的单位数据作为该单位的默认值，支持多个文件。无后缀名限制，可不写dont_load，用于模块化。 | copyFrom: ROOT:defaultTanks.template, tankT1.ini |
| `dont_load:` | 禁止加载 | bool | 不加载此单位，缺失数据时不会出错。与copyFrom一起使用时很有用。 | dont_load: true |
| `overrideAndReplace:` | 覆盖单位 | string(s) | 用此单位覆盖另一个单位，地图上所有单位也将被替换，可以用来替换dex内无法修改的单位。 | overrideAndReplace: builder, combatEngineer |
| `onNewMapSpawn:` | 地图位置产生指定单位 | string | 在地图上添加此单位。可以用于覆盖铁锈默认的资源逻辑。参数：<br>emptyResourcePools_asNeutral  产生位置于空资源池，并且为中立所属<br>emptyOrOccupiedResourcePools_asNeutral 空的或者已经占用的资源池，并且为中立所属<br>mapCenter_asNeutral 地图中心，且为中立所属<br>mapCenter_eachActiveTeam 地图中心，且给与每个玩家<br>spawnPoint_eachActiveTeam 玩家初始位置，给与每个玩家 | [core]<br>name:钻矿机<br>onNewMapSpawn:emptyResourcePools_asNeutral |
| `globalScale:` | 全局缩放 | float | 废弃代码，不要用。将一个单位按比例放大，但不放大攻击力。默认值为1。不建议更改。 | globalScale: 2 |
| `isLocked:` | 锁定 | bool | 禁止建造该单位。可以与overrideAndReplace一起使用，以限制玩家可以建造的单位。 | isLocked: true |
| `isLockedIfGameModeNoNuke:` | 禁核模式锁定 | bool | 如果在游戏开始前选择了禁用核武器，禁止建造此单位。 | isLockedIfGameModeNoNuke: true |
| `experimental:` | 实验单位标志 | bool | 标记单位为实验单位。影响缩小图标和游戏结束统计。 | experimental: true |
| `stayNeutral:` | 保持中立 | bool | 设置为false时，单位处于中立队伍情况下，禁止靠近时更改为玩家所属。仍然有其它方式获得。 | stayNeutral: false |
| `createNeutral:` | 创建时中立 | bool | 设置为true时，产生该单位总是自动转变为中立队伍。创建时中立，但不妨碍玩家捕获。 | createNeutral: true |
| `createOnAggressiveTeam:` | 创建为敌对中立 | bool | 设置为true时，此中立单位对所有玩家有敌意。 | createOnAggressiveTeam: true |
| `tags:` | 标签 | string(s) | 标签，用于对单位进行分类，用于实现各种各样的特殊作。比如单位数量限制，伤害修正，增益损益，触发条件等等 | tags: tank, smallTank, piercingDamage |
| `defineUnitMemory` | 定义单位内存 | — | 为每个单元创建唯一的自定义存储变量。允许的类型:boolean, float/number, unit, string<br>格式:defineUnitMemory:类型 变量名称<br>"defineUnitMemory: boolean nukeActive,boolean laserReady, float experience, unit nextTarget, unit homeBase, string customText<br>" | defineUnitMemory:unit attackunit |
| `fogOfWarSightRange:` | 视野 | int | 设置单位视野，在战争迷雾中可以看到的瓷砖数量。默认为15。 | fogOfWarSightRange: 18 |
| `fogOfWarSightRangeWhileNotBuilt` | 未完成时视野 | int | 填数值，当建筑或单位没有建造完成时，它的视野范围 | fogOfWarSightRangeWhileNotBuilt:3 |
| `softCollisionOnAll:` | 碰撞体积软化 | int | 与其他单位碰撞时产生柔和的碰撞效果，填负数会导致单位相互吸引。 | softCollisionOnAll: 3 |
| `disableAllUnitCollisions:` | 禁用碰撞 | bool | 如果为true，则该单位无视与其它单位碰撞。无碰撞体积单位可以用于固定位置制造效果，或是用于一些不影响单位通行的场景。 | disableAllUnitCollisions: true |
| `isUnrepairableUnit:` | 禁止被修复 | bool | 如果为true，则任何单位都无法修复此单位。但负伤害仍然可以维修。 | isUnrepairableUnit: true |
| `isUnselectable:` | 禁止选择 | bool | 如果为true，则无法选择单位。 （包括AI）可用于效果单位，禁止被玩家选择。 | isUnselectable: true |
| `isUnselectableAsTarget` | 禁止选择和作为目标 | bool | 默认效果为isUnselectable。可以用来创造不能被选择但是可以被攻击，回收的单位 | isUnselectableAsTarget:true |
| `isPickableStartingUnit:` | 为可选初始单位 | bool | 如果为true，则将单位添加到游戏高级设置菜单中，用于可选初始单位菜单。 | isPickableStartingUnit:true |
| `startFallingWhenStartingUnit:` | 为可选单位开局后从天而降 | bool | 如果为true，则游戏开始时，此单位会从从天而降。 | startFallingWhenStartingUnit: true |
| `soundOnAttackOrder:` | 攻击指令音效 | sound(s) | 填音效名称列表。用,隔开。每次下达攻击指令时只播放其中一个。仅支持.ogg和.wav格式，注意如果你mod用于pc端，则不要直接修改后缀名，要转换格式。 | soundOnAttackOrder: tankAttackOrder1.ogg:0.6, tankAttackOrder2.ogg |
| `soundOnMoveOrder:` | 移动指令音效 | sound(s) | 填声音名称列表。用,隔开。每次下达移动指令时只播放其中一个。仅支持.ogg和.wav格式，注意不要直接修改后缀名，要转换格式。 | soundOnMoveOrder: tankMoveOrder1.ogg, tankMoveOrder2.ogg |
| `soundOnNewSelection:` | 选择指令音效 | sound(s) | 填声音名称列表。用,隔开。每次下达选择指令时只播放其中一个。仅支持.ogg和.wav格式，注意不要直接修改后缀名，要转换格式。 | soundOnNewSelection: tankSelection1.ogg, tankSelection2.ogg |
| `canNotBeDirectlyAttacked:` | 禁止直接攻击 | bool | 无敌，如果为true，任何单位都不能直接瞄准此单位，也不会受到范围武器伤害。则还将在胜利/失败检查中跳过检查。 | canNotBeDirectlyAttacked: true |
| `canNotBeDamaged` | 禁止受到伤害 | bool | 无敌，可被敌方攻击，但不造成实质伤害。如果canNotBeDirectlyAttacked为true,此语句为false,则不可被直接攻击但受到范围伤害。 | canNotBeDamaged:true |
| `canNotBeGivenOrdersByPlayer:` | 禁止接受指令 | bool | 如果为true，则单位不会接受玩家或AI的命令。可以选中查看信息。 | canNotBeGivenOrdersByPlayer: true |
| `canOnlyBeAttackedByUnitsWithTags:` | 仅许带此标签单位攻击 | strings(s) | 填标签，只有带有这些标签的单位才能直接定位到该单位。 | canOnlyBeAttackedByUnitsWithTags: piercingTank, powerfulTank |
| `transportSlotsNeeded:` | 运输占用位置 | int | 默认值为1。此单位在运输载具中占据的格子数。 | transportSlotsNeeded: 2 |
| `maxTransportingUnits:` | 运输槽位数量 | int | 该单位载员格子数量。 | maxTransportingUnits: 5 |
| `transportUnitsRequireTag:` | 被运输单位需要标签 | string(s) | 仅允许运输具有这些标签之一的单位。可以用于运输类型分类，如人运物资，步兵车运人，气垫船运车辆。或是子机限制，如航母飞机只能降落到航母。 | transportUnitsRequireTag: smallTank, soldier |
| `transportUnitsRequireMovementType:` | 被运输单位类型限制 | movementTypes | 仅允许运输具有这些移动类型之一的单位。默认陆地。比如可以设定某单位可以运输空军以实现停机坪，只运输海军等。 | transportUnitsRequireMovementType: AIR, WATER |
| `transportUnitsBlockAirAndWaterUnits:` | 禁止运输空军和海军 | bool | 禁止运输空军和海军，默认为true。如果为true，则此单位只能运输LAND单位。 | transportUnitsBlockAirAndWaterUnits: false |
| `transportUnitsKeepBuiltUnits:` | 单位建造完成时保留在载具内 | LogicBoolean | 使建造的单位留在运输者中，而不是造完直接从载具中出来。 | transportUnitsKeepBuiltUnits: true |
| `transportUnitsCanUnloadUnits:` | 载具可以卸载单位 | LogicBoolean | 载具卸载单位需要满足条件，默认为“ if not self.isOverLiquid() and not self.isMoving()”(不在液体上且没有移动) | transportUnitsCanUnloadUnits: false |
| `transportUnitsAddUnloadOption:` | 载具显示卸载按钮 | LogicBoolean | 是否显示卸载按钮 | transportUnitsAddUnloadOption: false |
| `transportUnitsUnloadDelayBetweenEachUnit:` | 载具卸载时间间隔 | float | 卸载单位之间的延迟时间。 | transportUnitsUnloadDelayBetweenEachUnit: 12 |
| `transportUnitsKillOnDeath:` | 载具内单位和载具一同死亡 | LogicBoolean | 默认为true。如果载具死亡，则其中单位也死亡。 | transportUnitsKillOnDeath: if self.isOverLiquid() |
| `transportUnitsHealBy:` | 载具治疗内部单位速度 | float | 填数值，以帧为单位。自动治疗载具内部单位。 | transportUnitsHealBy: 0.1 |
| `transportUnitsBlockOtherTransports:` | 载具禁止装载其它载具 | bool | 默认值为true，如果为false，则此载具可以装载其它载具。比如步兵装物资，载具装步兵，运输船装载具。 | transportUnitsBlockOtherTransports: false |
| `whileNeutralTransportAnyTeam:` | 中立时可装载任意所属单位 | bool | 如果是中立的，则这个部队可以装载任何队伍的部队。可用于占领中立单位，比如坦克需要驾驶员，步兵建筑平民建筑。 | whileNeutralTransportAnyTeam: true |
| `whileNeutralConvertToTransportedTeam:` | 中立时转换为载员队伍 | bool | 中立时将其转换为载员队伍。与whileNeutralTransportAnyTeam一起使用，用于占领中立单位。 | whileNeutralConvertToTransportedTeam: true |
| `convertToNeutralIfNotTransporting:` | 卸载所有单位时恢复为中立 | bool | 卸载单位时将其恢复为中立队伍。与whileNeutralTransportAnyTeam一起使用。 | convertToNeutralIfNotTransporting: true |
| `transportUnitsOnTeamChangeKeepCurrentTeam:` | 转换所属时保留内部单位所属 | bool | 如果为true，则单位转换阵营时仍然将运输的单位保留在其原始队伍中。 | transportUnitsOnTeamChangeKeepCurrentTeam: true |
| `transportUnitsEachUnitAlwaysUsesSingleSlot` | 载员只占用一个槽位 | bool | 所有载员无论体积只占用一个运输槽。但体积大于载员数时仍然不能进入。 | transportUnitsEachUnitAlwaysUsesSingleSlot:true |
| `transportUnitsKeepWaypoints` | 载员保持路径点 | bool | 目前无效 | transportUnitsKeepWaypoints:true |
| `resourceRate:` | 回收速率 | float | 回收速度。每帧回收血量。与canReclaimResources一起使用。允许其他队伍回收该单位。通常与中立队伍配合使用。使用价格来设置获取哪些资源。 | resourceRate:1 |
| `similarResourcesHaveTag:` | 像用于此标签的单位 | string(s) | 有这些标签时，资源采集单位将视为同一种资源 | similarResourcesHaveTag: goldResource |
| `resourceMaxConcurrentReclaimingThis:` | 可同时被此数目单位回收 | int | 默认为无限制。限制有多少单位可以同时回收此资源。 | resourceMaxConcurrentReclaimingThis: 3 |
| `reclaimPrice:` | 回收价格 | int | 自定义资源，类似价格。对于自定义资源很有用。 | reclaimPrice: gold=1000 |
| `canReclaimResources:` | 可以回收资源 | bool | 如果为true，则此单位可以收集资源，这对于resourceRate很有用。 | canReclaimResources: true |
| `canReclaimResourcesNextSearchRange:` | 搜寻资源范围 | int | 当一处资源采集完后，搜寻更多资源的范围。 | canReclaimResourcesNextSearchRange: 100 |
| `canReclaimResourcesOnlyWithTags:` | 仅允许回收特定标签资源 | string(s) | 仅允许回收有此标签的单位。 | canReclaimResourcesOnlyWithTags: foodResource, goldResource |
| `canRepairBuildings:` | 可以修建筑 | bool | 如果为true，该单位可以修复建筑。 （isBuilder：true是必需的） | canRepairBuildings: true |
| `canRepairUnits:` | 可以修单位 | bool | 如果为true，此单位可以修复单位。 （isBuilder：true是必需的） | canRepairUnits: true |
| `autoRepair:` | 可以自动修 | bool | 自动维修附近单位，范围为nanoRange。 （isBuilder：true是必需的） | autoRepair: true |
| `canReclaimUnitsOnlyWithTags` | 仅允许回收特定标签单位 | tags | 仅允许此单位回收具有特定标签单位。 | canReclaimUnitsOnlyWithTags:shibaInu |
| `canRepairUnitsOnlyWithTags` | 仅允许维修特定标签单位 | tags | 仅允许此单位维修具有特定标签单位。 | canRepairUnitsOnlyWithTags:cat |
| `nanoRange:` | 维修或建造范围 | int | 默认值为85。定义单位的构建/修复/回收范围。 | nanoRange: 110 |
| `nanoRepairSpeed:` | 维修速度 | float | 默认值为0.2。定义单位修复速度。 | nanoRepairSpeed: 0.01 |
| `nanoBuildSpeed:` | 建造速度 | float | 默认值为1。定义单位建造速度。 （可能与目标的buildSpeed相乘） | nanoBuildSpeed: 0.9 |
| `nanoRangeForRepairIsMelee:` | 维修范围按近战逻辑 | bool | 定义此单位维修时是否为近战算法，默认计算是从自身中心到目标中心，如果单位过大运动又受到阻碍，则虽然看起来很近，然而实际太远无法建造。<br>近战类算法则是算上其半径，由中心计算改为从边缘计算。 | nanoRangeForRepairIsMelee: true |
| `nanoRangeForReclaimIsMelee:` | 回收范围按近战逻辑 | bool | 与上条类似，本条定义其回收范围是否为近战算法。 | nanoRangeForReclaimIsMelee: true |
| `nanoRangeForRepair:` | 维修距离 | int | 此单位维修距离。 | nanoRangeForRepair: 60 |
| `nanoRangeForReclaim:` | 回收距离 | int | 此单位回收距离。 | nanoRangeForReclaim: 60 |
| `nanoFactorySpeed:` | 工厂速度乘数 | float | 默认值为1。如果此单位是工厂，则乘以创建单位的buildSpeed值。用于加速或者减速建造。 | nanoFactorySpeed: 1.2 |
| `extraBuildRangeWhenBuildingThis:` | 额外建造距离 | int | 此单位额外的建造距离，可以使建造者在更远的地方建造它，多用于水上建筑。 | extraBuildRangeWhenBuildingThis: 90 |
| `builtFrom_#_name:` | 从此单位建造 | string(s) | 除非你向原版工厂添加单位，否则不建议使用。将该单位添加到目标建筑物中。 | builtFrom_1_name: landFactory, airFactory |
| `builtFrom_#_pos:` | 从此单位建造排序 | float | 在列表中的排序，越小越靠前。 | builtFrom_1_pos: 0.1 |
| `builtFrom_#_forceNano:` | 从此单位像建筑一样建造 | bool | 如果为true，则像构建建筑一样造此单位。 （即使是一个单位） | builtFrom_1_forceNano: true |
| `builtFrom_#_isLocked:` | 从此单位建造条件 | LogicBoolean | 如果为true，则无法在目标中构建此单位。 （逻辑布尔值，设置建造条件） | builtFrom_1_isLocked: if self.hp(lessThan=100) |
| `builtFrom_#_isLockedMessage:` | 从此单位建造锁定信息 | LocaleString | 无法建造时显示的信息。 | builtFrom_1_isLockedMessage: -Needs more population |
| `exit_x:` | 离开x轴 | float | 从载具卸载或者工厂生产完成时，单位出现的位置，默认为0 | exit_x: 0 |
| `exit_y:` | 离开y轴 | float | 从载具卸载或者工厂生产完成时，单位出现的位置，默认为5，正数向下。 | exit_x: 5 |
| `exit_dirOffset:` | 离开旋转角度 | float | 单位默认为180(朝下)，建筑物默认为0(朝右)。定义已创建或卸载单位的退出方向。 | exit_dirOffset: 140 |
| `exit_heightOffset:` | 离开高度 | float | 默认值为0。定义创建或卸载的单位出现的高度。 | exit_heightOffset: 16 |
| `exit_moveAwayAmount:` | 离开距离 | float | 默认值为70。定义创建或卸载的单位与该单位的距离。 | exit_moveAwayAmount: 10 |
| `exitHeightIgnoreParent` | 离开高度忽略父单位 | bool | 离开时的高度不考虑父高度;用于与父单位一起建造时分离附件 | exitHeightIgnoreParent:true |
| `dieOnConstruct:` | 构建时死亡 | bool | 如果为true，则创建建筑时删除自身。（目标建筑物/单位需要selfBuildRate以自动建造完成） | dieOnConstruct: true |
| `dieOnZeroEnergy:` | 无能量时死亡 | bool | 如果能量值为零，该单位死亡。 | dieOnZeroEnergy: true |
| `numBitsOnDeath:` | 死亡产生碎片 | int | 定义该单位死亡时散落的碎片的数量。 | numBitsOnDeath: 20 |
| `nukeOnDeath:` | 死亡核爆 | bool | 不推荐使用。建议使用死亡武器代替，其拥有更丰富的设定选项。如果为true，单位死亡时会生成一个内置的核弹爆炸效果。 | nukeOnDeath: true |
| `nukeOnDeathRange:` | 死亡核爆范围 | float | 不推荐使用。定义使用nukeOnDeath时的核弹效果范围。 | nukeOnDeathRange: 140 |
| `nukeOnDeathDamage:` | 死亡核爆伤害 | float | 不推荐使用。定义使用nukeOnDeath时的核武器效果区域伤害。 | nukeOnDeathDamage: 2000 |
| `nukeOnDeathDisableWhenNoNuke:` | 死亡核爆条件 | bool | 不推荐使用。默认为false。如果为true，则禁用核武器时，该单位死亡时不会产生核爆炸。 | nukeOnDeathDisableWhenNoNuke: true |
| `fireTurretXAtSelfOnDeath:` | 死亡武器 | turret ref | 死亡武器。单位死后，使用指定炮塔攻击自身所在位置。 | fireTurretXAtSelfOnDeath: turret_1 |
| `explodeOnDeath:` | 死亡爆炸 | bool | 默认为true。如果为false，则禁用单位死亡时的内置爆炸效果。 | explodeOnDeath: false |
| `explodeOnDeathGroundCollision:` | 死亡撞击地面爆炸 | boolean | 默认为true。如果为false，则禁用接触地面时内置爆炸效果。 | explodeOnDeathGroundCollision: false |
| `effectOnDeath:` | 死亡效果 | effect(s) ref | 单位死亡时产生内置或自定义效果。 | effectOnDeath: shockwave, CUSTOM:pieces*3, CUSTOM:deathSound |
| `effectOnDeathGroundCollision:` | 死亡撞击地面效果 | effect(s) ref | 类似于effectOnDeath，但当单位接触地面时。对飞行单位有用。 | effectOnDeathGroundCollision: CUSTOM:bigExplosion |
| `unitsSpawnedOnDeath:` | 死亡产生单位 | string(s) | 死亡时产生这些单位。逗号分隔的单位标识符。 | unitsSpawnedOnDeath: tank*5, hoverTank |
| `unitsSpawnedOnDeath_setToTeamOfLastAttacker:` | 死亡产生单位所属 | bool | 如果为true，死亡时产生的单位将更改归属为最后一个攻击者的队伍。 | unitsSpawnedOnDeath_setToTeamOfLastAttacker: true |
| `hideScorchMark:` | 死亡痕迹 | bool | 如果为true，则禁止单位死亡时留下焦痕。 | hideScorchMark: true |
| `soundOnDeath:` | 死亡音效 | string(s) | 为该单位设置自定义死亡声音。 | soundOnDeath: tankExplosion1.ogg, tankExplosion2.ogg |
| `explodeTypeOnDeath:` | 死亡时爆炸类型 | preset effects | options: verysmall, small, normal, large, largeUnit, building, buildingNoShockwaveOrSmoke, verylargeBuilding<br>添加内置死亡效果关键字，选项：非常小，很小，正常，大，大单位，建筑物，没有冲击波和烟雾的建筑物，非常大建筑 | explodeTypeOnDeath:small |
| `effectOnDeathIfUnbuilt:` | 没建造完成时死亡效果 | effect(s) ref | 如果这个单位没建造完成就被毁了，则播放此效果 | effectOnDeathIfUnbuilt: CUSTOM:implode |
| `disableDeathOnZeroHp` | 禁用零血死亡 | bool | 如果为true，允许单位在0血量的情况下仍然存活，单位不会自然死亡。对自定义“死亡”动作很有用 | disableDeathOnZeroHp:true |
| `autoTriggerCooldownTime:` | 自动触发间隔 | time (seconds) | 设置自动触发动作间隔。默认为1s。警告：对于许多设备，将此值设置得太低可能会影响性能，具体取决于操作效果。 | autoTriggerCooldownTime:0.1s |
| `autoTriggerCooldownTime_allowDangerousHighCPU` | 允许超高频触发 | bool | 自动触发冷却时间，允许高CPU占用，也就是可以使用非常高频的触发，但不建议这么做。 | autoTriggerCooldownTime_allowDangerousHighCPU:true |
| `autoTriggerCheckRate` | 自动触发检查率 | enum | 选项:everyFrame(默认)，every4Frames, every8Frames。<br>注意:所有触发器无论检查率都是在第一次创建和自动触发冷却之后检查的。<br>注:使用模板添加[core]autoTriggerCheckRate:every8Frames到所有单位。可以使使用了复杂autoTriggers的mod有巨大的性能提升。 | autoTriggerCheckRate:everyFrame |
| `action_#_convertTo:` | action_#_convertTo: | string | 在1.13版中已弃用，请改用[action_x]节 | action_1_convertTo: customTank_2 |
| `action_#_pos:` | action_#_pos: | float | 订单操作出现在用户界面中 | action_1_pos: 0.1 |
| `action_#_price:` | action_#_price: | int | 您对该单位采取的行动的价格。 （您所有的子操作都将链接到您使用的＃号） | action_1_price: 1000 |
| `action_#_text:` | action_#_text: | string | 选择单位动作时的显示文本，用于说明其目的。 | action_1_text: Upgrade to Custom Tank 2 |
| `action_#_description:` | action_#_description: | string | 动作说明。 | action_1_description: -Converts the tank |
| `action_#_addEnergy:` | action_#_addEnergy: | float | 为单位增加能量。除非设置了energyMax，否则不起作用 | action_1_addEnergy: 10 |
| `action_#_whenBuilding_cannotMove:` | action_#_whenBuilding_cannotMove: | bool | 在执行操作时停止单位移动。对于部署类似动作很有用。 | action_1_whenBuilding_cannotMove: true |
| `canBuild_#_name/pos/isLocked:` | canBuild_#_name/pos/isLocked: | string | 请改用canBuild部分。 | canBuild_1_name: tank |

### 建造 [canBuild_NAME]

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `name:` | 名字 | string(s) | 该单位可以创建的单位名列表。可以是建筑物或单位。 | name: tank, hoverTank, heavyTank |
| `pos:` | 排序 | float | 此单位在用户界面中排序，越小越靠上。 | pos: 0.1 |
| `tech:` | 科技 | int | 没啥用。科技等级。通常只会影响此单位界面中的颜色。默认为1，只能填1、2、3。 | tech: 2 |
| `forceNano:` | 建造方式 | bool | 如果为true，则将目标当作是建筑物建造。 （即使是一个单位） | forceNano: true |
| `isVisible:` | 可见条件 | LogicBoolean | 如果满足条件，则从界面中显示此单位。比如用于科技树。 | isVisible: if not self.energy(greaterThan=100) |
| `isLocked:` | 锁定 | LogicBoolean | 如果满足条件，则从界面中锁定此单位。比如用于科技树，或是限造单位。 | isLocked: if self.hp(lessThan=100) |
| `isLockedMessage:` | 锁定原因描述 | string | 告知玩家单位为何被锁定。 | isLockedMessage: -Needs 2 Barracks |
| `isLockedMessage_{LANG}:` | 锁定文本多语言 | string | 设置锁定文本在不同语言下显示的内容。语言代码点击此处。 | isLockedMessage_es: -Necesita 2 Cuarteles |
| `isLockedAlt:` | 更多锁定原因 | LogicBoolean | 另一个被锁定原因。只是允许显示不同的消息。 | isLockedAlt: if self.energy(greaterThan=90) |
| `isLockedAltMessage:` | 锁定原因描述 | string | 另一个被锁定原因描述。 | isLockedAltMessage: -Needs less energy |
| `isLockedAlt2:` | 更多锁定原因2 | LogicBoolean | 更多的锁定原因… | isLockedAlt2: if self.isMoving() |
| `isLockedAlt2Message:` | 锁定文本2描述 | string | 更多的锁定描述… | isLockedAlt2Message: -Needs to be quiet |
| `addResources:` | 增加资源 | price(s) | 在放置建筑物或生产单位时，将这些资源添加到自身中。 | addResources: ammo=5, setFlag=1 |
| `price:` | 价格 | price(s) | 覆盖单位/建筑物的价格。 默认为单位内置的价格。<br>用处如建造一个建筑时候附送一个单位。此代码可用设定为两者价钱之和,矿场600,送矿车1400,而建造时花2000,送1400,卖600,可避免玩家刷钱。 | price: credits=1000, ammo=5 |
| `isGuiBlinking:` | 界面闪烁 | LogicBoolean | 如果为true，则在UI中生成闪烁效果。 | isGuiBlinking: true |

### 图像 [graphics]

> 炮塔（也可以在每个炮塔上设置图像）

> 阴影

> 效果和动画

> LUKE不推荐使用的代码（可以使用，但是有更好的方法）

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `image:` | 主体图像 | file (image) | 填图片名称，格式为png。 | image:base.png |
| `image_back:` | 背景图像 | file (image) | 可选的在单位后面绘制图像，不随单位转动。可用于工厂底图，单位角标等。 | image_back:back.png |
| `image_back_always_use_full_image` | 图像背景总是使用完整的图像 | bool | 默认会裁剪或拉伸或平铺到和主体图像一致. | image_back_always_use_full_image:true |
| `image_wreak:` | 死亡图像 | file (image) | 可选的单位死亡时使用的图像。 | image_wreak:wreak.png |
| `image_shield` | 护盾图像 | file (image) | 自定义护盾所使用的图像。 | image_shield:shibe.png |
| `image_offsetX:` | 图像X轴偏移 | int | 图像在X轴偏移，用于不对称图像，比如你的单位有个吊臂，这样中心不在正中间。 | image_offsetX:10 |
| `image_offsetY:` | 图像Y轴偏移 | int | 图像在Y轴偏移,用于比较高的单位。 | image_offsetY:-20 |
| `isVisible` | 可见 | logic | 默认为true,如果为false将隐藏单位。 | isVisible: if self.hasFlag(id=1) |
| `isVisibleToEnemies` | 对敌人可见 | logic | 与showOnMinimapToEnemies,canOnlyBeAttackedByUnitsWithTags一起使用时，可以创建隐形系统。 | isVisibleToEnemies:if not self.isAttacking() |
| `teamColorsUseHue:` | 阵营色色相 | bool | luke不建议使用。单位上的绿色像素转换为团队颜色。 若为true整个单位都带有团队色彩。 默认为false，挺难看的。 | teamColorsUseHue:true |
| `teamColoringMode` | 阵营色模式 | string | 设置单位着色逻辑，默认是纯绿。有四个值disabled,hueShift,hueAdd,pureGreen。(禁用，色相偏移，色相添加，纯绿) | teamColoringMode:hueAdd |
| `scaleImagesTo:` | 缩放图像到 | float | 单位像素。调整图像大小以使其适合像素值。同时影响腿部和阴影图像。 | scaleImagesTo:15 |
| `imageScale:` | 图像缩放比例 | float | 调整图像大小。默认值为1。也可以影响腿部和阴影图像。 | imageScale:0.9 |
| `drawLayer:` | 绘制图层 | string | 陆上单位通常默认为ground或ground2。运输船为ground2。wreaks, underwater, bottom, ground, ground2, experimentals, air, top | drawLayer:ground |
| `whenBeingBuiltMakeTransparentTill` | 建造时透明度 | float | 设为0则一开始便完全不透明，设为1则直到建造完成时才不透明。 | whenBeingBuiltMakeTransparentTill:0.5 |
| `icon_zoomed_out` | 缩放图标 | file (image) | 缩放时显示的图标 | icon_zoomed_out:tank_zoomed.png |
| `icon_zoomed_out_neverShow` | 缩放图标永不显示 | bool | 缩放图标永不显示。 | icon_zoomed_out_neverShow:false |
| `icon_build` | 建造图标 | file (image) | 填文件名,指定图像作为单位在列表中显示的图像. | icon_build:icon_shiba.pmg |
| `image_turret:` | 炮塔图像 | file (image) | 所有炮塔的默认图像，也可以为每个炮塔设置专用图像。 | image_turret:tank_turret.png |
| `turretImageScale` | 炮塔图像缩放 | float | 按比例缩放炮塔图像 | turretImageScale:2 |
| `teamColorsOnTurret` | 炮塔使用队伍色 | bool | 默认为false。在转塔上也应用团队颜色。 | teamColorsOnTurret:true |
| `scaleTurretImagesTo:` | 炮塔图像缩放 | float | 单位像素。缩放炮塔图像至指定像素，只用填宽度 | scaleTurretImagesTo:12 |
| `lock_body_rotation_with_main_turret:` | 锁定主体旋转随主炮塔 | bool | 锁定主体图像旋转追随主炮塔 | lock_body_rotation_with_main_turret:true |
| `lock_leg_rotation_with_main_turret` | 锁定腿脚旋转随主炮塔 | bool | 锁定腿脚图像旋转追随主炮塔 | lock_leg_rotation_with_main_turret:true |
| `image_shadow:` | 阴影图像 | file (image) | 填NONE或AUTO,或图像文件。 | image_shadow:AUTO |
| `shadowOffsetX:` | 阴影图像偏移X轴 | float | 阴影x轴偏移值，正数往右 | shadowOffsetX:1 |
| `shadowOffsetY:` | 阴影图像偏移Y轴 | float | 阴影y轴偏移值，正数往下 | shadowOffsetY:2 |
| `image_shadow_frames` | 阴影图像指定 | bool | true时阴影不随单位移动而改变方向。 | image_shadow_frames:true |
| `lock_shadow_rotation_with_main_turret:` | 阴影锁定为主炮塔方向 | bool | 将身体图像阴影锁定到主炮塔的方向 | lock_shadow_rotation_with_main_turret:true |
| `total_frames` | 图像帧数 | int | 默认值为1。将图像分割为指定分数，用于动画。第一帧编号为0 | total_frames:15 |
| `default_frame` | 默认帧 | int | 指定默认显示为第几帧,默认为0即第一帧 | default_frame:1 |
| `frame_width:` | 图像宽度 | int | 设置单帧宽度，自动计算并覆盖总帧数。 | frame_width:35 |
| `frame_height:` | 图像高度 | int | 默认为图像高度 | frame_height:35 |
| `splastEffect:` | 水波效果 | bool | 在水上时创建水波效果。默认为false | splastEffect:true |
| `dustEffect:` | 灰尘效果 | bool | 在地面上产生灰尘效果。默认为false | dustEffect:true |
| `splastEffectReverse:` | 逆向水波效果 | bool | 填true时，在倒车时也能产生效果 | splastEffectReverse:true |
| `dustEffectReverse:` | 逆向灰尘效果 | bool | 填true时，在倒车时也能产生效果 | dustEffectReverse:true |
| `movementEffect` | 运动效果 | effect | 自定义运动效果，可以是内置的或者自定义的。 | movementEffect:smoke, CUSTOM:fastDust*2, CUSTOM:pop*5 |
| `movementEffectReverse` | 逆向运动效果 | effect | 自定义倒车效果。 | movementEffectReverse:smoke |
| `movementEffectRate` | 运动效果频率 | float | 自定义效果产生频率，每隔多少帧一次。 | movementEffectRate:8 |
| `movementEffectReverseFlipEffects` | 逆向时反转运动效果 | bool | 倒车时反转效果 | movementEffectReverseFlipEffects:true |
| `repairEffect` | 维修效果 | effect | 自定义维修效果，可以是任何东西。替换构建时的默认效果 | repairEffect:smoke |
| `repairEffectAtTarget` | 维修目标效果 | effect | 维修目标上产生的效果。 | repairEffectAtTarget:smoke |
| `repairEffectRate` | 维修效果频率 | float | 维修效果每隔多少帧产生一次。 | repairEffectRate:8 |
| `reclaimEffect` | 回收效果 | effect | 自定义回收效果，可以是任何东西。替换回收时的默认效果 | reclaimEffect:smoke |
| `reclaimEffectAtTarget` | 回收目标效果 | effect | 回收目标上产生的效果。 | reclaimEffectAtTarget:smoke |
| `reclaimEffectRate` | 回收效果频率 | float | 回收效果每隔多少帧产生一次。 | reclaimEffectRate:8 |
| `rotate_with_direction:` | 随角度旋转 | bool | 默认为true。设置为false时将单位图像锁定为0度。通常与animation_direction_ *一起用作多向视图。 | rotate_with_direction:false |
| `animation_direction_units:` | 多向动画度数 | float | 每隔多少度切换一次素材,比如填45代表8个方向，90个代表4个方向的动画。与rotate_with_direction一起使用。 | animation_direction_units:45 |
| `animation_direction_strideX:` | 多向动画x向 | int | 动画帧取值在X方向改变时偏移。一般填0 | animation_direction_strideX:0 |
| `animation_direction_strideY:` | 多向动画y向 | int | 动画帧在方向改变Y轴偏移偏移。与frame_height一起使用。一般填1 | animation_direction_strideY:1 |
| `animation_direction_starting:` | 多向动画朝向 | float | 第一帧的方向，取决于你的素材。你要考虑转向后避免正负数交替现象，否则会导致素材朝向异常。 | animation_direction_starting:90 |
| `disableLowHpFire` | 禁用低生命冒火 | bool | 禁用低生命值时冒火的视觉效果 | disableLowHpFire:true |
| `disableLowHpSmoke` | 禁用低生命冒烟 | bool | 禁用低生命值时冒烟的视觉效果 | disableLowHpSmoke:true |
| `showTransportBar` | 显示运输条 | bool | 填true时显示运输条,false禁用。默认为true. | showTransportBar:false |
| `showHealthBar` | 显示生命条 | bool | 填true时显示生命条,false禁用。默认为true. | showHealthBar:false |
| `showEnergyBar` | 显示能量条 | bool | 填true时显示能量条,false禁用。默认为true. | showEnergyBar:false |
| `showShieldBar` | 显示护盾条 | bool | 填true时显示护盾条,false禁用。默认为true. | showShieldBar:false |
| `showQueueBar` | 显示队列条 | bool | 填true时显示操作、生成的队列条,false禁用。默认为true. | showQueueBar:false |
| `animation_TYPE_start:` | 动画_类型_开始 | int | 已弃用，请改用[animation]部分 | animation_moving_start: 0 |
| `animation_TYPE_end:` | 动画_类型_结束: | int | 结束帧，必须更大然后开始 | animation_moving_end: 3 |
| `animation_TYPE_scale_start:` | 动画_类型_缩放开始: | float | 比例单位图像。默认值为1。适用于生物单位或呼吸效果。 | animation_idle_scale_start:0.8 |
| `animation_TYPE_scale_end:` | 动画_类型_缩放结束: | float | 比例单位图像。默认值为1。适用于生物单位或呼吸效果。 | animation_idle_scale_end:1.2 |
| `animation_TYPE_speed:` | 动画_类型_速度: | float | 动画每一帧的延迟。较大的值会导致动画变慢 | animation_idle_speed:1 |
| `animation_TYPE_pingPong:` | 动画_类型_膨胀: | bool | 重复播放之前，请反向播放动画。与scale_start / scale_end一起使用 | animation_idle_pingPong:true |

### 攻击 [attack]

> luke不推荐使用的键-可以使用，但最好在每个炮塔上进行单独设置

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `maxAttackRange:` | 攻击距离 | float | 最大攻击距离。（会乘以globalScale，但不建议使用globalScale） | maxAttackRange:999 |
| `canAttack:` | 可以攻击 | bool | 如果设置为false，则不能攻击任何单位。其他canAttack选项将无效。 | canAttack:true |
| `canAttackFlyingUnits:` | 可攻击空中单位 | LogicBoolean | 可以攻击空中单位，下面的攻击条件代码可于任意炮塔单独设置。 | canAttackFlyingUnits:true |
| `canAttackLandUnits:` | 可攻击表面单位 | LogicBoolean | 可以攻击表面单位（包括陆地和水面） | canAttackLandUnits:true |
| `canAttackUnderwaterUnits:` | 可攻击水下单位 | LogicBoolean | 可以攻击水下单位 | canAttackUnderwaterUnits:true |
| `canAttackNotTouchingWaterUnits:` | 可以攻击非接触水单位 | LogicBoolean | 可以攻击非接触水单位，默认为true。如果是false，则只能攻击与水接触的单位，不能攻击岸上。用于鱼雷逻辑。也可以根据炮塔需要设置。 | canAttackNotTouchingWaterUnits:true |
| `canOnlyAttackUnitsWithTags` | 只攻击带特定标签单位 | tags | 只能攻击带特定标签的单位 | canOnlyAttackUnitsWithTags:sp_spy |
| `canOnlyAttackUnitsWithoutTags` | 不攻击带特定标签单位 | tags | 不能攻击带特定标签的单位 | canOnlyAttackUnitsWithoutTags:sp_tm |
| `setMainTurretAs` | 设置主炮塔 | turret ref | 设置主炮塔，有些代码要锁定主炮塔，对其有用。 | setMainTurretAs:1 |
| `turretMultiTargeting` | 每个炮塔向不同目标射击 | bool | 允许每个炮塔同时向不同的目标射击。如果使用[turretlimitingAngle(限制角度)非常有用 | turretMultiTargeting:true |
| `isMelee:` | 近战 | bool | 近战单位。与低攻击范围配合使用（例如maxAttackRange：9）可使自身和目标半径添加到范围内，并影响AI。 | isMelee:true |
| `meleeEngangementDistance` | 近战索敌距离 | int | 使部队游猎，自动移动以攻击附近的敌方部队。近战默认为250，非近战默认为0（即使非近战也可以使用。） | meleeEngangementDistance:255 |
| `turretRotateWithBody` | 炮塔随主体旋转 | bool | 炮塔随主体旋转。默认true | turretRotateWithBody:true |
| `attackMovement:` | 攻击移动类型 | string | 移动攻击类型。填normal/bomber。能量耗尽时，轰炸机攻击运动将后退。可填moveaway，strafing但无效。 | attackMovement:normal<br>attackMovement:bomber |
| `dieOnAttack:` | 自杀攻击 | bool | 攻击时自毁。 | dieOnAttack:true |
| `removeOnAttack` | 移除攻击 | bool | 攻击时移除自身. | removeOnAttack:true |
| `isFixedFiring:` | 固定射击 | bool | 必须将身体对准目标射击。通常会使得部队需要停下来才能瞄准和射击。比如火炮。 | isFixedFiring:true |
| `aimOffsetSpread:` | 瞄准偏移 | bool | 将每次攻击时的偏移量乘以目标半径。默认为0.6。设为0则不偏移，对范围武器影响较大。 | aimOffsetSpread:0 |
| `stopTargetingAfterFiring` | 自动停火 | bool | 单位射击后停止瞄准。很少使用或需要。如用于你不希望胡乱攻击浪费弹药的单位。 | stopTargetingAfterFiring:true |
| `disablePassiveTargeting:` | 不能主动攻击 | bool | 单位只攻击手动选择的目标。很少使用或需要。如用于自爆卡车守家，如果自动攻击敌人就太蠢了。 | disablePassiveTargetingg:true |
| `showRangeUIGuide` | 显示范围UI | bool | 显示攻击范围的白圈。默认true. | showRangeUIGuide:false |
| `shootDelayMultiplier` | 开火间隔乘数 | float | 默认为1。可以在setUnitStats动态改变 | shootDelayMultiplier:1 |
| `shootDamageMultiplier` | 开火伤害乘数 | float | 默认为1。可以在setUnitStats动态改变 | shootDamageMultiplier:1 |
| `turretSize:` | 炮塔大小 | float | 设置所有炮塔大小。填数值，按像素计算，不决定素材大小，而是以此为半径的开火位置。 | turretSize:10 |
| `turretTurnSpeed:` | 炮塔转速 | float | 炮塔转速，单位是每帧旋转角度。 | turretTurnSpeed:1 |
| `shootDelay:` | 攻击间隔 | float | 开火间隔，也可以在每个转塔上使用延迟 | shootDelay:233 |

### 炮塔 [turret_NAME]

> 计时

> 射击时

> 定位控制

> 图形和效果

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `x:` | x: | float | 坐标X | x:10 |
| `y:` | y: | float | 坐标Y | y:10 |
| `copyFrom:` | 复制数据自 | turret ref | 复制指定炮塔的所有值，作为该炮塔的默认值。新写代码重复时则覆盖掉它。 | copyFrom: 1 |
| `projectile` | 抛射体 | projectile ref | 使用此抛射体。默认为第一个抛射体。 | projectile:torpedo |
| `altProjectile` | 关联抛射体 | projectile ref | 当altProjectileCondition为true时，从此炮塔发射的抛射体。 | altProjectile:lowEnergy |
| `altProjectileCondition` | 关联抛射体条件 | LogicBoolean | 用于altProjectile | altProjectileCondition:if not self.energy(full=true) |
| `barrelX` | 炮弹x | float | 默认值为0。控制抛射体生成的X轴位置。 | barrelX:0 |
| `barrelY` | 炮弹y | float | 默认为大0。注意：size和barrelY含义相同 | barrelY:10 |
| `barrelHeight` | 炮弹高度 | float | 高度（用于3d）。影响抛射体产生的高度。 | barrelHeight:10 |
| `size:` | 炮塔大小 | float | 控制炮塔中心与弹丸产生点之间的距离。 | size: 5 |
| `turnSpeed` | 炮塔转速 | float | 炮塔最大转动速度。单位度每帧。 | turnSpeed:5 |
| `turnSpeedAcceleration` | 炮塔旋转加速度 | float | 炮塔加速度，默认设置为禁用，并使用全转速度。 | turnSpeedAcceleration:1 |
| `turnSpeedDeceleration` | 炮塔旋转减速度 | float | 默认为turnSpeedAcceleration。将此值设置为高于转弯加速度可能会允许更快地命中目标 | turnSpeedDeceleration:1 |
| `idleDir` | 闲时角度 | float | 闲置时角度。 | idleDir:90 |
| `idleDirReversing` | 闲时角度反转 | float | 允许闲置时角度反转。除非连接到另一个炮塔（否则连接的炮塔在反转时通常会旋转），否则默认为idleDir + 180。如重坦逆行时炮塔转向。 | idleDirReversing:1 |
| `shouldResetTurret:` | 空闲自动归位 | bool | 默认为true。 填false时禁止炮塔自动归位。 | shouldResetTurret:false |
| `idleSweepAngle` | 空闲扫描角度 | int | 炮塔闲时扫描角度。这一系列用于设置炮塔闲置时候转圈警戒动作。 | idleSweepAngle:45 |
| `idleSweepDelay` | 空闲扫描延迟 | float | 炮塔闲时扫描间隔，多久动一次。 | idleSweepDelay:120 |
| `idleSweepSpeed` | 空闲扫描速度 | float | 炮塔闲时扫描转向的速度。 | idleSweepSpeed:0.2 |
| `idleSweepCondition` | 空闲扫描条件 | logic boolean | 炮塔闲时扫描的条件，比如单位移动但没攻击时炮塔确实是闲置的，但这时可能不该旋转。 | idleSweepCondition:if not self.isMoving() |
| `idleSweepAddRandomDelay` | 空闲扫描随机延迟 | float | 炮塔闲时扫描的随机延迟 | idleSweepAddRandomDelay:40 |
| `idleSweepAddRandomAngle` | 空闲扫描随机角度 | int | 炮塔闲时扫描的随机角度 | idleSweepAddRandomAngle:10 |
| `attachedTo:` | 链接到 | turret ref | 要连接的另一个炮塔的ID，将相对于它定位，并随其旋转。 | attachedTo:1 |
| `slave:` | 隶属 | bool | 锁定此转塔的方向，并为附加的转塔发射冷却时间。常用于多炮管单位。 | slave:true |
| `isMainNanoTurret:` | 是主构建炮塔 | bool | 默认为false。用于创建建筑物的炮塔。只能在一个炮塔上为true，并且canShoot设置为false。 | isMainNanoTurret:true |
| `energyUsage:` | 能量需求 | float | 发射武器所需的能量。与resourceUsage相同：energy = X | energyUsage:1 |
| `resourceUsage` | 资源需求 | price | 可以使用资金/能源/生命/护盾/弹药等。如果不符合条件则停止攻击。credits/energy/hp/shield/ammo | resourceUsage: credits=5, energy=5, hp=100, shield=5, ammo=1 |
| `delay:` | 开火间隔 | float | 设置攻击间隔，覆盖全局炮塔间隔数据。 | delay:60 |
| `linkDelayWithTurret` | 链接间隔 | turret ref | 当另一炮塔开火时，该炮塔上的冷却延迟将被重置/删除 | linkDelayWithTurret:1 |
| `warmup:` | 预热 | float | 射击前延迟。需要准备多长时间才能攻击，可以制作出蓄力效果。 | warmup:10 |
| `warmupCallDownRate` | 预热下降速度 | float | 停止攻击后预热条下降速度 | warmupCallDownRate:0.6 |
| `warmupNoReset` | 预热不重置 | bool | 默认为false。射击后未重设真正的预热时。与warmupCallDownRate一起使用 | warmupNoReset:true |
| `warmupShootDelayTransfer` | 开火间隔过渡 | float | 默认值为0，这是一个乘数，用于通过预热值减少下一次开火延迟。与warmupNoReset一起使用时，可以使攻击速度越来越快。 | warmupShootDelayTransfer:17 |
| `onShoot_freezeBodyMovementFor` | 射击时冻结主体 | bool | 射击时禁止运动。 | onShoot_freezeBodyMovementFor:true |
| `barrelOffsetX_onOddShots:` | 奇数射击时炮弹偏移 | — | 默认0。在奇数射击时横向偏移，用于简化双管单位制作。 | — |
| `canShoot:` | 可以开火 | bool | 可以开火，默认为true | canShoot:true |
| `canAttackFlyingUnits:` | 可攻击空中单位 | LogicBoolean | 可以攻击空中单位，覆盖[attack]的设定。 | canAttackFlyingUnits:true |
| `canAttackLandUnits:` | 可攻击表面单位 | LogicBoolean | 可以攻击表面单位（包括陆地和水面） | canAttackLandUnits:true |
| `canAttackUnderwaterUnits:` | 可攻击水下单位 | LogicBoolean | 可以攻击水下单位 | canAttackUnderwaterUnits:true |
| `canAttackNotTouchingWaterUnits:` | 可以攻击非接触水单位 | LogicBoolean | 可以攻击非接触水单位，默认为true。如果是false，则只能攻击与水接触的单位，不能攻击岸上。用于鱼雷逻辑。也可以根据炮塔需要设置。 | canAttackNotTouchingWaterUnits:true |
| `canOnlyAttackUnitsWithTags` | 只攻击带特定标签单位 | tags | 只能攻击带特定标签的单位 | canOnlyAttackUnitsWithTags:sp_spy |
| `canOnlyAttackUnitsWithoutTags` | 不攻击带特定标签单位 | tags | 不能攻击带特定标签的单位 | canOnlyAttackUnitsWithoutTags:sp_tm |
| `canAttackCondition:` | 攻击条件 | LogicBoolean | 攻击需要满足条件。 | canAttackCondition: if not self.flying |
| `clearTurretTargetAfterFiring` | 射击后重置炮塔目标 | bool | 射击后重置炮塔目标。 | clearTurretTargetAfterFiring:true |
| `limitingRange:` | 限制范围 | float | 限制此炮塔的最远攻击范围。不要将此代码应用到所有炮塔，如果需要则设置maxAttackRange。 | limitingRange:150 |
| `limitingAngle` | 限制角度 | float | 与idleDir配合。炮塔只能以+/-此角度进行攻击。 | limitingAngle:60 |
| `limitingMinRange` | 最小距离 | float | 设置炮塔的最小攻击范围，不能攻击此范围内单位，也就是死角。 | limitingMinRange: 60 |
| `canAttackMaxAngle` | 可攻击最大角度 | float | 设置炮塔的最大射击角度。如果单位在可攻击角度外则不会开火。默认值为5，不要设置得更低。可以设置为181炮塔，即不需要转向就可发射炮弹。 | canAttackMaxAngle:90 |
| `interceptProjectiles_withTags` | 拦截抛射体需有标签 | string | 拦截具有此标签的抛射体，目前铁锈用于反核武器。 | interceptProjectiles_withTags: nuke |
| `interceptProjectiles_andTargetingGroundUnderDistance` | 拦截抛射体检索范围 | int | 守护的范围，只有当敌方攻击目标地点落在此圈子内时才考虑拦截。 | interceptProjectiles_andTargetingGroundUnderDistance: 500 |
| `interceptProjectiles_andUnderDistance` | 拦截抛射体攻击范围 | int | 默认值为2000，当抛射体到达这个距离时才开始发射拦截。 | interceptProjectiles_andUnderDistance: 1600 |
| `interceptProjectiles_andOverHeight` | 拦截抛射体高度 | int | 需要超过此高度才会拦截。默认值为0. | interceptProjectiles_andOverHeight:50 |
| `interceptProjectile_removeTargetLifeOnly` | 拦截抛射体移除目标存活时间 | bool | 默认值为false，当为false时射弹移除。true时使被击中的抛射体爆炸或分裂。用于设定命中抛射体时是否执行分裂逻辑。 | interceptProjectile_removeTargetLifeOnly:false |
| `laserDefenceEnergyUse:` | 激光防御能量需求 | float | 炮塔启用激光防御拦截敌方抛射体。还应在core中设置energyMax。 | laserDefenceEnergyUse:1 |
| `aimOffsetSpread:` | 瞄准偏移 | bool | 将每次攻击时的偏移量乘以目标半径。默认为0.6。设为0则不偏移，对范围武器影响较大。 | aimOffsetSpread:0 |
| `invisible:` | 隐藏炮塔图像 | LogicBoolean | 即不显示炮塔本身图像，但是攻击什么的还是可以。 | invisible:true |
| `image:` | 图像 | file (image) | 使用自定义图片。覆盖单位的主炮塔图像 | image:shibaingtooth.png |
| `image_applyTeamColors` | 图像应用队伍颜色 | bool | 炮塔图像使用队伍颜色。默认为false。 | image_applyTeamColors |
| `image_drawOffsetX` | 图像绘制偏移x | float | 炮塔图像在X轴偏移。 | image_drawOffsetX |
| `image_drawOffsetY` | 图像绘制偏移y | float | 炮塔图像在Y轴偏移。 | image_drawOffsetY |
| `chargeEffectImage:` | 充能效果图像 | file (image) | 预热时的充能效果。默认是由小变大。 | chargeEffectImage: |
| `warmupStartEffect` | 预热效果 | effects | 开火延迟时产生效果。 | warmupStartEffect |
| `shoot_sound:` | 开火音效 | string | 开火音效，填声音文件。有以下内置条目。attack、move、click、missile_fire、missile_hit、unit_explode、buiding_explode、<br>tank_firing、cannon_firing、gun_fire、lighting_burst、plasma_fire、plasma_fire2、firing3、firing4、large_gun_fire1、<br>large_gun_fire2、bug_die、bug_attack、interface_error、nuke_explode、nuke_launch、laser_deflect、laser_deflect2 | shoot_sound:move:0.5 |
| `shoot_sound_vol:` | 开火音效大小 | float | 播放声音大小。 | shoot_sound_vol: |
| `shoot_flame:` | 开火动画 | effects | 开火动画，内置参考表末尾。Luke推荐为：small, large, smoke, shockwave。可以自定义。 | shoot_flame: smoke<br>shoot_flame: CUSTOM:lightFade |
| `shoot_light` | 开火闪光 | color | 开火时闪光，16进制argb格式。#AARRGGBB,透明度，红，绿，蓝 | shoot_light:#afafaf |
| `idleSpin:` | 闲时转速 | float | 炮塔闲置时的旋转速度,单位度每帧。 | idleSpin:2 |
| `onShoot_playAnimation` | 开火播放动画 | animation ref | 开火后播放[Animation]中的自定义动画 | onShoot_playAnimation:animation_1 |
| `onShoot_freezeBodyMovementFor` | 开火冻结移动 | bool | 开火时冻结单位主体运动。 | onShoot_freezeBodyMovementFor |
| `onShoot_triggerActions` | 开火触发行为 | action refs | 每次这个炮塔开火时触发这些动作 | onShoot_triggerActions:foxsay |
| `unloadUpToXUnitsAndGiveAttackOrder` | 卸载单位并赋予攻击目标 | int | 在炮塔炮筒位置卸下X个单位，并让它们攻击炮塔指定的目标。 | unloadUpToXUnitsAndGiveAttackOrder:5 |
| `recoilOffset` | 后坐力大小 | float | 开火后向前或向后推动炮塔，以产生后坐力。填像素。 | recoilOffset:-10 |
| `recoilOutTime` | 后坐力速度 | float | 开火后到达偏移位置的时间 | recoilOutTime:2 |
| `recoilReturnTime` | 后坐力恢复 | float | 开火后回到默认位置所需时间。 | recoilReturnTime:15 |
| `showRangeUIGuide` | 显示范围UI | bool | 显示攻击范围的白圈。默认true. | showRangeUIGuide:false |
| `yAxisScaling` | Y轴缩放比例 | — | 多用于用于2.5D效果，也就是伪3D。 | yAxisScaling:0.5 |

### 抛射体 [projectile_NAME]

> 伤害

> 运动

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `life:` | 存在时间 | int | 开火后炮弹在没命中时的存活时间，单位为帧。60为1s。多少合适取决于速度与射程。 | life:120 |
| `deflectionPower:` | 激光拦截耗能 | float | 默认值为1。此抛射体被激光防御摧毁所需的能量。 -1为禁止拦截。（对特殊武器如火焰） | deflectionPower:-1 |
| `explodeOnEndOfLife` | 寿终爆炸 | bool | 默认为false。True则会在寿命终结时爆炸，并产生其命中时该有的效果。而不是直接消失。 | explodeOnEndOfLife:true |
| `autoTargetingOnDeadTarget:` | 自动切换目标 | bool | 如果目标死亡则自动切换单位。填true时如果有代码"targetGround:true"炮弹将会追踪距离它最近的单位。如果没有"targetGround"时将会在单位死亡后再改变目标。 | autoTargetingOnDeadTarget:true |
| `autoTargetingOnDeadTargetRange` | 自动切换目标检索范围 | int | 当旧目标死亡时选择新目标的范围 | autoTargetingOnDeadTargetRange:45 |
| `autoTargetingOnDeadTargetLead` | 自动切换目标预判 | float | 尝试新的目标时的预判 | autoTargetingOnDeadTargetLead:1 |
| `unloadUpToXUnitsFromSource` | 卸载单位至命中地 | int | 将指定个数单位卸载到抛射体爆炸位置。 | unloadUpToXUnitsFromSource:1 |
| `teleportSource` | 传送 | bool | 将单位移动到抛射体爆炸的位置，用于传送自身。 | teleportSource:true |
| `spawnUnit` | 产生单位 | unit types | 在弹丸爆炸位置产生这种单位 | spawnUnit:heavyTank,tank*5,hoverTank(offsetX=10) |
| `convertHitToSourceTeam` | 命中时更改所属 | bool | 将更改被命中的单位转换队伍为自身所属。 | convertHitToSourceTeam:true |
| `tags` | 标签 | tags | 用于抛射体拦截功能。 | tags:nuke |
| `flameWeapon:` | 火焰武器 | bool | 命中时产生小火焰（仅用于装饰） | flameWeapon:true |
| `spawnProjectilesOnEndOfLife` | 在寿命结束时刷抛射体 | projectile ref | 填抛射体名。在寿命(life)结束时刷抛射体。刷抛射体逻辑具体参数参考后面刷抛射体大项。这简化了过去许多需要多炮塔(如贯穿攻击)或是刷辅助单位才能实现的操作。 | spawnProjectilesOnEndOfLife:torpedo_split(offsetDir=90),torpedo_split(offsetDir=-90) |
| `spawnProjectilesOnExplode` | 在爆炸时刷抛射体 | projectile ref | 填抛射体名。只在爆炸时刷抛射体，如果耗光life则不会刷。 | spawnProjectilesOnExplode:shiba(offsetDir=60,recursionLimit=6) |
| `spawnProjectilesOnCreate` | 在创建时刷抛射体 | projectile ref | 填抛射体名。抛射体创建时刷抛射体。 | spawnProjectilesOnCreate:1.5,2,3,4,5 |
| `directDamage:` | 直接伤害 | int | 击中对目标单位造成伤害。不适用于targetGround:true。 | directDamage:999 |
| `areaDamage:` | 范围伤害 | int | 范围伤害值，此区域内敌方单位都将受到损伤，默认向边缘递减。 | areaDamage:99 |
| `areaRadius:` | 范围半径 | float | 范围伤害区域大小，此区域内敌方单位都将受到损伤，默认向边缘递减。数值类型为像素，大小算法为半径，铁锈内地块一格长为20像素。 | areaRadius:99 |
| `areaDamageNoFalloff` | 范围伤害不衰减 | bool | 默认false.为true时范围伤害不再向边缘递减。 | areaDamageNoFalloff:true |
| `areaRadiusFromEdge` | 范围伤害从边缘计算 | bool | 范围伤害将从单位的边缘计算，而不是默认的中心计算。主要用于攻击大型单位。 | areaRadiusFromEdge:true |
| `areaExpandTime` | 范围扩展时间 | float | 将区域伤害变为爆炸波向边缘扩散。效果如核弹。 | areaExpandTime:15 |
| `areaHitAirAndLandAtSameTime` | 范围武器同时攻击空中和地面 | bool | 范围武器将同时打击空中和地面。 | areaHitAirAndLandAtSameTime:true |
| `areaHitUnderwaterAlways` | 范围武器可攻击深海 | bool | 范围武器将可以打击深海单位如潜艇。 | areaHitUnderwaterAlways:true |
| `areaIgnoreUnitsCloserThan` | 范围伤害忽略区域 | int | 小于此范围的单位不会受到攻击影响。需要比areaRadius小，否则造不成伤害。 | areaIgnoreUnitsCloserThan:20 |
| `buildingDamageMultiplier` | 建筑伤害乘数 | float | 默认为1。对建筑物伤害乘上此数值，用于伤害修正。比如闪电对建筑物伤害低，火焰对建筑物伤害高。 | buildingDamageMultiplier:0.5 |
| `shieldDamageMultiplier` | 护盾伤害乘数 | float | 默认为1。对护盾伤害乘数。如0对护盾不造成伤害，2对护盾造成双倍伤害 | shieldDamageMultiplier:2 |
| `shieldDefectionMultiplier` | 护盾阻挡乘数 | float | 护盾阻挡乘数，填0则可无视护盾，同时对单位和盾造成伤害。 | shieldDefectionMultiplier:0 |
| `hullDamageMultiplier` | 护盾损伤乘数 | float | 可以用来制造只影响护盾的电磁脉冲武器。0忽略单位，只伤害护盾 | hullDamageMultiplier:0 |
| `ignoreParentShootDamageMultiplier` | 忽略父单位射击伤害乘数 | bool | — | ignoreParentShootDamageMultiplier:true |
| `armourIgnoreAmount` | 无视装甲数量 | int | 无视目标装甲数量并造成伤害。 | armourIgnoreAmount:10 |
| `friendlyFire` | 友伤 | bool/string | 范围武器有友伤，可以伤害自己单位。铁锈限制不能对盟友有伤害。负数友伤可以用于范围维修，如果修盟友则需要用中立单位实现。参数false true only-ignoreEnemy | friendlyFire: false/true/only-ignoreEnemy |
| `mutatorX_ifUnitWithTags` | 修正需要标签 | float | 伤害修正所需标签，仅对携带标签单位有效。否则为原始伤害。 | mutator1_ifUnitWithTags: infantry |
| `mutatorX_ifUnitWithoutTags` | 修正除此标签 | float | 伤害修正除此标签外有效。 | mutator1_ifUnitWithoutTags: strongArmour |
| `mutatorX_directDamageMultiplier` | 修正直接伤害 | float | 伤害修正,直接伤害(directDamage)乘数。比如直接伤害100，这里填2，对目标就造成200伤害。 | mutator1_directDamageMultiplier:2 |
| `mutatorX_areaDamageMultiplier` | 修正范围伤害 | float | 伤害修正,范围伤害(areaDamage)乘数。比如直接伤害100，这里填2，对目标就造成200伤害。 | mutator1_areaDamageMultiplier:0.5 |
| `mutatorX_changedExplodeEffect` | 修正命中效果 | effect | 如果此修正处于有效状态，则更改爆炸效果。 | mutator1_changedExplodeEffect:custom:small |
| `mutatorX_addResourcesDirectHit` | 修正直接添加资源 | resource | 伤害修正,用于直接伤害(directDamage)，给目标添加指定资源。用途如给目标资源后，目标检测自身资源然后禁止移动。 | mutatorX_addResourcesDirectHit:shibaMove=1 |
| `mutatorX_addResourcesAreaHit` | 修正区域添加资源 | resource | 伤害修正,用于范围伤害(areaDamage)，给目标添加指定资源。 | mutatorX_addResourcesAreaHit:shibaMove=1 |
| `targetGround` | 目标为地面 | bool | 抛射体瞄准并攻击目标所在的地面，而不是追踪目标。直接伤害(directDamage)将会失效，需要使用areaDamage和areaRadius。 | targetGround:true |
| `targetGround_includeTargetHeight` | 目标为地面包括目标高度 | float | 区域影响AA武器 | targetGround_includeTargetHeight |
| `targetGroundHeightOffset` | 目标为地面高度偏移 | float | 在目标上方或下方射击。可能对分裂和落下的炮弹有用。 | targetGroundHeightOffset:10 |
| `speed:` | 速度 | float | 抛射体飞行速度，单位是每帧飞行像素。铁锈地块1格20像素，填1则每秒飞行3格。 | speed:2 |
| `targetSpeed:` | 到达速度 | float | 加速到这个速度 | targetSpeed:8 |
| `targetSpeedAcceleration` | 加速度 | float | 加速度，控制targetSpeed的速度提升 | targetSpeedAcceleration:1 |
| `ballistic:` | 弹道 | bool | 弹道导弹效果，使抛射体先飞向空中并向下飞，而不是走直线。 | ballistic:true |
| `ballistic_delaymove_height:` | 弹道垂直飞行高度 | float | 弹道导弹发射初期效果，决定弹道一开始先升高多少，再斜向爬升到最高过度。 | ballistic_delaymove_height:1 |
| `ballistic_height:` | 弹道高度 | float | 弹道最终高度。 | ballistic_height:15 |
| `targetGroundSpread:` | 目标为地面散布 | float | 填数值，用于目标为地面时随机造成偏差效果 | targetGroundSpread:15 |
| `speedSpread:` | 速度散布 | float | 随机改变炮弹初始速度 | speedSpread:1 |
| `instant` | 瞬间命中 | bool | 开火时立即击中目标,用于激光、闪电、波束。 | instant:true |
| `instantReuseLast:` | 瞬间命中回收最后抛射体 | bool | 用于激光和闪电。激光或闪电命中后还会存在一段时间，当此抛射体命中后，清除上一个抛射体效果。使得只有一个抛射体存在。如使用高频射速变成光束武器，而不是瞎眼叠加。 | instantReuseLast:true |
| `instantReuseLast_alsoChangeTurretAim` | 命中回收抛射体且改变瞄准 | bool | 使炮塔瞄准受到命中目标扫描效果的影响，对光束武器有用 | instantReuseLast_alsoChangeTurretAim:true |
| `instantReuseLast_keepAreaDamageList` | 命中回收抛射体区域伤害列表 | bool | 瞬间命中并回收最后的抛射体并且保持区域伤害列表，默认false,保持列表是1.13的正常行为，造成区域伤害不会第二次生效，但不是很有用。只有当你想要旧的行为时才使用这个。 | instantReuseLast_keepAreaDamageList:false |
| `disableLeadTargeting` | 禁用预判 | bool | 瞄准移动目标时，禁用预判计算。默认为false。 | disableLeadTargeting:true |
| `leadTargetingSpeedCalculation` | 预判计算 | float | 用于使用targetGround时预判计算。目标计算的预期速度。默认为“targetSpeed”。如果设置则基于speed. | leadTargetingSpeedCalculation:0.5 |
| `initialUnguidedSpeedHeight` | 初始非制导垂直速度 | float | 设置抛射体和地面间的垂直速度，利用gravity制造出平滑的抛物线。比较迷，填1左右，重力可以不填。 | initialUnguidedSpeedHeight:1 |
| `initialUnguidedSpeedX` | 初非导引速度X | float | 让抛射体以弧线形式移动,负数向左，正数向右。 | initialUnguidedSpeedX:3 |
| `initialUnguidedSpeedY` | 初非导引速度Y | float | 修改抛射体的高度，正数向下，负数向上。 | initialUnguidedSpeedY:3 |
| `gravity` | 重力 | float | 控制地面的弹丸的拉力。与initialUnguidedSpeedHeight一起使用。 | gravity:0.5 |
| `turnSpeed` | 转弯速度 | float | 限制抛射体的转弯速度，更好的做出弹道效果。 | turnSpeed:2 |
| `turnSpeedWhenNear` | 靠近时转弯速度 | bool | 用于当射弹非常接近目标时，默认禁用转弯速度以使其能够命中。 | turnSpeedWhenNear:true |
| `wobbleAmplitude` | 摆动幅度 | float | 抛射体飞行中摆动的剧烈程度。 | wobbleAmplitude:0.2 |
| `wobbleFrequency` | 摆动频率 | float | 抛射体飞行中摆动的频率。 | wobbleFrequency:0.8 |
| `pushForce` | 推动力量 | float | 弹丸所携带的“重量”,质量越大，推力越大。推动（或以负值拉动）被击中的单位。除以目标质量 | pushForce:2 |
| `pushVelocity` | 推进速度 | float | 抛射体爆炸后可用推动单位,推力相对于方向的速度，推动（或以负值拉动）被击中的单位。忽略目标质量 | pushVelocity:2 |
| `moveWithParent` | 随父物体移动 | bool | 当父单位移动时也移动抛射体。对光束效果武器很有用。 | moveWithParent:true |
| `sweepOffset` | 扫描偏移 | float | 扫描偏移，用于制作类似于两栖护盾坦克的激光武器。对光束效果很有用。 | sweepOffset:10 |
| `sweepSpeed` | 扫描速度 | float | 扫描速度，用于制作类似于两栖护盾坦克的激光武器。对光束效果很有用。 | sweepSpeed:10 |
| `sweepOffsetFromTargetRadius` | 扫描偏移目标半径 | float | 以目标半径作为扫描偏移量乘数，用于制作类似于两栖护盾坦克的激光武器。对光束效果很有用。 | sweepOffsetFromTargetRadius:0.4 |
| `retargetingInFlight` | 重新瞄准在飞行时 | bool | 在飞行过程中重新瞄准一个新的目标，非常适合投掷式武器和相互碰撞的抛射体 | retargetingInFlight:true |
| `retargetingInFlightSearchDelay` | 重新瞄准在飞行时搜索延迟 | float/time | 寻找新目标之间的时间。默认5 | retargetingInFlightSearchDelay:10 |
| `retargetingInFlightSearchRange` | 重新瞄准在飞行时搜索范围 | int | 重新选择目标的范围。默认值120 | retargetingInFlightSearchRange:45 |
| `retargetingInFlightSearchLead` | 重新瞄准在飞行时预判 | float | 引导射弹试图击中目标。默认15 | retargetingInFlightSearchLead:1 |
| `retargetingInFlightSearchOnlyTags` | 重新瞄准在飞行时针对标签 | tag ref | 只针对具有这些标签的单位进行重定向。 | retargetingInFlightSearchOnlyTags:tg_project |
| `color` | 颜色 | color | 使用十六进制值对该抛射体重新着色，它也决定了激光颜色，颜色格式为#AARRGGBB。 | color: #bebe50 |
| `teamColorRatio` | 阵营色色相 | float | 将团队颜色混合到抛射体颜色中，填0-1。 | teamColorRatio:0.5 |
| `teamColorRatio_sourceRatio` | 阵营色色相比例 | float | 将团队颜色混合到抛射体颜色中与原色比例，默认为(1-teamColorRatio) | teamColorRatio_sourceRatio:0.5 |
| `invisible` | 隐藏 | bool | 隐藏抛射体图像。 | invisible:true |
| `image:` | 图像 | file (image) | 使用自定义图片。覆盖drawType和frame | image:233.png |
| `shadowImage` | 阴影图像 | file (image) | 使用自定义图片给抛射体加阴影。 | shadowImage:SHADOW:PRO_fd.png |
| `drawType` | 绘制类型 | int | 使用内置抛射体图像。 0:projectiles.png 1:projectiles_large.png 2:projectiles2.png | drawType:1 |
| `drawSize:` | 绘制大小 | float | 缩放抛射体大小。默认为1 | drawSize:0.5 |
| `frame` | 帧 | int | 使用的内置图像帧，编号从零开始。和drawType结合使用。 | frame:1 |
| `hitSound:` | 打击音效 | bool | 启用命中音效，默认true | hitSound:true |
| `explodeEffect` | 爆炸效果 | effect ref list | 抛射体爆炸效果 | explodeEffect: smallExplosion, CUSTOM:myExplodeEffect |
| `explodeEffectOnShield` | 护盾上爆炸效果 | effect ref list | 如果目标上有护盾，则使用此效果 | explodeEffectOnShield:small |
| `drawUnderUnits` | 绘制与单位下 | bool | 绘制于单位下方。 | drawUnderUnits:true |
| `effectOnCreate` | 创建时效果 | effect ref list | 创建时效果，会追随抛射体。 | effectOnCreate:large |
| `shouldRevealFog` | 揭开迷雾 | bool | 抛射体在爆炸时向玩家揭开迷雾。 | shouldRevealFog:true |
| `alwaysVisibleInFog` | 迷雾中显示 | bool | 抛射体总是在迷雾中显示。 | alwaysVisibleInFog:true |
| `nukeWeapon` | 核武器 | bool | 发射时在迷你地图上显示。还有其他一些效果。 | nukeWeapon:true |
| `trailEffect` | 尾焰 | bool/effect | 设置为true时为默认的尾焰。但也可以指向任何自定义效果，或使用内置效果。 | trailEffect:true |
| `trailEffectRate` | 尾焰频率 | float | 尾焰产生频率，默认为3 | trailEffectRate:8 |
| `lightSize:` | 闪光大小 | float | 抛射体光照大小,单位半径是地块格子 | lightSize:2 |
| `lightColor` | 闪光颜色 | color | 抛射体光照颜色,不决定激光颜色，激光由color决定。 | lightColor: #ffe92b |
| `lightCastOnGround` | 闪光映射到地面 | bool | 将闪光效果映射到地面，如火炮的光和抛射体是分离的。 | lightCastOnGround:true |
| `largeHitEffect:` | 大的打击效果 | bool | 为true时会产生大的爆炸效果和声音（仅用于装饰），设为false时会禁用范围武器的冲击波效果。 | largeHitEffect:true |
| `lightingEffect:` | 闪电效果 | bool | 将抛射体图像修改为闪电，一般需要instant(瞬间命中)搭配. | lightingEffect:true |
| `laserEffect:` | 激光效果 | bool | 将抛射体图像修改为激光。 | laserEffect:true |
| `delayedStartTimer` | 延迟时间 | time | 抛射体发射延迟时间。 | delayedStartTimer:15 |
| `beamImage` | 波束图像 | file (image) | 用于激光效果的主体图像，图像会被复制为多份显示。例如可用于做红警中的正弦波状辐射武器。因为本质是图像拼接,所以长度限制不能小于20 | beamImage:shibaray.png |
| `beamImageOffsetRate` | 波束偏移频率 | float | 波束图像的移动频率。 | beamImageOffsetRate:0 |
| `beamImageStart` | 波束开始图像 | file (image) | 光束动画开火端效果图像 | beamImageStart:beam1_start.png |
| `beamImageEnd` | 波束命中图像 | file (image) | 光束动画命中端效果图像 | beamImageEnd:beam1_end.png |
| `beamImageStartRotated` | 波束始端旋转 | bool | 光束动画开火端效果图像是否以炮塔角度旋转旋转,默认false,不旋转. | beamImageStartRotated:true |
| `beamImageEndRotated` | 波束末端旋转 | bool | 光束动画命中端效果图像是否旋转,默认false. | beamImageEndRotated:true |

### 运动 [movement]

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `movementType:` | 运动类型 | string | 定义单位将能够通过的地形以及与单位类型相关的其他属性。类型：无、陆地、建筑、空中、水面、两栖、跨悬崖、跨水和悬崖<br>NONE、LAND、BUILDING、AIR、WATER、HOVER、OVER_CLIFF、OVER_CLIFF_WATER | movementType: LAND |
| `moveSpeed:` | 移动速度 | float | 单位的最大移动速度。 | moveSpeed: 1.2 |
| `moveAccelerationSpeed:` | 加速度 | float | 定义单位加速到最大速度的加速度。 | moveAccelerationSpeed: 0.07 |
| `moveDecelerationSpeed:` | 减速度 | float | 与加速度相对应得减速度。不要设的太小。 | moveDecelerationSpeed: 0.17 |
| `reverseSpeedPercentage:` | 倒车速度比率 | float | 0.6默认值。超过0.4会在短距离（以40％的速度）时反转。 如果设置为1前进后退则不转弯。 填0时禁止倒退，必须旋转。 | reverseSpeedPercentage: 0 |
| `landOnGround:` | 降落到地面 | bool | 闲置时使飞行器降落。 | landOnGround: false |
| `targetHeight:` | 到达高度 | float | 默认为0，但如果运动类型为空军则默认为35。 | targetHeight: 25 |
| `targetHeightDrift:` | 高度浮动 | float | 默认0，空军1.5.单位高度上下浮动高度。 | targetHeightDrift: 1 |
| `startingHeightOffset` | 创建时高度偏移 | float | 单位在创建时高度。负数上升比较慢。 | startingHeightOffset:100 |
| `maxTurnSpeed:` | 转弯速度 | float | 最大转弯速度。 | maxTurnSpeed:3 |
| `turnAcceleration:` | 转弯加速度 | float | 转弯加速度。 | turnAcceleration:1 |
| `moveSlidingMode:` | 移动后滑动 | bool | 移动后滑动，相当于惯性。和单位的速度，加速度，转弯速度有关。True时受推力影响 | moveSlidingMode:true |
| `moveIgnoringBody:` | 移动忽略转向 | bool | true效果即不必转弯便能运动，false效果即原地转弯完成才能运动 | moveIgnoringBody:true |
| `moveSlidingDir:` | 移动滑动角度 | int | 移动滑动角度。无明显效果。 | moveSlidingDir:100 |
| `joinsGroupFormations:` | 加入队形 | bool | 将单位组成小队。铁锈调集大量部队时将其组成方阵以降低运算压力，但队形可能影响速度或浪费时间。禁用后则不参与组队。 | joinsGroupFormations:false |
| `ignoreMoveOrders` | 忽略移动指令 | bool | 忽略移动指令,此代码强制要求移动速度为0，适用例子：红警中单位部署忽略移动指令。 | ignoreMoveOrders:true |
| `moveYAxisScaling` | Y轴速度比例 | — | 垂直方向单位移动速度乘数，适用于2.5D，也就是用铁锈模拟3D。典型如红警。 | — |
| `slowDeathFall:` | 死亡缓慢降落 | bool | 为"true"时，被击毁时降落速度减慢，并且向前滑行一段距离。注意，必须设置死亡图像，不然坠落后会显示生前图像，而不是直接炸掉。 | slowDeathFall: true |
| `heightChangeRate:` | 高度改变速率 | float | 单位改变高度的频率，无论是转换还是浮动 | heightChangeRate: 3 |
| `fallingAcceleration:` | 降落加速度 | float | 单位降落时的加速度 | fallingAcceleration:1 |
| `fallingAccelerationDead:` | 坠毁加速度 | float | 单位被摧毁时降落的加速度 | fallingAccelerationDead:1 |

### AI [ai]

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `useAsBuilder:` | 用作建造者 | bool | 作为建造者。如果单位可以建造或维修建筑物，则设置为true。 默认为[core] isBuilder。 | useAsBuilder:true |
| `useAsTransport` | 用作运输 | bool | 作为载具。如果单位可以运输单位，则默认为true.如果你的单位可以运输又能攻击，则AI可能囤积起来而不攻击，则需要设置false. | useAsTransport:true |
| `useAsAttacker` | 用作攻击者 | bool | 是否作为攻击者。 | useAsAttacker:true |
| `useAsHarvester` | 用作采集 | bool | 作为采集者。如果单位可以回收资源，则默认为true | useAsHarvester:true |
| `disableUse:` | 禁用 | bool | 禁止AI建立这个单位或建筑物 | disableUse:true |
| `ai_upgradePriority` | AI升级优先级 | float | 升级优先级。默认值为0.06。 设置在0-1之间，越高，表示AI更有可能先于其他升级该单位。 | ai_upgradePriority:0.1 |
| `buildPriority:` | 建造优先级 | float | 建造优先级，填0-1。 越大越AI越可能造。Luke的的第一座土地工厂使用0.8，空中工厂使用0.48，第一炮塔使用0.47。 | buildPriority:0.6 |
| `noneInBaseExtraPriority:` | 基地内没有时优先级 | float | 如果AI基地中不存在此单位，则增加其优先级。 | noneInBaseExtraPriority:0.2 |
| `noneGlobalExtraPriority:` | 全图没有时优先级 | float | 如果此单位在地图上的任何位置都不存在，则增加其优先级。 | noneGlobalExtraPriority:0.4 |
| `recommendedInEachBaseNum` | 推荐在每个基地的数量 | int | 推荐在每个基地中的数量。 | recommendedInEachBaseNum:5 |
| `recommendedInEachBasePriorityIfUnmet` | 推荐条件不满足时优先级 | float | 如果未满足，推荐在基地中的优先级。 | recommendedInEachBasePriorityIfUnmet:0.2 |
| `upgradedFrom:` | 升级自 | string | 创建到另一个单位的链接，用于保留同一单位已升级和未升级的计数。 | upgradedFrom:炮塔 |
| `maxGlobal:` | 全图最大数量 | int | 全图最多拥有的数量。 | maxGlobal:10 |
| `maxEachBase:` | 每个基地最大数量 | int | 每个基地最多拥有的数量。 | maxEachBase:1 |
| `notPassivelyTargetedByOtherUnits` | 不被动地被其他单位瞄准 | bool | 允许更好的墙壁建筑物，默认情况下，这些建筑物不会瞄准目标。用于围墙 | notPassivelyTargetedByOtherUnits:true |
| `lowPriorityTargetForOtherUnits` | 低优先级目标 | bool | 其它单位不优先考虑此单位。用于围墙 | lowPriorityTargetForOtherUnits:true |
| `whenUsingAsHarvester_recommendedInEachBase` | 每个基地此采集者数量 | int | 当此单位用作采集者时，每个基地推荐的采集者数量。 | whenUsingAsHarvester_recommendedInEachBase:10 |
| `whenUsingAsHarvester_recommendedGlobal` | 全地图推荐采集者数量 | int | 当此单位用作采集者时，全图推荐的采集者数量。 | whenUsingAsHarvester_recommendedGlobal:20 |
| `whenUsingAsHarvester_includeOtherHarvesterCounts` | 是否算在采集者计数中 | bool | 当此单位用作采集者时，是否算在其它采集者统计中。 | whenUsingAsHarvester_includeOtherHarvesterCounts:false |
| `onlyUseAsHarvester_ifBaseHasUnitTagged` | 有此标签才作为采集者 | string | 只有当基地有单位标记时才可以作为采集者使用. | onlyUseAsHarvester_ifBaseHasUnitTagged:false |

### 腿脚胳膊 [leg_#] / [arm_#]

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `x:` | x: | float | 设置脚在X轴上的位置。 | x:15 |
| `y:` | y: | float | 设置脚在Y轴上的位置。 | y:15 |
| `copyFrom:` | 复制与 | int | 从另一条腿复制。仅需设置一次腿部值时有用 | copyFrom:1 |
| `attach_x:` | x轴链接位置 | float | 在X轴上设置腿部的附着点。 | attach_x: -15 |
| `attach_y:` | Y轴链接位置 | float | 在Y轴上设置腿部的附着点。 | attach_y: 0 |
| `rotateSpeed:` | 旋转速度 | float | 设置脚旋转速度，非对称情况下很明显。 | rotateSpeed:30 |
| `endDirOffset` | 末端角度偏移值 | int | 目标脚/末端相对于身体的旋转角度。 | endDirOffset:45 |
| `lockMovement` | 锁定运动 | bool | 禁止使用腿脚，将其锁定到主体。用于将行走单位转换为飞行单。 | lockMovement:true |
| `heightSpeed:` | 高度速度 | float | 移动时脚抬高速度和高度。 | heightSpeed:2 |
| `moveSpeed` | 移动速度 | float | 腿脚移动速度。 | moveSpeed:3 |
| `moveWarmUp` | 移动延迟 | float | 腿脚移动延迟 | moveWarmUp:15 |
| `holdDisMin:` | 最小移动距离 | float | 默认值为7。如果相邻的腿还没有重新移动，则至少移动此距离。 | holdDisMin:10 |
| `holdDisMax:` | 最大移动距离 | float | 默认值为16。如果已经移动超过此距离则强制重新放置腿。 | holdDisMax:40 |
| `holdDisMin_maxMovingLegs` | 最大移动腿数目 | int | 最多移动腿数目 | holdDisMin_maxMovingLegs:4 |
| `hold_moveOnlyIfFurthest` | 只在最远时保持移动 | bool | 保持移动仅在最远时候。 | hold_moveOnlyIfFurthest:true |
| `holdDisMin_checkNeighbours` | 最小移动距离检查相邻 | bool | 移动最小距离时检查相邻的腿脚。 | holdDisMin_checkNeighbours:true |
| `hardLimit:` | 硬性限制 | float | 默认值为50。强制腿部不要走的超过此数值。最好不要用到。 | hardLimit:99 |
| `estimatingPositionMultiplier` | 预测位置乘数 | float | 默认值为1。根据单位速度预测单位可用的腿脚放置位置。 | estimatingPositionMultiplier:1 |
| `hidden:` | 隐藏 | logic boolean | 隐藏 | hidden:if self.isInWater() |
| `image_end` | 末端图像 | image | 末端图像，相当于脚。 | image_end:爪子.png |
| `image_end_shadow` | 末端图像阴影 | image | 末端图像阴影。 | image_end_shadow:SHADOW:爪子.png |
| `image_end_teamColors` | 末端图像着色 | bool | 末端图像使用阵营色。 | image_end_teamColors:true |
| `image_foot` | 脚图像 | image | 脚图像，与image_end相同 | image_foot:爪子.png |
| `image_foot_shadow` | 脚图像阴影 | image | 脚图像阴影。 | image_foot_shadow:SHADOW:爪子.png |
| `image_middle` | 中部图像 | image | 中部图像，相当于腿。 | image_middle:腿.png |
| `image_leg` | 腿图像 | image | 腿图像，与image_middle相同 | image_leg:腿.png |
| `draw_foot_on_top` | 绘制脚在顶层 | bool | 绘制脚在顶层。 | draw_foot_on_top:true |
| `drawOverBody` | 绘制主体之上 | bool | 绘制在主体之上。 | drawOverBody:true |
| `drawUnderAllUnits` | 绘制所有单位之下 | bool | 绘制所有单位之下。 | drawUnderAllUnits:true |
| `drawDirOffset` | 绘制角度偏移 | float | 绘制角度偏移。 | drawDirOffset:45 |
| `dust_effect:` | 灰尘效果 | bool | 脚落地时产生灰尘。 | dust_effect:true |
| `spinRate` | 旋转速度 | float | 使手臂/腿脚一直旋转，像转塔的idleSpin。用处如直升机的螺旋桨。 | spinRate:3 |
| `favourOppositeSideNeighbours` | 偏向于临近一侧 | bool | 填true时，使得左右的腿脚拉开时间差，这样更好看。否则看起来顺拐。计算相邻的X比接近的Y查10倍时间。 | favourOppositeSideNeighbours:true |
| `drawLegWhenZoomedOut` | 缩小时绘制腿 | bool | 在缩小显示倍数(看到东西更多)后绘制腿。False时不绘制。为了提高绘制腿性能，默认值根据单位大小而变化。 | drawLegWhenZoomedOut:true |
| `drawFootWhenZoomedOut` | 缩小时绘制脚 | bool | 在缩小显示倍数(看到东西更多)后绘制脚。False时不绘制。为了提高绘制腿性能，默认值根据单位大小而变化。如果单独设置阴影则可能比较怪异。 | drawFootWhenZoomedOut:false |
| `resetAngle:` | 复位角度 | float | 复位角度。 | resetAngle:45 |

### 附属 [attachment_NAME]

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `x` | x | float | 子单位x轴位置 | x:10 |
| `y` | y | float | 子单位Y轴位置 | y:15 |
| `height` | 高度 | float | 子单位高度。 | height:3 |
| `idleDir` | 闲置方向 | int | 闲置时角度。 | idleDir:45 |
| `idleDirReversing` | 闲置方向反转 | float | 允许朝向反转，比如重坦倒退移动时炮塔反转，而不需要整个单位转向。 | idleDirReversing:1 |
| `isVisible` | 是可见 | bool | 是可见的。 | isVisible:true |
| `onCreateSpawnUnitOf` | 创建时生成单位 | units | 此创造时也产生此子单位。 | onCreateSpawnUnitOf:flydog |
| `canBeAttackedAndDamaged` | 可被攻击或损坏 | bool | 可以被攻击或受到伤害。 | canBeAttackedAndDamaged:true |
| `isUnselectable` | 不可选择 | bool | 是不可选择的。 | isUnselectable:true |
| `lockLegMovement` | 锁定腿脚运动 | bool | 锁定腿脚防止乱动。 | lockLegMovement:true |
| `keepAliveWhenParentDies` | 保持子存活 | bool | 当此单位死亡时，子单位保持存活。 | keepAliveWhenParentDies:true |
| `setDrawLayerOnTop` | 绘制于顶层 | bool | 此子单位绘制于顶层。 | setDrawLayerOnTop:true |
| `setDrawLayerOnBottom` | 绘制于底层 | bool | 此子单位绘制于底层。 | setDrawLayerOnBottom:true |
| `addTransportedUnits` | 增加被运输单位 | bool | 添加到运输单位槽中。 | addTransportedUnits:true |
| `lockRotation` | 锁定旋转 | bool | 锁定方向，禁止旋转。 | lockRotation:true |
| `rotateWithParent` | 子单位一同旋转 | bool | 旋转时子单位是否一同旋转。 | rotateWithParent:true |
| `resetRotationWhenNotAttacking` | 不攻击时重置角度 | bool | 不攻击时恢复到自身默认角度 | resetRotationWhenNotAttacking:true |
| `deattachIfWantingToMove` | 移动时脱离 | bool | 若收到移动命令，子单位将自动分离。这包括来自action的路径点。可以用来制作机场。 | deattachIfWantingToMove:true |
| `prioritizeParentsMainTarget` | 优先考虑父单位的主要目标 | bool | 子单位优先考虑父单位当前的目标。 | prioritizeParentsMainTarget:true |
| `alwaysAllowedToAttackParentsMainTarget` | 总是攻击父单位的主要目标 | bool | 子单总是跟随攻击父单位的主要目标。 | alwaysAllowedToAttackParentsMainTarget:true |
| `canAttack` | 可攻击 | bool | 默认值为true。设置为false以阻止子单位自动攻击。 | canAttack:true |
| `onParentTeamChangeKeepCurrentTeam` | 改变队伍时子单位保持原队伍 | bool | 默认值为false。如果为true则父单位改变队伍时子单位不改变队伍。 | onParentTeamChangeKeepCurrentTeam:true |
| `smoothlyBlendPositionWhenExistingUnitAdded` | 补充时平滑移动 | bool | 补充所装载单位至槽位时平滑移动。 | smoothlyBlendPositionWhenExistingUnitAdded:true |
| `keepWaypointsNeedingMovement` | 保持需要移动路径点 | bool | 默认值为false。当为false时，队列中任何需要移动才能完成的队列路径点都会被移除。 | keepWaypointsNeedingMovement:false |
| `showAllActionsFrom` | 显示所有操作来源 | logic boolean | 当被选中时，在父单元列表中显示所有附加单位的动作 | showAllActionsFrom:if self.hasFlag(id=1) |
| `createIncompleteIfParentIs:` | 创建随父单位 | bool | 如果父节单位不完整，则创建子单位不完整 | createIncompleteIfParentIs:false |
| `redirectDamageToParent:` | 重定向伤害到父单位 | bool | 将对附属造成的伤害重定向到父单位，而不是伤害子单位自身。 | redirectDamageToParent:true |
| `redirectDamageToParent_shieldOnly:` | 重定向伤害到父单位护盾 | bool | 只将对附属造成的伤害重定向到父单位的护盾，而不是伤害子单位自身。如果盾没了那就伤害自身，如模块蜘蛛。 | redirectDamageToParent_shieldOnly:true |

### 效果 [effect_NAME]

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `life` | 效果存在时间 | float | 默认值为200。到时间效果消失。 设置得尽可能低以减少效果开销。 | effect:custom:doge |
| `lifeRandom` | 效果存在时间随机值 | float | 效果存在时间的随机范围。 | lifeRandom: 12 |
| `alsoEmitEffectsOnDeath` | 死亡时创建效果 | effect ref | 在生命耗尽的时候创造这些效果。 | alsoEmitEffectsOnDeath:shibadie |
| `alsoEmitEffects` | 也创造效果 | effect ref | 创建时创建更多效果，对于多效果很有用。 注意：创建的效果上的其他“ alsoEmitEffects”将被忽略，禁止套娃。 | alsoEmitEffects:custom:doge2 |
| `ifSpawnFailsEmitEffects` | 如果失败则创建效果 | effect ref | 如果此效果的“spawnChance”失败，则产生这些效果。 | ifSpawnFailsEmitEffects:custom:doge3 |
| `alsoPlaySound` | 也播放音效 | sound ref | 播放音效，填文件名或内置。 | alsoPlaySound:ao.ogg |
| `createWhenOffscreen` | 可创建于画面之外 | bool | 允许在画面之外产生此效果，默认为false。 | createWhenOffscreen:true |
| `createWhenZoomedOut` | 缩小时可产生效果 | bool | 允许缩小时产生此效果，默认值为true | createWhenZoomedOut:true |
| `createWhenOverLiquid` | 创建于液体上 | bool | 允许在液体上方产生此效果，默认值为true | createWhenOverLiquid:true |
| `createWhenOverLand` | 创建于陆地上 | bool | 允许在陆地上方产生此效果，默认值为true | createWhenOverLand:true |
| `spawnChance` | 产生几率 | float | 默认值1.如果小于1，则效果随机被创建 | spawnChance:0.9 |
| `showInFog` | 在雾中显示 | boolean | 默认为false | showInFog:true |
| `delayedStartTimer` | 延迟创建 | float | 等待这么久再播放此动画，单位为帧。 | delayedStartTimer:10 |
| `delayedStartTimerRandom` | 延迟创建随机时间 | float | 等待时间随机变化 | delayedStartTimerRandom:10 |
| `liveAfterAttachedDies` | 目标死后存活 | bool | 目标死后动画继续存活,使用AttachedToUnit时默认为false. | liveAfterAttachedDies:true |
| `priority` | 优先级 | string | 默认为高，一次显示太多效果时依据重要程度丢弃不重要的以用于创建新的。verylow/low/high/veryhigh/critical(很低，低，高，很高，至关重要) | priority:low |
| `attachedToUnit` | 附着在单位上 | bool | 此效果产生时吸附到目标单位或抛射体。将与之一起移动。 | attachedToUnit:true |
| `alwayStartDirAtZero` | 初始角度总是为零 | bool | 忽略附属单位或者产者的角度。 | alwayStartDirAtZero:true |
| `atmospheric` | 空气效果 | bool | 添加阻力使此效果减慢速度，并添加随机移动。用于模拟尾焰。 | atmospheric:true |
| `physics` | 物理效果 | bool | 撞击地面时反弹。需要高度才能生效。 | physics:true |
| `physicsGravity` | 物理重力 | float | 默认为1。physics:true时的垂直方向加速度。 | physicsGravity:1 |
| `xOffsetRelative` | X相对偏移量 | float | 效果起始时相对于炮塔，炮弹，单位的偏移的方向位置。正数向右，负数向左。 | xOffsetRelative:0 |
| `yOffsetRelative` | Y相对偏移量 | float | 效果起始时相对于炮塔，炮弹，单位的偏移的方向位置。正数向前，负数向后。 | yOffsetRelative:-25 |
| `xOffsetRelativeRandom` | X相对随机偏移量 | float | X相对目标随机偏移量。随机增加或减少此值，用于偏移像素。 | xOffsetRelativeRandom:1 |
| `yOffsetRelativeRandom` | Y相对随机偏移量 | float | Y相对目标随机偏移量。随机增加或减少此值，用于偏移像素。 | yOffsetRelativeRandom:10 |
| `xOffsetAbsolute` | X绝对偏移量 | float | Absolute类为绝对偏移，它不像Relative那样考虑单位的方向。比如设置x向速度为1，绝对偏移则始终向右移动，相对偏移可以向任意方向移动。 | xOffsetAbsolute:0 |
| `yOffsetAbsolute` | Y绝对偏移量 | float | 按位置偏移起动效果，忽略附加炮塔单位等的方向。 | yOffsetAbsolute:10 |
| `xOffsetAbsoluteRandom` | X绝对随机偏移量 | float | 随机增加或减少此值，用于偏移像素。 | xOffsetAbsoluteRandom:2 |
| `yOffsetAbsoluteRandom` | Y绝对随机偏移量 | float | 随机增加或减少此值，用于偏移像素。 | yOffsetAbsoluteRandom:2 |
| `xSpeedRelative` | X相对速度 | float | X轴相对于目标的移动速度。，正数向右，负数向左。 | xSpeedRelative:1 |
| `ySpeedRelative` | Y相对速度 | float | Y轴相对于目标的移动速度。正数向前，负数向后。 | ySpeedRelative:1 |
| `xSpeedRelativeRandom` | X随机相对速度 | float | 随机增加或减少此值，用于偏移像素。 | xSpeedRelativeRandom:0.1 |
| `ySpeedRelativeRandom` | Y随机相对速度 | float | 随机增加或减少此值，用于偏移像素。 | ySpeedRelativeRandom:0.1 |
| `xSpeedAbsolute` | X绝对速度 | float | X轴相对于起点的绝对移动速度。 | xSpeedAbsolute:0.1 |
| `ySpeedAbsolute` | Y绝对速度 | float | Y轴相对于起点的绝对移动速度。 | ySpeedAbsolute:0.6 |
| `xSpeedAbsoluteRandom` | X随机绝对速度 | float | 按此值随机更改初始值。 | xSpeedAbsoluteRandom:0.1 |
| `ySpeedAbsoluteRandom` | Y随机绝对速度 | float | 按此值随机更改初始值。 | ySpeedAbsoluteRandom:0.4 |
| `hOffset` | 高度偏移 | float | 距目标的高度偏移。正数向上，负数向下。 | hOffset:5 |
| `hOffsetRandom` | 随机高度偏移 | float | 按此值随机更改初始值。 | hOffsetRandom:3 |
| `hSpeed` | 高度速度 | float | 高度移动速度。正数向上，负数向下。 | hSpeed:1 |
| `hSpeedRandom` | 随机高度速度偏移 | float | 按此值随机更改初始值。 | hSpeedRandom:0.1 |
| `dirOffset` | 角度偏移 | float | 角度偏移，修改初始朝向。注意,0度可能存在朝向问题。 | dirOffset:180 |
| `dirOffsetRandom` | 随机角度偏移量 | float | 按此值随机更改偏移角度。 | dirOffsetRandom:180 |
| `dirSpeed` | 转速 | float | 修改效果的旋转速度。 | dirSpeed:5 |
| `dirSpeedRandom` | 随机转速 | float | 按此值随机更改旋转速度。 | dirSpeedRandom:2 |
| `pivotOffset` | 枢轴偏移 | — | 像 dirOffset，但也旋转所有的相对键，并产生子效果 | — |
| `pivotOffsetRandom` | 枢轴偏移随机 | — | — | — |
| `frameIndex` | 帧索引 | int | 使用内置效果时所取用的帧编号，0取第一帧。 | frameIndex:1 |
| `frameIndexRandom` | 帧随机 | int | 随机增减索引值，用于随机使用同组内不同的图像。 | frameIndexRandom:1 |
| `stripIndex` | 图像集 | int/string | 要使用的内置图像集。不能与自定义图像一起使用。如effects 效果1对应res内文件effects.png，以此类推。<br>explode_big爆炸效果图、light_50闪光贴图、flame开火图火焰、dust灰尘贴图、smoke_black黑烟、shockwave冲击波、fire火焰图、lava_bubble岩浆泡、effects2效果2、plasma_shot等离子、shockwave_large大冲击波、explode_bits碎片、explode_big2大爆炸、explode_bits_bug虫碎片、projectiles抛射体、projectiles2抛射体2、effects3效果3 | stripIndex:shockwave |
| `Image` | 图像 | image | 要使用的自定义图像文件。不能与stripIndex一起使用。 | Image:shibaing.png |
| `imageShadow` | 阴影图像 | image | 用于自定义阴影的图像 | imageShadow:SHADOW:shibaing.png |
| `scaleTo` | 结束缩放倍数 | float | 效果结束时缩放倍数。 | scaleTo:2 |
| `scaleFrom` | 初始缩放倍数 | float | 效果初始时缩放倍数，用于效果从小到大缩放，或者反向缩放。 | scaleFrom:0.5 |
| `color` | 颜色 | color | 填16进制颜色值，给图像上叠加颜色。一般建议图像使用灰度图，然后叠加颜色。注意彩色图是无法叠加白色变白的。 | color:#FFFF0000 |
| `teamColorRatio` | 队伍色相 | float | 填0-1在图像上叠加阵营色，1为完全为阵营色。 | teamColorRatio:0.5 |
| `drawUnderUnits` | 绘制在单位下方 | bool | 将此效果绘制在单位下方。 | drawUnderUnits:true |
| `fadeInTime` | 淡入时间 | float | 设置淡入效果时间，从透明到不透明。透明度值从0%到100%。 | fadeInTime:15 |
| `fadeOut` | 淡出 | bool | 设置淡入效果时间，透明度从100%淡出到%0。把alpha设置为高于1可以延长淡出。 | fadeOut:true |
| `alpha` | 透明度 | float | 介于0-1之间。可以设置为大于1以延迟淡出效果 | alpha:1 |
| `shadow` | 阴影 | bool | true时绘制阴影。如果使用imageShadow则强制为true | shadow:true |
| `total_frames` | 动画总帧数 | int | 动画的总帧数，与图像(image)或frameIndex一起使用。 | total_frames:15 |
| `animateFrameStart` | 动画开始帧 | int | 动画从哪一帧开始,第一帧编号为0 | animateFrameStart:0 |
| `animateFrameEnd` | 动画结束帧 | int | 动画在哪一帧结束。 | animateFrameEnd:14 |
| `animateFramePingPong` | 动画帧重放 | int | 动画正序播放完毕后再倒序播放一次。 | animateFramePingPong:true |
| `animateFrameSpeed` | 动画帧速度 | time | 动画播放速度，单位位游戏帧，一般动画帧数也不高，所以设置一般为0.x | animateFrameSpeed:0.2 |
| `animateFrameSpeedRandom` | 动画帧随机速度 | time | 按此值随机更改动画速度。 | animateFrameSpeedRandom0.1 |
| `animateFrameLooping` | 动画帧循环 | bool | 默认false。当为false时,效果被移除时，动画结束 | animateFrameLooping:false |

### 动画 [animation_NAME]

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `onActions` | 动画条件 | string | 动画触发条件：移动、攻击、闲置、在建造中、建造中并将动画拉伸至建造时长、生产中、未知<br>move, attack, idle, underConstruction, underConstructionWithLinkedBuiltTime, queuedUnits、Unknown | onActions : Unknown<br>onActions : queuedUnits |
| `onActionsQueuedUnitPlayAt` | 在队列中有单位播放 | float | 当使用onAction:queueedUnits时，动画开始之前需要达到值，设置为0-1之间 | onActionsQueuedUnitPlayAt :1 |
| `blendIn` | 融入时间 | time | 与上一个动画融合时间。 | blendIn : time |
| `blendOut` | 切换融合 | time | 与下一个动画融合时间。 | blendOut : time |
| `pingPong` | 缩放效果 | bool | 结束后反向播放动画，它一般用来做生物的呼吸效果。 | pingPong:true |
| `KeyframeTimeScale` | 帧时长缩放 | float | 缩放所有关键帧时间，这有助于在不更改所有内容的情况下更快/更慢地制作动画 | KeyframeTimeScale : float |
| `arm#_[time]` | 胳膊关键帧 | list | 添加一个关键帧。用来创建多个动作的动画。 | arm1_5s: {x: 5, dir: 90 } |
| `leg#_[time]` | 腿关键帧 | list | 添加一个关键帧。用来创建多个动作的动画。 | leg1_5s: {x: 5, dir: 90 } |
| `body_[time]` | 主体关键帧 | list | 随时为主体添加关键帧。身体仅允许使用frame和scale | body_4s: {frame: 4, scale: 0.5} |
| `effect_[time]` | 效果关键帧 | list | 在播放动画时产生效果 | eg: effect_2s: {x: 0,y: 5, explode} |
| `direction_units` | 多向动画度数 | float | 播放此动画时，覆盖[graphics] animation_direction_units。多向动画度数	45个代表8个方向，90个代表4个方向的动画。 | direction_units:45 |
| `direction_strideX:` | 多向动画x向 | int | 覆盖[graphics] animation_direction_strideX，动画帧取值在方向改变时偏移。一般填0 | direction_strideX:0 |
| `direction_strideY:` | 多向动画y向 | int | 覆盖[graphics] animation_direction_strideY，动画帧在方向改变Y轴偏移偏移。与frame_height一起使用。一般填1 | direction_strideY:1 |
| `direction_starting:` | 多向动画朝向 | float | 覆盖[graphics] animation_direction_starting，第一帧的方向，取决于你的素材。 | direction_starting:90 |
| `start : int` | 开始 | int | 开始图像框。不推荐使用，用于类似此形式的动画。animation_TYPE_pingPong | animation_move_start:1 |
| `end : int` | 结束 | int | 结束图像帧。不推荐使用 | end : |
| `scale_start : float` | 缩放开始 | float | 开始规模。不推荐使用，而是使用主体关键帧。 | scale_start : |
| `scale_end : float` | 缩放结束 | float | 最终规模。不推荐使用，而是使用主体关键帧。 | scale_end : |
| `speed : float` | 速度 | float | 速度越小越快。仅效果开始，结束，scale_start，scale_end | speed : |

### 行动/动作/触发 [action_NAME] / [hiddenAction_NAME]

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `text` | 文本 | string | 界面中显示的文字 | text:柴犬 |
| `textPostFix:` | 文本动态更改 | string | 显示为后缀的文本，与textAddUnitName一起用于创建文本UI | text: [ textPostFix: ] <br>textAddUnitName: unitRef self.attachment(slot="${slotId}") |
| `text_{LANG}` | 文字多语言 | string | 界面中显示的文字，多语言 | text_zh:柴犬 |
| `description` | 描述 | string | 选中时显示的文本，用于解释其用途。 | description:柴犬翻译 |
| `description_{LANG}` | 描述 | string | 描述多语言。 | description_en:shibainu |
| `displayType` | 显示类型 | string | 行动的显示类型正常模式为none，无(绿色)、集结(白色R)、升级(蓝色U)、单位队列（绿色）、建筑(绿色)、行为(蓝色)、仅信息(灰色)、无框信息<br>none, rally, upgrade, queueUnit, building, action, infoOnly, infoOnlyNoBox | displayType:infoOnly |
| `displayRemainingStockpile` | 显示剩余库存 | bool | 显示剩余库存,显示为根据资源计算可以触发操作的次数。 | displayRemainingStockpile:true |
| `pos` | 位置 | float | 此动作在用户界面排序。 | pos:0 |
| `iconImage` | 图标 | image | 使用图像作为此动作图标。 | iconImage:shiba.png |
| `iconExtraImage` | 额外图标图像 | image | 使用图像作为此动作图标。和上一个一致,但显示更靠上。绘制在图标图像上方。对升级图标等有用 | iconExtraImage:shibaUPD.png |
| `iconExtraColor` | 额外图标颜色 | color | 将图标叠加上额外的颜色。默认为#64FFFFFF | iconExtraColor:#FFAAAAAA |
| `iconExtraIsVisible` | 额外图标显示条件 | logic boolean | 设置图标什么时候可显示。 | iconExtraIsVisible:if self.hasFlag(id=${slotid}) |
| `unitShownInUI` | UI中显示的单位 | UnitType | 使用此单位作为动作图标。 | unitShownInUI: unitRef self.transporting(slot=0)<br>unitShownInUI:shibainu |
| `setBuilt` | 设置完成度 | float | 默认为1。填0-1之间的数字，将指定单位建造完成度。比如填0.5，执行完操作后单位自身建造完成度就成了50% | setBuilt:1 |
| `guiBuildUnit` | 界面显示单位 | unit | 将action图标和鼠标指针改为指定单位，这就像你用建造者去造建筑，会受地形影响，可为action或路径点提供坐标。 | guiBuildUnit:turret_artillery |
| `textAddUnitName` | 从单元添加名称 | unitRef/unitType | 从指定单位添加名称。 | textAddUnitName:$(section.convertTo) |
| `descriptionAddFromUnit` | 从单元添加描述 | unitRef/unitType | 从指定单位添加单位描述。 | descriptionAddFromUnit:unitRef self.attachment(slot="unitSlot${slotId}") |
| `descriptionAddUnitStats:` | 从单元添加属性 | unitRef/unitType | 从指定单位添加详细信息描述，比如攻击力，攻击范围。 | descriptionAddUnitStats:unitRef self.attachment(slot="unitSlot${slotId}") |
| `unitShownInUIWithHpBar` | 单元在UI显示Hp条 | bool | 在ui中显示单位血条。默认true,仅当unitShownInUI是unitRef时使用 | unitShownInUIWithHpBar:true |
| `unitShownInUIWithProgressBar` | 单元在UI显示进度条 | bool | 在ui中显示单位进度条。默认true,仅当unitShownInUI是unitRef时使用。如果激活，则替换HP bar | unitShownInUIWithProgressBar:true |
| `price` | 价格 | resources | 此行为需要的价格，可以是多种资源或自定义资源。如果不满足则行为不可用。如果没设定资源类型则默认为资金。如果价格为0，AI可能很少甚至不会使用。 | price: credits=5, energy=5, hp=100, shield=5, ammo=1 |
| `isActive` | 可用 | LogicBoolean | 默认为true。如果为false，则会禁用操作，并在用户界面中以红色显示。 | isActive:true |
| `isVisible` | 可见 | LogicBoolean | 默认为true。如果false则从UI中隐藏并被禁用。 | isVisible:true |
| `isLocked` | 锁定 | LogicBoolean | 默认为false。如果true则禁用操作，则会显示一个锁定文本。可用作禁核或者科技树，或是条件限制。 | isLocked:true |
| `isLockedMessage` | 锁定消息 | LocaleString | 显示锁定的原因。 | isLockedMessage:你不够可爱 |
| `isLockedAlt` | 更多锁定 | LogicBoolean | 另一个原因被锁定。用于显示不同的消息。 | isLockedAlt:if not self.isFlying() |
| `isLockedAltMessage` | 更多锁定消息 | LocaleString | 显示更多锁定的原因。 | isLockedAltMessage:上天才给你施展。 |
| `isLockedAlt2` | 更多锁定2 | LogicBoolean | 另一个原因被锁定。用于显示更多锁定的原因。 | isLockedAlt2:if self.isInWater() |
| `isLockedAlt2Message` | 更多锁定消息2 | LocaleString | 显示更多锁定的原因。 | isLockedAlt2Message:水中自然要划水了~ |
| `allowMultipleInQueue` | 允许多个队列 | bool | 允许多次点击此行为形成队列，false时则只能点一次，不能累加。 | allowMultipleInQueue:true |
| `onlyOneUnitAtATime` | 一次只有一个单位 | bool | 填true时选中多个同类单位时，只有一个执行此行为。 | onlyOneUnitAtATime:true |
| `isGuiBlinking` | 界面闪烁 | LogicBoolean | 此行为在界面中闪烁。 | isGuiBlinking:true |
| `alwaysSinglePress` | 总是按一次 | bool | 点击就执行，不需要确认。默认false,不需要在手机上确认，使用canPlayerCancel: false和allowMultipleInQueue: false也隐藏队列接口。 | alwaysSinglePress |
| `isAlsoViewableByAllies` | 显示给盟友 | bool | 允许盟友玩家看到这个单位的动作，对显示其他玩家有用(例如导弹数量，收集的物品) | isAlsoViewableByAllies:false |
| `isAlsoViewableByEnemies` | 显示给敌人 | bool | 允许敌方玩家看到这个单位的动作，对显示其他玩家有用(例如导弹数量，收集的物品) | isAlsoViewableByEnemies:false |
| `extraLagHidingInUI` | 消除ui额外延迟 | bool | 用于联机，在UI中立即更新而不需要从服务器确认的等待时间。 | extraLagHidingInUI:true |
| `ai_isDisabled` | AI被禁用 | LogicBoolean | 默认为false。使用此操作停止AI使用此动作。 | ai_isDisabled:true |
| `ai_isHighPriority` | AI高优先级 | bool | AI将优先执行此动作。 | ai_isHighPriority:true |
| `ai_considerSameAsBuilding` | AI作为建筑 | building | 填建筑。考虑动作的优先级将会跟建筑物建优先级一样。 | ai_considerSameAsBuilding:BU_cq |
| `autoTriggerOnEvent` | 自动触发事件 | string | 满足此条件则自动触发。参数表：<br>创建，完成且激活，销毁，杀死任何单位，队列中单位完成，队列添加项目，队列项目取消，传送，接触目标成功，玩家指定路径，队伍变更，运输新单位，卸载或移除单位，受到伤害<br>created, completeAndActive, destroyed, killedAnyUnit, queuedUnitFinished, queueItemAdded, queueItemCancelled, teleported, touchTargetSuccess, newWaypointGivenByPlayer, teamChanged, transportingNewUnit，transportUnloadedOrRemovedUnit，tookDamage | autoTriggerOnEvent:destroyed |
| `autoTrigger` | 自动触发 | LogicBoolean | 如果为true，则立即触发此操作的效果（忽略价格，isActive，isVisible，buildSpeed等） | autoTrigger: if self.overWater() |
| `buildSpeed` | 建造速度 | time | 建造此动作所需要的时间，这个读条过程下面称之为准备以区分建造，机翻或是多个动作称之为队列。完成时的效果称为结果。 | buildSpeed:1s |
| `highPriorityQueue` | 高优先级队列 | bool | 默认为false。如果为true，则此操作将跳过队列中的所有其他低优先级操作。适用于fireTurret类动作。 | highPriorityQueue:true |
| `canPlayerCancel` | 玩家可以取消 | bool | 玩家可以取消此动作。 | canPlayerCancel:true |
| `whenBuilding_cannotMove` | 建造时无法移动 | bool | 执行操作准备时停止单位移动。适用于类似部署类动作。 | whenBuilding_cannotMove:true |
| `whenBuilding_playAnimation` | 建造时播放动画 | animation ref | 准备此动作时，播放[animation]中自定义的动画。 | whenBuilding_playAnimation:AM_shiba |
| `whenBuilding_rotateTo` | 建造时旋转 | float | 准备此动作时，将单位主体旋转到该方向 | whenBuilding_rotateTo:-180 |
| `whenBuilding_rotateTo_orBackwards` | 建造时旋转或反转 | bool | 如果为true，则当角度较小时，允许从whenBuilding_rotateTo旋转180度。 | whenBuilding_rotateTo_orBackwards:true |
| `whenBuilding_rotateTo_waitTillRotated` | 建造时需等待旋转完成 | bool | 暂停准备的行为，直到旋转完成再继续。 | whenBuilding_rotateTo_waitTillRotated:true |
| `whenBuilding_temporarilyConvertTo` | 建造时临时转换为 | unit ref | 准备此操作时临时转换为另一个单位。原始单位的操作将保留。 | whenBuilding_temporarilyConvertTo:TEM_shiba |
| `whenBuilding_temporarilyConvertTo_keepFields` | 转换时保留字段 | — | 不要在使用whenbuilding_temporaryconvertto时更改这些字段(无论是从或到)，这对setUnitStats很有用 | — |
| `whenBuilding_triggerAction` | 建造时触发动作 | action | 准备时触发另一个动作 | whenBuilding_triggerAction:ACT_shiba |
| `whenBuilding_rotateTo_aimAtActionTarget` | 建造时转向瞄准目标 | bool | 准备时转向瞄准目标,luke:测试版注意:在某些情况下是坏的 | whenBuilding_rotateTo_aimAtActionTarget:true |
| `whenBuilding_rotateTo_rotateTurretX` | 建造时转向指定炮塔 | turret ref | 准备此操作时转向指定炮塔。 | whenBuilding_rotateTo_rotateTurretX:shi |
| `spawnEffectsOnQueue` | 队列产生效果 | effect ref | 动作准备开始时产生的效果。 | spawnEffectsOnQueue:custom:shiba |
| `playSoundToPlayerOnQueue` | 队列播放声音 | sound ref | 动作准备时播放给玩家的声音。 | playSoundToPlayerOnQueue:shiba.ogg |
| `requireConditional` | 需要条件 | LogicBoolean | 如果结果为false，则跳过此操作所有结果。 | requireConditional:if not numberOfUnitsInTeam(withTag='shiba',withinRange=233,greaterThan=0) |
| `convertTo` | 转换成 | unit ref | 将你的单位转换为另一个单位。许多属性被保留。 | convertTo:SC_shiba |
| `convertTo_keepCurrentTags` | 转换时保留标签 | — | 将单位转换为另一个单位。并且保留拥有的标签。 | — |
| `convertTo_keepCurrentFields` | 转换时保留字段 | fields | 转换时不要更改这些字段，这在setUnitStats中很有用<br>(允许的字段:maxHp, maxShield, shield dregen, maxEnergy, armor, mass, shootDelayMultiplier, movespeed, maxAttackRange) | convertTo_keepCurrentFields:maxHp |
| `addEnergy` | 增加能量 | float | 为单位增加能量。需要设置了energyMax，否则不起作用。（与addResources相同：energy = X） | addEnergy:1 |
| `addResources` | 添加资源 | resources | 操作完成后，添加这些资源。 | addResources: credits=5, energy=-5, hp=-100, shield=5, ammo=1 |
| `addResourcesScaledByAIHandicaps` | 根据AI难度添加资源。 | bool | 与addResources类似，但根据AI难度级别增加或减少。比例：最简单40%、简单70%、中等100%、困难140%、很困难180%、不可能370% | addResourcesScaledByAIHandicaps:true |
| `addResourcesWithLogic` | 用逻辑添加资源 | — | 与addResources类似，但允许对资源值使用逻辑 | addResourcesWithLogic: hp = select( self.parent.energy&gt;5, 10, 20 ) |
| `setResourcesWithLogic` | 用逻辑设置资源 | — | 将目标资源设置为此值，而不是添加。小心对全局资源使用。 | setResourcesWithLogic: hp=self.parent.hp - 10, energy = self.energy / 2 |
| `deleteSelf` | 删除自身 | LogicBoolean | 删除执行此操作的单位，没有死亡效果，不执行死亡触发。 | deleteSelf:true |
| `resetCustomTimer` | 重置自定义计时器 | LogicBoolean | 重置自定义计时器，与self.customTimer() | resetCustomTimer:if self.customTimer(laterThanSeconds=5) |
| `setBodyRotation` | 设置身体旋转 | dir | 设置单位旋转度数。单位朝右为0度。因为是结果而不是准备过程，所以很突然。 | setBodyRotation:45 |
| `setUnitStats` | 设置单位状态 | fields values | 字段值。允许在不转换的情况下动态更改选定的字段数量。支持=/+=/-=，动态数学/逻辑。可以改变的领域:maxHp, hp, maxShield, shield, shield dregen, maxEnergy, energy, armor, mass, shootDelayMultiplier, shootDamageMultiplier, movespeed, maxTurnSpeed, maxAttackRange | setUnitStats: maxHp+=self.energy+100, hp+=50, shieldRegen=0.5 |
| `resetUnitStats` | 恢复单位状态 | boolean | 将setUnitStats所做的更改重置为基本值 | resetUnitStats:true |
| `setUnitMemory` | 设置单位内存 | key value pairs | 键值对。改变此单元的内存，值可以用逻辑设定。内存必须首先用defineUnitMemory定义。<br>setUnitMemory: """<br>customText=memory.customText+'hello',<br>nukeActive=true, <br>nextTarget=self.attacking.nearestUnit(withinRange=300, withTag='x', relation='enemy')<br>""" | — |
| `alsoTriggerAction` | 也执行动作 | action refs | 触发其他动作的结果。忽略行动的要求。 | alsoTriggerAction: addCredits, playSound |
| `alsoQueueAction` | 也添加进队列 | action refs | 将另一个动作添加到序列中。忽略行动的要求 | alsoQueueAction |
| `alsoTriggerOrQueueActionConditional` | 也执行队列或需执行条件 | LogicBoolean | 将此操作添加到序列。如果条件不满足(false)则忽略alsoQueueAction。默认true. | alsoTriggerOrQueueActionConditional:if not self.isFlying() |
| `playSoundAtUnit` | 播放声音至单位 | sound ref | 动作结束时在当前位置播放声音。 | playSoundAtUnit:shiba.ogg |
| `playSoundGlobally` | 播放声音至全图 | sound ref | 播放全局声音，所有玩家都能听到。 | playSoundGlobally:shiba.ogg:0.5 |
| `playSoundToPlayer` | 播放声音至玩家 | sound ref | 播放声音，只有自己能听到。 | playSoundToPlayer:shiba.ogg:999 |
| `fireTurretXAtGround` | 指定攻击地面炮塔 | turret ref | 使用此炮塔攻击玩家所指定的地面。 | fireTurretXAtGround: nukeSilo |
| `fireTurretXAtGround_withOffset` | 指定攻击地面坐标 | point | 攻击指定坐标所在地面，不需要手动选择， | fireTurretXAtGround_withOffset: 0,0 |
| `fireTurretXAtGround_withProjectile` | 指定攻击地面抛射体 | projectile ref | 设定使用的抛射体，如果不设置则为炮塔默认的抛射体。 | fireTurretXAtGround_withProjectile:PRO_1 |
| `fireTurretXAtGround_withTarget` | 指定攻击目标 | unitref | 炮塔瞄准指示的单位或标记的位置发射 | — |
| `fireTurretXAtGround_count` | 指定攻击地面数量 | int | 设置发射的抛射体数量，默认为1 | fireTurretXAtGround_count:9 |
| `fireTurretXAtGround_onlyOverPassableTileOf` | 指定攻击地面类型 | string | 设置手动选择的地面需要满足这种运动方式。列表：无，陆地，建筑，空军，水。两栖，跨悬崖，跨悬崖和度水。<br>NONE LAND BUILDING AIR WATER HOVER OVER_CLIFF OVER_CLIFF_WATER | fireTurretXAtGround_onlyOverPassableTileOf:LAND |
| `spawnUnits` | 产生单位 | — | 产生指定单位，可用是多种。 | eg: spawnUnits: heavyTank, tank*5, hoverTank(offsetX=10) |
| `spawnEffects` | 产生效果 | effect ref | 产生指定效果 | spawnEffects:custom:shiba |
| `produceUnits` | 生产单位 | units | 类似spawnUnits，但是单位像正常生产一样，并获得路径的移动。1.13只对非建筑物刷的单位有效。 | produceUnits:bigshibainu |
| `offsetSelfAbsolute:` | 自身位置偏移 | int list | 使用时将修改单位当前位置，以单位为中心的绝对坐标。 | offsetSelfAbsolute: 0, 0, 40 [x,y,height] |
| `addUnitsIntoTransport` | 添加单位到载具 | unit list | 将单位添加到运输槽中，在添加之前会检查空间是否够。 | addUnitsIntoTransport: tank*3, heavyTank |
| `deleteNumUnitsFromTransport` | 从载具中删除单位数 | int | 从载具中删除指定数量单位。 | deleteNumUnitsFromTransport:3 |
| `deleteNumUnitsFromTransport_onlyWithTags` | 从载具删除带标签单位 | string | 从载具中删除具有此标签的指定数量单位。 | deleteNumUnitsFromTransport_onlyWithTags:cat |
| `startUnloadingTransport` | 开始卸载单位 | bool | 开始卸载单位 | startUnloadingTransport:true |
| `forceUnloadTransportNow` | 强制卸载单位 | bool | 立即强制卸载单位 | forceUnloadTransportNow:true |
| `forceUnloadTransportNow_onlyOnSlot` | 强制卸载指定槽位单位 | int | 强制卸载指定槽位单位 | forceUnloadTransportNow_onlyOnSlot:1 |
| `clearAllWaypoints` | 清除所有路径点 | bool | 清除当前所有路径。 | clearAllWaypoints:true |
| `clearActiveWaypoint` | 清除当前路径点 | bool | 清除当前路径，也就是停止当前动作，执行下一个路径点。 | clearActiveWaypoint:true |
| `addWaypoint_type` | 添加路径点动作类型 | type | 添加的路径点类型。值列表：移动，移动攻击，防守，进入载具，主动装载，攻击，回收，维修，靠近目标，建造，跟随，被动。<br>move, attackMove, guard, loadInto, loadUp, attack, reclaim, repair, touchTarget, build, follow，setPassiveTarget | addWaypoint_type:move |
| `addWaypoint_unitType` | 添加路径点单位类型 | building | 用于让当前单位去建造指定单位。仅用于addWaypoint_type:build | addWaypoint_unitType:BU_shiba |
| `addWaypoint_prepend` | 添加路径点序列位置 | bool | 添加到路径点的开头或结尾 | addWaypoint_prepend:true |
| `addWaypoint_triggerActionIfFailed` | 添加路径点失败触发 | actions | 如果target_nearestUnit找不到匹配项，因此无法添加路径点，则触发此操作 | addWaypoint_triggerActionIfFailed:act_fail |
| `addWaypoint_triggerActionIfMatched` | 添加路径点匹配触发 | actions | 如果操作添加的路径点是有效的，则执行指定操作。 | addWaypoint_triggerActionIfMatched:act_suc |
| `addWaypoint_maxTime` | 添加路径点检索时间 | time | 如果此路径点这么久还无法执行完成，则取消。 | addWaypoint_maxTime:10s |
| `addWaypoint_target_nearestUnit_tagged` | 添加路径点检索标签 | tags | 添加的路径点目标为靠近有此标签的单位。 | addWaypoint_target_nearestUnit_tagged:tag_shiba |
| `addWaypoint_target_nearestUnit_team` | 添加路径点靠近队伍 | relation | 添加的路径点目标需要的所属方：己方\|中立\|盟友\|敌人\|任何，own\|neutral\|ally\|enemy\|any | addWaypoint_target_nearestUnit_team:own |
| `addWaypoint_target_nearestUnit_maxRange` | 添加路径点检索范围 | float | 添加的路径点靠近某目标时考虑的最大范围。 | addWaypoint_target_nearestUnit_maxRange:999 |
| `addWaypoint_target_mapMustBeReachable` | 添加路径点路径可达 | bool | 添加的路径点靠近某目标时必须是有可到达路径的。 | addWaypoint_target_mapMustBeReachable:true |
| `addWaypoint_target_fromReference` | 添加路径点来自参考 | unit ref | 添加路径点来自单位信息引用。 | addWaypoint_target_fromReference: self.memory.lastDock |
| `addWaypoint_position_offsetFromSelf` | 添加路径点坐标偏移 | point | 添加的路径点相对于自身偏移的坐标。 | addWaypoint_position_offsetFromSelf:10,10 |
| `addWaypoint_position_fromAction` | 添加路径点动作坐标 | bool | 将当前动作指定的坐标添加进路径序列中。 | addWaypoint_position_fromAction:true |
| `addWaypoint_position_randomOffsetFromSelf` | 添加路径点随机偏移 | int s | 添加坐标进路径点时的随机值。 | addWaypoint_position_randomOffsetFromSelf:5,5 |
| `addWaypoint_position_relativeOffsetFromSelf` | 添加路径点相对偏移 | int s | 添加路径点位置相对自身偏移量。 | addWaypoint_position_relativeOffsetFromSelf:10,10 |
| `addWaypoint_target_randomUnit_tagged` | 添加指定标签的随机单位 | unit | 添加路径点单位为指定标签的随机单位 | addWaypoint_target_randomUnit_tagged:shibaInu |
| `addWaypoint_target_randomUnit_team` | 添加指定队伍的随机单位 | string | 添加路径点单位为指定队伍的随机单位 | addWaypoint_target_randomUnit_team:own |
| `addWaypoint_target_randomUnit_maxRange` | 添加指定范围的随机单位 | int | 添加路径点单位为指定范围的随机单位 | addWaypoint_target_randomUnit_maxRange:999 |
| `addAllActionCooldownsTime` | 增加所有动作冷却时间 | time | 增加所有action的冷却时间。 | addAllActionCooldownsTime:10s |
| `addActionCooldownTime` | 增加动作冷却时间 | time | 增加动作冷却时间，制作先充能再使用的action更加容易了。 | addActionCooldownTime:10s |
| `addActionCooldownApplyToActions` | 添加指定动作冷却时间 | action ids | action id，设置addActionCooldownTime的目标。默认情况下是当前操作本身。 | addActionCooldownApplyToActions: |
| `clearAllActionCooldowns` | 清除所有动作冷却时间 | bool | 清除所有动作冷却时间，使其立即可用。 | clearAllActionCooldowns:true |
| `playAnimation` | 播放动画 | animation ref | 播放[animation_xx]类型动画。 | playAnimation:shiba |
| `playAnimationIfNotPlaying` | 播放动画限制 | bool | 如果该动画已经在播放，就不再播放动画。 | playAnimationIfNotPlaying:true |
| `finishPlayingLastAnimation` | 完成最会动画 | bool | 完成最后一个动画，包括融合 | finishPlayingLastAnimation:true |
| `stopLastAnimation` | 停止最后动画 | bool | 停止最后一个动画，跳过融合 | stopLastAnimation:true |
| `switchToNeutralTeam` | 切换至中立队伍 | boolean | 将队伍更改为中立。该队伍与其他所有队伍结盟。除非使用[core]stayNeutral:true，否则它将被附近的单位捕获。 | switchToNeutralTeam:true |
| `switchToAggressiveTeam` | 切换至侵略性队伍 | boolean | 将此单位队伍更改为侵略性的内置队伍。不能被其它单位捕获。 | switchToAggressiveTeam:true |
| `switchtoteam` | 切换至特定队伍 | logicnumber | 切换到小队id。从0开始。(中立-1，敌对中立-2) | switchtoteam:-1 |
| `takeResources` | 提取资源 | customPrice | 提取资源，至少写一种资源。 | takeResources: hp=5, gold=10 |
| `takeResources_includeUnitsInTransport` | 提取资源包括载具内 | bool | 提取资源，包括载具内单位。 | takeResources_includeUnitsInTransport:true |
| `takeResources_includeParent` | 提取资源包括父单位或载具 | bool | 提取资源，包括父单位和运输载具。 | takeResources_includeParent:true |
| `takeResources_includeReference` | 提取资源包括引用 | unit ref | 提取资源包括指定单位。 | [action]takeResources_includeReference: self.lastDamagedBy |
| `takeResources_includeUnitsWithinRange` | 提取资源范围 | float | 提取资源，在此范围内。 | takeResources_includeUnitsWithinRange:350 |
| `takeResources_includeUnitsWithinRange_team` | 提取资源队伍 | TeamRelation | 提取在此范围内队伍的资源。与“includeUnitsWithinRange”一起使用，默认为own。可以是：<br>己方\|中立\|盟友\|任何\|除自己外盟友，own\|neutral\|ally\|enemy\|any\|allyNotOwn | takeResources_includeUnitsWithinRange_team:own |
| `takeResources_excludeUnitsWithoutTags` | 提取资源标签 | tags | 提取资源，但排除没有此标签的单位。 | takeResources_excludeUnitsWithoutTags:TAG_shiba |
| `takeResources_excludeUnitsWithTheseResources` | 提取资源排除资源 | customPrice | 提取资源，不包括拥有这些资源的单位。 | takeResources_excludeUnitsWithTheseResources:CP_shiba |
| `takeResources_excludeUnitsWithoutAllResources` | 提取资源排除不足 | bool | 提取资源，排除缺乏资源者。默认为true. | takeResources_excludeUnitsWithoutAllResources:true |
| `takeResources_triggerActionIfAnyCollected` | 提取资源成功触发 | action refs | 如果有任何收集，则触发动作。 | takeResources_triggerActionIfAnyCollected:ACT_shiba |
| `takeResources_triggerActionIfNoneCollected` | 提取资源失败触发 | action refs | 如果没有收集，则触发操作。 | takeResources_triggerActionIfNoneCollected:act_shibainu |
| `takeResources_discardCollected` | 提取资源删除 | bool | 从目标中获取资源，但不向自身添加也就是删除。 | takeResources_discardCollected:true |
| `takeResources_keepResourcesOnTarget` | 提取资源克隆 | bool | 不从目标添加或删除资源。但克隆资源。与takeResources_discardCollected和takeResources_triggerActionIfAnyCollected一起使用以创建资源检测器。 | takeResources_keepResourcesOnTarget:true |
| `takeResources_maxUnits` | 提取资源目标量 | int | 最多从多少单位提取资源，默认为1。 | takeResources_maxUnits:1 |
| `takeResources_directTransferStoppingAtZero` | 提取资源直接转换至零 | bool | 提取资源直接转换至0,用于完全转换。如果目标上的资源少于转帐金额，则只有剩余的资源将被转帐。不支持使用其他一些takeResources_*代码 | takeResources_directTransferStoppingAtZero:true |
| `takeResources_excludeUnitsWithoutCustomTarget1EqualTo` | 提取资源没有自定义目标为 | — | — | — |
| `takeResources_saveFirstUnitToCustomTarget1` | 提取资源保存第一个单元自定义目标1 | — | — | — |
| `takeResources_saveFirstUnitToCustomTarget2` | 提取资源保存第一个单元自定义目标2 | — | — | — |
| `convertResource_from` | 转换资源来源 | customResource | 将此资源转换资源为别的资源。 | convertResource_from:SP_cat |
| `convertResource_to` | 转换资源至 | customResource | 将资源转后为此资源，要提供的自定义资源的名称 | convertResource_to:SP_shiba |
| `convertResource_minAmount` | 转换资源至少 | int | 如果来源中资源小于该数量，则跳过。默认为0。在大多数情况下可能不需要。 | convertResource_minAmount:0 |
| `convertResource_maxAmount` | 转换资源至多 | int | “来源资源”和“转换后资源”之间的最大转化量 | convertResource_maxAmount:999 |
| `convertResource_multiplyAmountBy` | 转换资源倍率 | float | 资源转换倍率，不影响提取的数量。默认值为1。 | convertResource_multiplyAmountBy:0.1 |
| `resourceAmount` | 资源类型 | customResource | 自定义资源的名称，使用以下3个键进行设置。所有键都是可选的，可以一起使用。 | resourceAmount:SP_cat |
| `resourceAmount_setValue` | 资源类型设置数值 | float | 设置此资源的绝对值，忽略资源的当前值。默认忽略。 | resourceAmount_setValue:99 |
| `resourceAmount_addOtherResource` | 资源类型添加至 | customResource | 添加到其中的另一个自定义资源的名称。可以不使用resourceAmount_setValue，只是添加资源。或者使用resourceAmount_setValue:0复制一个资源值。 | resourceAmount_addOtherResource:SP_shiba |
| `resourceAmount_multiplyBy` | 资源类型乘数 | float | 默认值为1。将当前资源值乘上此值。 | resourceAmount_multiplyBy:1 |
| `attachments_addNewUnits` | 附属添加单位 | unit | 添加单位作为其子单位，需要定义附属位置。 | attachments_addNewUnits:shiba |
| `attachments_deleteNumUnits` | 附属删除单位数 | int | 删除单位数量 | attachments_deleteNumUnits:1 |
| `attachments_onlyOnSlots` | 附属添加于槽位 | string | 只将附属物添加于特定的槽位 | attachments_onlyOnSlots:SL_shiba |
| `disconnectFromParent` | 脱离父单位 | bool | 用于子单位脱离父单位 | disconnectFromParent:true |
| `attachments_unload` | 卸载附属 | bool | 卸载所有附属。可以与attachments_onlyonslot一起使用。与运输单位卸载相同 | attachments_unload:true |
| `attachments_disconnect` | 附属断开连接 | bool | 断开所有现在所在位置的附属。可以与attachments_onlyonslot一起使用。 | attachments_disconnect:true |
| `temporarilyAddTags` | 临时标签添加 | tags | 将标签添加到单位，直到转换或重置。 | temporarilyAddTags:TEM_PD_shiba |
| `temporarilyRemoveTags` | 临时标签删除 | tags | 从单位上删除标签，直到将其转换或重置。 | temporarilyRemoveTags:TEM_PD_shiba |
| `resetToDefaultTags` | 标签重置 | bool | 重置为默认标签。 | resetToDefaultTags:true |
| `addGlobalTeamTags` | 添加全局标签 | tags | 为玩家的团队添加此全局标签。与self.globalTeamTags()一起使用可创建解锁和升级。 | addGlobalTeamTags:TEM_UP_shiba |
| `removeGlobalTeamTags` | 移除全局标签 | tags | 从玩家队伍中删除此全局标签。 | removeGlobalTeamTags:TEM_UP_shiba |
| `showMessageToPlayer` | 发送消息至玩家 | string | 向玩家个人发送信息。自己发给自己。 | showMessageToPlayer:对面傻蛋，你看不到！ |
| `showMessageToPlayer_{LANG}` | 发送消息至玩家 | — | 向玩家个人发送信息。自己发给自己。多语言版。注意:这种格式是支持几乎所有字符串显示给玩家，即使当引用不显示它 | showMessageToPlayer_es:text test shiba<br>showMessageToPlayer_zh:文本测试柴犬 |
| `showMessageToAllPlayers` | 发送消息至所有 | string | 向所有玩家发送消息。 | showMessageToAllPlayers:对面傻猫，队友说是不是？ |
| `showMessageToAllEnemyPlayers` | 发送消息给所有敌人 | string | 发送消息给所有敌人。 | showMessageToAllEnemyPlayers:我投靠，收不？ |
| `showQuickWarLogToPlayer` | 发送战争快报至玩家 | string | 向玩家个人发送战争快报。（在左下角） | showQuickWarLogToPlayer:对面制杖，你看不到。 |
| `showQuickWarLogToAllPlayers` | 发送战争快报至所有 | string | 向所有玩家发送战争快报。（在左下角） | showQuickWarLogToAllPlayers:这是单位全局嘲讽。 |
| `debugMessage` | 排错信息 | bool | 仅在启用调试模式的沙箱中显示。 | debugMessage:true |
| `globalMessage_textColor` | 信息颜色,j记错了 | color | — | — |
| `刷兵` | — | — | Spawn units line | — |
| `spawnUnits` | 产生单位 | unitlist | 用于action刷兵，大多数单位的生成键都支持多个单位且带有参数。注意：与spawnUnit不能混用spawnUnit用于抛射体。 | spawnUnits:crates*10(neutralTeam=true), tank(spawnChance=0.5) |
| `neutralTeam` | 中立 | bool | 生成这个单位归属于中立队伍而不是所属玩家。 | spawnUnits:cat(neutralTeam=true) |
| `setToTeamOfLastAttacker` | 所属攻击者 | bool | 生成单位归属于攻击者。（在[core] unitsSpawnedOnDeath上有用） | spawnUnits:cat(setToTeamOfLastAttacker=true) |
| `spawnChance` | 产生几率 | float | 生成这个单位几率。 默认为1。 | spawnUnits:cat(spawnChance=0.5) |
| `spawnSource` | 产生源 | unit ref | 改变产生地点和产生单位的队伍到这个单位参考。 | [action]spawnUnits: tank(spawnSource=memory.lastLocation) |
| `maxSpawnLimit` | 最大生成数量 | int | 与spawnChance一起使用时，总共可以产生的最大单位数。 | spawnUnits:treeA(spawnChance=0.5, maxSpawnLimit=1) |
| `gridAlign` | 对齐网格 | bool | 将生成位置与网格对齐，对建筑物有用 | spawnUnits:cat(gridAlign=true, skipIfOverlapping=true) |
| `skipIfOverlapping` | 跳过条件 | bool | 如果在无效的位置忽略单位生成。 例如基于LAND的单位不会产生在水中。 | spawnUnits:cat(gridAlign=true, skipIfOverlapping=true) |
| `offsetX` | X偏移 | float | 生成单位位置X偏移量，单位像素 | spawnUnits:cat(offsetX=10,offsetY=10) |
| `offsetY` | Y偏移 | float | 生成单位位置Y偏移量 | spawnUnits:cat(offsetX=10,offsetY=10) |
| `offsetRandomX` | X随机偏移 | float | 生成单位位置X随机偏移量 | spawnUnits:cat(offsetRandomX=10,offsetRandomY=10) |
| `offsetRandomY` | Y随机偏移 | float | 生成单位位置Y随机偏移量 | spawnUnits:cat(offsetRandomX=10,offsetRandomY=10) |
| `offsetRandomDir` | 角度随机偏移 | dir | 生成单位时角度随机偏移量 | spawnUnits:cat(offsetRandomDir=10) |
| `offsetHeight` | 高度偏移 | int | 生成此单位的高度偏移量。 | spawnUnits:cat(offsetRandomDir=10) |
| `offsetDir` | 角度偏移 | dir | 生成单位时角度偏移量。单位度。 | spawnUnits:cat(offsetHeight=10) |
| `addResources` | 增加资源 | customResource | 给生成单位这些资源，可用于设置触发动作的标志 | spawnUnits:crates(addResource=gold:30\|stone:10, spawnChance=0.5) |
| `transportedUnitsToTransfer` | 载员至载具 | int | 将指定数量的单元放入刷出的单元的运输槽位中。 | spawnUnits:transporter(transportedUnitsToTransfer=5) |
| `copyWaypointsFrom` | 复制路径来自 | unit ref | 复制目标上的所有路径点到创建的单位。 | spawnUnits: tank(copyWaypointsFrom=self) |
| `alwayStartDirAtZero` | 朝向总是零度 | bool | 刷出的单位朝向总是设置为零度。即朝右。 | spawnUnits:wolf(alwayStartDirAtZero=true) |
| `刷弹` | — | — | Spawn Projectiles line | — |
| `spawnChance` | 产生机会 | float | 抛射体产生几率，默认为1 | spawnProjectilesOnCreate:1(spawnChance=0.5) |
| `maxSpawnLimit` | 最大产生限制 | int | 抛射体的最大产生数量 | spawnProjectilesOnCreate:1(maxSpawnLimit=4) |
| `recursionLimit` | 递归限制 | int | 用于限制抛射体刷抛射体自身的上限,而不会产生死循环。这对自动生成很有用，因为不会无限生成，有利于链条爆炸 | spawnProjectilesOnCreate:1(recursionLimit=5) |
| `offsetX` | 偏移量x | float | 刷出的抛射体的x轴偏移量 | spawnProjectilesOnCreate:1(offsetX=10) |
| `offsetY` | 偏移量y | float | 刷出的抛射体的y轴偏移量 | spawnProjectilesOnCreate:1(offsetY=11) |
| `offsetRandomX` | 偏移随机X | float | 刷出的抛射体的x轴的随机偏移量 | spawnProjectilesOnCreate:1(offsetRandomX=12) |
| `offsetRandomY` | 偏移随机Y | float | 刷出的抛射体的y轴的随机偏移量 | spawnProjectilesOnCreate:1(offsetRandomY=13) |
| `offsetRandomXY` | 偏移随机XY | float | 刷出的抛射体在两个方向的偏移随机偏移，使真正的在一个区域随机化。 | spawnProjectilesOnCreate:1(offsetRandomXY=14) |
| `offsetHeight` | 偏移高度 | float | 刷出的抛射体的z轴也就是高度偏移 | spawnProjectilesOnCreate:1(offsetHeight=15) |
| `offsetDir` | 偏移角度 | float | 刷出的抛射体的角度偏移 | spawnProjectilesOnCreate:1(offsetDir=16) |
| `offsetRandomDir` | 偏移随机角度 | float | 刷出的抛射体的角度随机偏移量 | spawnProjectilesOnCreate:1(offsetRandomDir=17) |
| `xOffsetRelative` | x相对偏移 | float | 刷出的抛射体的x轴的相对偏移量 | spawnProjectilesOnCreate:1(xOffsetRelative=19) |
| `yOffsetRelative` | y相对偏移 | float | 刷出的抛射体的y轴的相对偏移量 | spawnProjectilesOnCreate:1(yOffsetRelative=20) |
| `true` | 是 | — | 满足/是/对/为真/1，不建议使用1或0，不是所有代码都支持。 | — |
| `false` | 非 | — | 不满足/非/错/假/0 | — |
| `if` | 如果 | — | 所有逻辑布尔值使用if开始，除非仅使用true/false | — |
| `and` | 和 | — | 需要and两边条件都满足执行。 | if self.isInWater() and self.energy(greaterThan=1) |
| `or` | 或者 | — | or两边条件满足一个即可执行。 | if (self.energy(greaterThan=1) or self.ammo(greaterThan=1)) and self.isFlying() |
| `not` | 非 | — | 将逻辑结果取反。 | if not self.isOverLiquid() |
| `<` | 小于 | bool | 如果左边的数字较小则返回真 | — |
| `>` | 大于 | bool | 如果右侧的数字较小则返回真 | — |
| `<=` | 小于等于 | bool | 如果左边的数字小于或等于右边，则返回真 | — |
| `>=` | 大于等于 | bool | 如果右侧的数字小于或等于右边，则返回真 | — |
| `==` | 判断等于 | bool | 如果两边的数字、单位、字符串、布尔值相同，则返回真 | — |
| `!=` | 不等于 | bool | 如果两边的数字、单位、字符串、布尔值不同，则返回真 | — |
| `+` | 加 | same type | 添加两个数字或连接两个字符串 | — |
| `-` | 减 | same type | 两个数字相减 | — |
| `/` | 乘 | same type | 两个数字相除 | — |
| `*` | 乘 | same type | 两个数相乘 | — |
| `%` | 求余 | same type | 将两个数字相除并返回余数 | — |
| `self.isUnderwater()` | 自身在水下 | bool | 单位在水下，深水单位如潜艇。 | if self.isUnderwater() |
| `self.isAtGroundHeight()` | 自身在地面高度 | bool | 单位在地面,触发范围是-1~4，如果你单位高度在不断变化时超过此值的话，此条不一定触发，因为铁锈执行频率默认是1s.<br>等同于self.gound()或self.ground() | if self.isAtGroundHeight() |
| `self.isFlying()` | 自身在天上 | bool | 如果单位在天上飞行，则执行。 | if self.isFlying() |
| `self.isMoving()` | 自身在移动 | bool | 如果自身在移动则执行。 | if self.isMoving() |
| `self.isAtTopSpeed()` | 自身到最高速度 | bool | 如果到达最高速度则执行。等同self.maxspeed() | if self.isAtTopSpeed() |
| `self.isInWater()` | 自身在水中 | bool | 如果自身在水中则执行。等同于self.inwater()。 | if self.isInWater() |
| `self.isOverwater()` | 自身在水上 | bool | 如果自身投影在水面这种地形则执行。 | if self.isOverwater() |
| `self.isOverLiquid()` | 自身在液体上 | bool | 如果自身在液体则执行。岩浆算为液体。 | if self.isOverLiquid() |
| `self.isOverClift()` | 自身在悬崖上 | bool | 如果自身在悬崖上则执行。等同self.isOverCliff() | if self.isOverClift() |
| `self.isOverPassableTile()` | 自身在地块类型上 | bool | 如果自身在这类通行地块上则执行，类型：无、陆地、建筑、空中、水面、两栖、跨悬崖、跨水和悬崖<br>NONE、LAND、BUILDING、AIR、WATER、HOVER、OVER_CLIFF、OVER_CLIFF_WATER | if self.isOverPassableTile(type="WATER") |
| `self.isOverOpenLand()` | 自身在开阔地带 | bool | 如果自身在开阔地带则执行。self.isOverPassableTile（type ='LAND'）的快捷方式 | if self.isOverOpenLand() |
| `self.height()` | 自身高度 | — | 如果自身在特定高度则执行。(参数:greaterThan,lessThan,equalTo,empty,full)参数，超过，少于，等于，空，满) | if self.height(lessThan=50) |
| `self.hasResources()` | 自身有资源 | — | 可以检查多种资源（所有价格参数） | if self.hasResources(credits=5000) |
| `self.resource()` | 自身资源 | — | 检查单个资源条件。（参数：greaterThan,lessThan,equalTo）参数，超过，少于，等于 | if self.resource(type="NAMMO",greaterThan=35) |
| `self.resource.RESOURCE_TYPE` | 自身资源类型 | — | 快捷方式：self.resource(type='RESOURCE_TYPE') | addResourcesWithLogic: hp += self.resource.gold |
| `self.isResourceLargerThan` | 自身资源大于 | — | 比较两个资源，注意，multiplyTargetBy不造成资源改变。(参数：来源，比较目标，超过，乘数 source=x, compareTarget=x, byMoreThan=x, multiplyTargetBy=x) | — |
| `self.hp()` | 自身血量 | — | 自身血量条件。(参数:greaterThan,lessThan,equalTo,empty,full)参数，超过，少于，等于，空，满 | if self.hp(lessThan=100) |
| `self.ammo()` | 自身弹药 | — | 自身弹药条件。(参数:greaterThan,lessThan,equalTo,empty,full)参数，超过，少于，等于，空，满 | if self.ammo(lessThan=100) |
| `self.isAmmoEmpty()` | 自身弹药空 | — | 自身弹药为空。self.ammo(empty=true)的快捷方式 | if self.ammoIncludingQueued(lessThan=12) |
| `self.ammoIncludingQueued()` | 自身弹药包括队列 | — | 自身弹药数量，包括还在队列中的。(参数:greaterThan,lessThan,equalTo,empty,full)参数：大于，小于，等于，空，满 | if self.ammoIncludingQueued(lessThan=12) |
| `self.energy()` | 自身能量 | — | 自身能量数值。(参数:greaterThan,lessThan,equalTo,empty,full)参数，超过，少于，等于，空，满 | if self.energy(empty=true) |
| `self.energyIncludingQueued()` | 自身能量包括队列 | — | 自身能量数值，包括还在队列中的。(参数:greaterThan,lessThan,equalTo,empty,full)参数：大于，小于，等于，空，满 | if self.energyIncludingQueued(lessThan=12) |
| `self.isEnergyFull()` | 自身护盾满 | — | 自身能量为满。self.energy(full=true)的快捷方式 | if self.isEnergyFull() |
| `self.isEnergyEmpty()` | 自身护盾空 | — | 自身能量为空。self.energy(empty=true)的快捷方式。 | if self.isEnergyEmpty() |
| `self.shield()` | 自身护盾 | — | 自身护盾数值。(参数:greaterThan,lessThan,equalTo,empty,full)参数：大于，小于，等于，空，满 | if self.shield(greaterThan=233) |
| `self.kills()` | 自身杀敌数 | — | 自身杀敌数量。(参数:greaterThan,lessThan,equalTo)（参数：大于，小于，等于） | if self.kills(greaterThan=99) |
| `self.queueSize()` | 自身队列量 | — | 自身队列数量。(参数:greaterThan,lessThan,equalTo,empty,full)参数：大于，小于，等于，空，满 | if self.queueSize(greaterThan=2) |
| `self.teamId()` | 自身队伍id | int | 返回单位或标记的团队 ID。 从0开始。 | — |
| `self.x(), self.y(), self.z()` | 自身坐标分量 | float | 返回单位的坐标分量 | — |
| `self.dir()` | 自身角度 | float | 返回单位的方向 | — |
| `self.priceCredits()` | 自身资源价格 | — | 返回单位的资源价格 | — |
| `self.hasFlag()` | 自身有标志 | — | 自身拥有标志。可用通过增加资源和价格修改。（参数：id = 0-31），使用addResources在action中更改此vaule | if self.hasFlag(id=10) |
| `self.tags()` | 自身有标签 | — | 自身拥有标签。等同self.hasTags() | if not self.tags(includes='TAG_shiba') |
| `self.globalTeamTags()` | 有全局标签 | — | 有全局标签，(parameters: includes)参数:包括 | if self.globalTeamTags(includes="GLBTAG_shiba") |
| `self.transportingCount()` | 自身运输数量 | — | 载具运输单位数量(parameters: greaterThan, lessThan,equalTo,empty)（参数：大于，小于，等于，为空） | if self.transportingCount(greaterThan=1) |
| `self.numberOfAttachedUnits()` | 自身有子单位 | — | 自身有子单位数量。（withTag,greaterThan,lessThan,equalTo）参数:标签，大于、小于、等于 | if self.numberOfAttachedUnits(withTag=ANM_cat',lessThan=1) |
| `self.isAttacking()` | 自身在攻击 | — | 单位正在攻击。 | if self.isAttacking() |
| `self.hasActiveWaypoint()` | 自身有活动的路径点 | — | 单位当前活动的路径点为此类型。类型=路径点类型。（[type = WAYPOINT_TYPE]） | if self.hasActiveWaypoint(type='touchTarget') |
| `self.transportingUnitWithTags()` | 自身运输单位有标签 | — | 自身运输单位有标签(parameters: includes)参数:包括 | if self.transportingUnitWithTags(includes='human') |
| `self.hasParent()` | 自身有父单位 | — | 用于子单位和载员逻辑。有父单位时执行。可选参数:需要标签。withTag ="unit" | if self.hasParent() |
| `self.hasTakenDamage()` | 受到伤害 | — | 单位受到伤害。参数：几秒内，几秒后。(parameters:withinSeconds=X,laterThanSeconds=X) | if self.hasTakenDamage(withinSeconds=1) |
| `self.timeAlive()` | 存活时间 | — | 单位存活时间。参数：几秒内，几秒后。(parameters:withinSeconds=X,laterThanSeconds=X) | if self.timeAlive(laterThanSeconds=10) |
| `self.lastConverted()` | 最后转换时间 | — | 单位最后转换时间。参数：几秒内，几秒后。(parameters:withinSeconds=X,laterThanSeconds=X) | if self.lastConverted(laterThanSeconds=10) |
| `self.customTimer()` | 自身自定义计时器 | — | 自身自定义计时器。参数：几秒内，几秒后。(parameters:withinSeconds=X,laterThanSeconds=X) | if self.customTimer(laterThanSeconds=99) |
| `self.isOnNeutralTeam()` | 自身在中立队伍 | — | 自身在中立队伍。 | if self.isOnNeutralTeam() |
| `numberOfUnitsInTeam()` | 队伍中此单位数量 | — | 玩家自身拥有此单位数量。(参数:withTag,greaterThan,lessThan,withinRange,incompleteBuildings,factoryQueue)<br>参数：标签，超过，少于，范围，建造中，队列中 | if numberOfUnitsInTeam(withTag='techUnlockBuilding', greaterThan=0) |
| `self.numberOfUnitsInAllyNotOwnTeam()` | 盟友有此单位数量 | — | 盟友拥有此单位的数量。(参数:withTag,greaterThan,lessThan,withinRange,incompleteBuildings,factoryQueue) | if self.numberOfUnitsInAllyNotOwnTeam(withTag="cat",greaterThan=0,withinrange=99) |
| `numberOfUnitsInEnemyTeam()` | 敌人有此单位数量 | — | 敌人拥有此单位的数量。(参数:withTag,greaterThan,lessThan,withinRange,incompleteBuildings,factoryQueue) | if numberOfUnitsInEnemyTeam(withTag="cat",greaterThan=0,withinrange=99) |
| `numberOfUnitsInNeutralTeam()` | 中立有此单位数量 | — | 中立队伍拥有此单位数量。(参数:withTag,greaterThan,lessThan,withinRange,incompleteBuildings,factoryQueue) | if numberOfUnitsInNeutralTeam(withTag="cat",greaterThan=0,withinrange=99) |
| `numberOfUnitsInAggressiveTeam()` | 敌对中立拥有此单位数量 | — | 特殊的“对所有人都有侵略性”的队伍,这与numberOfUnitsInEnemyTeam不同.(参数:withTag, greaterThan, lessThan, withinRange, incompleteBuildings, factoryQueue | if numberOfUnitsInAggressiveTeam() |
| `self.hasUnitInTeam()` | 自身队伍有单位 | — | 自身队伍拥有此单位数量。(参数:withTag，intraRange，incompleteBuildings，factoryQueue)numberOfUnitsInTeam的别名 | if self.hasUnitInTeam(withTag="tech") |
| `self.noUnitInTeam()` | 自身队伍无单位 | — | 自身队伍单位数量不满足。(参数:withTag，intraRange，incompleteBuildings，factoryQueue)numberOfUnitsInTeam的别名 | if self.noUnitInTeam(withTag="tech") |
| `self.isControlledByAI()` | 自身属于AI控制 | — | 单位归属于AI所属方控制。 | if self.isControlledByAI() |
| `self.readUnitMemory()` | 读取单位内存 | any type | (name:string, type:string{boolean,unit,float,string}, [default]) | if parent.readUnitMemory('boostTarget', type='unit') == self |
| `thisActionTarget` | 当前动作目标 | unit / marker | 当前目标或定位的位置。<br>fireTurretXAtGround: mainGun (thisActionTarget==Marker with ground location)<br>alsoTriggerAction: x (thisActionTarget==Same as original action)<br>[turret]onShoot_triggerActions: x  (thisActionTarget==Target that was shot at)<br>takeResources_triggerActionIfAnyCollected: x (thisActionTarget==Target with resources)<br>addWaypoint_triggerActionIfMatched: x (thisActionTarget == Marker for move/Target for attack, etc. Note: use addWaypoint_maxTime:0 if you want to search only) | — |
| `eventSource` | 事件来源 | unit / marker | 来自 autoTriggerOnEvent 的当前触发器，否则为 null<br>autoTriggerOnEvent: tookDamage (thisActionTarget==Unit that caused damage)<br>autoTriggerOnEvent: killedAnyUnit (thisActionTarget==Unit that was killed)<br>autoTriggerOnEvent: transportingNewUnit (thisActionTarget==Unit that was transported)<br>autoTriggerOnEvent: transportUnloadedOrRemovedUnit (thisActionTarget==Unit unloaded)<br>autoTriggerOnEvent: queuedUnitFinished (thisActionTarget==New unit made)<br>autoTriggerOnEvent: touchTargetSuccess (thisActionTarget==Target touched) | addResourcesWithLogic:Res=(eventSource.resource.credits) |
| `attachment` | 附件 | unit | （参数：[slot]、[withTag]）<br>self.attachment(withTag='x').lastDamagedBy.getAsMarker() | — |
| `transporting` | 运输 | unit | （参数：[slot]）<br>if self.transporting(slot=0).hasResources(gold=100) | — |
| `attacking` | 攻击 | unit | 当前正在攻击的目标，可能不是当前的路径点目标。<br>if attacking.tags(includes='bug') and attacking.hp &lt; 20 | — |
| `lastDamagedBy` | 最后伤害源 | unit | 最后一个攻击这个的单位。 | — |
| `parent` | 父单位 | unit | 传输器或附件父级。 （注：单元在无连接槽位时运输时处于暂停状态）<br>Eg autoTrigger: if parent.energy &gt; 100 | — |
| `activeWaypointTarget` | 活动路径点目标 | unit | 当前活动航路点目标。 包括攻击、运输、修理等。<br>if distanceBetween(self, activeWaypointTarget) &lt; 100 | — |
| `customTarget1` | 自定义目标 | unit | 自定义内存，默认为创建该单元的单元。<br>if parent.customTarget1 == self | — |
| `customTarget2` | 自定义目标 | unit | 自定义内存，默认为空 | — |
| `nearestUnit` | 接近单位 | unit | (withinRange=500, withTag='x',relation='any') 搜索一个单位（不推荐在 autoTrigger 中进行检查） | — |
| `globalSearchForFirstUnit` | 全局检查第一个单位 | unit | (withTag=x,relation) - 返回找到的与过滤器匹配的第一个（也是最旧的）单元。 慢，避免在 autoTrigger 检查中使用 | — |
| `nullUnit` | 空单位 | unit | 返回一个空单位引用，用于比较<br>if self.parent == nullUnit | — |
| `getAsMarker` | 获取为标记 | marker | 在一个单位现在所在的位置创建一个临时标记。 标记的创建速度非常快，不再需要时会自动删除。 不链接到任何单位并且在单位死亡时仍然存在，并且在源移动时保持不变。 | lastDamagedBy.getAsMarker() |
| `getOffsetAbsolute` | 获取绝对偏移 | marker | ([x],[y],[height]) 返回具有绝对偏移量的标记（-y 是北，+x 是东） | — |
| `getOffsetRelative` | 获取相对偏移 | marker | ([x],[y],[height],[dirOffset]) 返回具有相对偏移量的标记。 (y+ 是向前)<br>self.getOffsetRelative(y=100).nearestUnit(withinRange=70, withTag='mouse') != null | — |
| `eventSource` | 事件来源 | event | 根据来自 autoTriggerOnEvent 的事件设置“目标”（基本上是 thisActionTarget 但对于事件） | — |
| `memory.NAME` | 内存 | any type | 使用当前defineUnitMemory 类型读取自身的快捷方式。 不能在其他单元上使用，为此使用 readUnitMemory。 不要调用自身。 | autoTrigger: if memory.experience &gt; 100 |
| `distance(x1, y1, x2, y2)` | 点距离 | float | 计算两点之间的距离 | — |
| `distanceSquared(x1, y1, x2, y2)` | 点距离方差 | float | 返回两点之距离差的平方。 比distance快，因为少了开方这一步。 | autoTrigger:if distanceSquared(self.x(),self.y(),memory.target.x(),memory.target.y())&lt;400 |
| `distanceBetween(unit1, unit2)` | 单位距离 | float | 返回两个单位之间的距离 | distanceBetween(self, activeWaypointTarget) &lt; 100 |
| `distanceBetweenSquared(unit1, unit2)` | 单位距离方差 | float | 返回两个单位之间的平方距离。 比 distanceBetween 快一点 | — |
| `game.nukesEnabled()` | 核武启用 | bool | 如果在此游戏的设置中启用了核武器，则返回 true。 | — |
| `int(x)` | 取整 | int | 从数字中删除小数位。 | int(4.2) == 4 |
| `select(bool, textA, textB)` | 选择 | — | 如果布尔值为真则返回 textA 否则返回 textB | — |
| `debug(logicBoolean)` | 查错 | string | 返回一个文本字符串，帮助解释当前结果的原因。 可以查看嵌套逻辑、比较和运算符。 | — |
| `str(x)` | 转为字符串 | string | 将数字、单位或布尔值转换为字符串 | str(self.energy)+'x' == '100x' |
| `substring(text,start,end)` | 子字符串 | string | 例如 substring('hello',0,2) == 'he' | substring('hello',0,2) == 'he' |
| `length(string)` | 字符串长度 | int | 以数字形式返回字符串长度 | — |
| `squareRoot(num)` | 开方 | float | 返回一个数的平方根 | — |
| `min(num1, min2)` | 最小值 | float | 返回最小的数字 | damage = min(self.hp, self.energy) |
| `max(num1, min2)` | 最大值 | float | 返回最大的数字 | max(5, 10) == 10 |
| `放置规则` | — | — | [placementRule_NAME]允许创建要求建筑物的规则 | — |
| `anyRuleInGroup:` | 放置规则组 | string | 放置规则组名。（仅需要通过此组规则中的1条，而不是全部通过。在其他放置规则中可使用相同的组名称来创建组。） | anyRuleInGroup:DogFoodPlace |
| `searchTags` | 检索标签 | tag list | 搜索至少包含这些标签之一的任何单位 | searchTags:redFox |
| `searchTeam:` | 检索队伍 | relation | 要搜索的团队可以是：自身\|中立\|盟友非自身\|盟友\|敌人\|任何。  own\|neutral\|allyNotOwn\|ally\|enemy\|any | searchTeam:own |
| `searchOffsetX:` | 检索偏移 | float | 检索偏移，默认为0 | searchOffsetX:0 |
| `searchOffsetY:` | 检索偏移 | float | 检索偏移，默认为0 | searchOffsetY:0 |
| `searchDistance:` | 搜索距离 | float | 搜索距离 | searchDistance:99 |
| `excludeIncompleteBuildings:` | 排除不完整建筑 | bool | 排除不完整的建筑 | excludeIncompleteBuildings:true |
| `excludeNonBuildings:` | 排除非建筑 | bool | 排除非建筑 | excludeNonBuildings:true |
| `minCount:` | 最小数量 | int | 设定需要在搜索中找到的单位的最小数量。(如需要靠近某物)。默认值为0 | minCount:1 |
| `maxCount:` | 最大数量 | int | 在匹配失败前设置最大单位数量(例如不能接近某个值)。默认为无限的 | maxCount:1 |
| `blocksPlacement:` | 禁止放置 | bool | 禁止放置。默认为true。 | blocksPlacement:true |
| `cannotPlaceMessage:` | 失败信息 | LocaleString | 如果此放置规则失败，则会向玩家显示消息（将成为mergedRuleGroup中的第一个失败规则） | cannotPlaceMessage:你不能睡觉，因为附近有柴犬在游荡~ |
| `checkEachTile:` | 检查每个地块 | bool | [true / false]默认为true（仅对测试单元中心设置为false，true会检查显示在放置网格上的单元下方的每个图块） | checkEachTile:true |
| `价格/资源` | — | — | Prices/Resources | — |
| `credits` | 资金 | Resources | 铁锈中默认用于全局的资金。 | credits |
| `energy` | 能量 | Resources | 单位使用的能量，如可用于开火限制。 | energy |
| `hp` | 血量 | Resources | 单位血量，一般血量归零时就会销毁单位。 | hp |
| `shield` | 护盾 | Resources | 单位护盾，一般用于抵挡敌人攻击。 | price: hp=-100, shield=100 |
| `ammo` | 弹药 | int | 弹药，每个单位的隐藏值，供mod使用。 | ammo=1 |
| `setFlag` | 设置标志 | int | 设置标志，范围0-31。标志存储在每个单元中，与addResources，resourceUsage或price等一起使用。 | setFlag=1 |
| `unsetFlag` | 取消标志 | int | 取消已经设置的标志 | unsetFlag=1 , unsetFlag = 1-5 |
| `hasFlag` | 拥有标志 | int | 拥有标志。 | hasFlag=1 |
| `hasMissingFlag` | 没有标志 | int | 没有标志。 | hasMissingFlag=1 |
| `X` | X | Resources | [global_resource_x]或[resource_x]节中定义的任何资源。 | gold=5, stone=20 |

### 全局资源 [global_resource_NAME]

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `displayName` | 显示名称 | string | 用户界面中此资源的名称 | displayName:资金 |
| `displayNameShort` | 显示短名称 | string | 在较小的UI上显示的文本（如action的悬浮文本）默认为displayName | displayNameShort:￥ |
| `hidden` | 隐藏 | bool | 向玩家隐藏此资源 | hidden:true |
| `priority` | 优先级 | float | 如果多个mod单元中定义了同名的资源，则使用具有最高优先级的displayName/displayColor | priority:1 |
| `displayColor` | 显示颜色 | color | 颜色，可以是十六进制，带有可选的alpha | displayColor:#FF0000 |
| `displayRoundedDown` | 显示为整数 | bool | 对资源进行舍入显示为整数。 | displayRoundedDown:true |
| `displayWhenZero` | 为零时显示 | bool | 资源为零时也显示。 | displayWhenZero:true |

### 局部资源 [resource_NAME]

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `displayName` | 显示名称 | string | UI中此资源的名称(如悬停在单元信息上) | displayName:计数器 |
| `displayNameShort` | 显示短名称 | string | 在较小的UI上显示的文本（如action的悬浮文本）默认为displayName | displayNameShort:s |
| `hidden` | 隐藏 | bool | 对玩家隐藏这个资源 | hidden:true |
| `equivalentGlobalResourceForAI` | 作为AI的全局资源 | bool | 用于向AI提示具有本地资源的资源节点可用于获取不同的全局资源。例如，当一台收割机卸载资源 | equivalentGlobalResourceForAI:true |
| `displayRoundedDown` | 显示为整数 | bool | 对资源进行舍入显示为整数。 | displayRoundedDown:true |

### 模板 [template_NAME]

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `@copyFromSection` | 复制节 | — | 在任何节中使用，以引用节或模板的代码。如@copyFromSection template_name/action_name/projectile_name | @copyFromSection:projectile_1 |
| `@copyFrom_skipThisSection` | 复制但跳过节 | — | 在任何节中使用，例如，在引用时候不复制某个action. | [action_test]<br>@copyFrom_skipThisSection:true |
| `@define X` | 局部变量 | — | 在一个节中定义一个局部变量(最好在模板外部) | @define targetEffect: boom |
| `@global X` | 全局变量 | — | 定义在所有节中使用的全局变量。注意：局部变量具有更高的优先级 | @global targetEffect: pop |
| `${X}` | 变量引用 | — | ${X}可以用来引用变量(也可以在模板外部完成) | spawnEffects:effect_${targetEffect} |
| `${section.key}` | 值引用 | — | ${section.key}可以用来引用键（也可以在模板外部完成）。 | addResources:credits=${core.price * 2 + 10} |
| `%{X}` | — | — | 可用于将动态逻辑添加到某些字符串中。 （不能在任何地方使用）。 该值将每一帧更新。<br> [action]text: Missing hp %{self.maxHp - self.hp} | — |
| `""" text """` | — | — | 可用于多行字符串。 从最终结果中删除换行符。 | copyFrom:"""<br>ROOT:a.ini,<br>ROOT:b.ini,<br>ROOT:c.ini<br>""" |

### 注释 [comment_NAME]

| 代码 | 翻译 | 类型 | 说明 | 示例 |
|---|---|---|---|---|
| `补充一些杂项` | — | — | 描述 | — |
| `游戏默认声音列表(用于炮塔开火声或其他音效参考):` | — | — | bug_attack, bug_die, building_explode, cannon_firing, click, click_add, click_remove, firing3, firing4, gun_fire, interface_error, large_gun_fire1, large_gun_fire2, laser_deflect, laser_deflect2, lighting_burst, message, missile_fire, missile_hit, move, nuke_explode, nuke_launch, plasma_fire, plasma_fire2, tank_firing, unit_explode, unit_explode_old, warning | 这是luke加上的，更多内置效果、内部参数我在"参数表"内列出。 |
| `techLevel` | — | — | “techLevel”单位生成参数,主要用于内置的单元和设置damagingBorder大小。计算方式是数值X地块5格。最小值为0，圈不可见。如填1则半径为5格。 | — |
| `damagingBorder` | 伤害边框 | — | 此内部单位会生成一个圆形的安全区域，所有区域外的单位会不断收到伤害直到死亡。 | spawnUnits:damagingBorder(techLevel=4,offsetRandomX=1,offsetRandomY=1) |
| `zonemarker` | 区域标记 | — | 此单位用于指示伤害边框移动到何处，是放大还是缩小，可使用“techLevel”控制大小。 | spawnUnits:zonemarker(techLevel=2,offsetRandomX=1,offsetRandomY=1) |
| `attackMovementSpeed` | — | — | 曾经问过luke,"不能用来做任何事，我认为不应该有任何单位使用它。" | — |
| `attackMovementSpread` | — | — | — | — |
| `imageSmoothing` | — | — | luke:"一个实验功能，只用在pc上有效","现在可能不再有太大影响" | — |
| `imageSmoothingWhenZoomedIn` | — | — | — | — |

## 附录 A：参数表（原表）

> 原表是多列并排的参数集合，下面按“非空单元格用 ` | ` 连接”的方式保留原始内容。

~~~~text
铁锈内置的许多参数集合，也包括一些杂项
一些示例和相关的知识在第三个表内
INI格式： | 内置效果 / | 逻辑参数 | 运动类型
[section] 节 / name:value 键,代码：值，参数 / 便于习惯，一般称为代码而不是键。翻译一般为键。 / 在铁锈中也可用使用=，但不是所有:都可以用=代替。 / 建议根据例子使用。 / 注意代码中除了注释和描述文本，所有符号都为英文符号。 / 许多布尔值的true和false可以写成1或0，但不建议这么做。 / | none / smoke / shockwave / large / small / medium / smallExplosion / largeExplosion / noneExplosion / verysmall / normal / largeUnit / building / buildingNoShockwaveOrSmoke / verylargeBuilding | 无 / 烟 / 冲击波 / 开火小 / 开火大 / 中等 / 小爆炸 / 大爆炸 / 无爆炸 / 很小 / 普通 / 大单位 / 建筑 / 建筑无冲击烟雾 / 大型建筑 | withTag | 需要标签 | NONE | 无
includes | 包含标签 | LAND | 陆地
type | 类型 | BUILDING | 建筑
greaterThan | 超过 | AIR | 空军
lessThan | 少于 | WATER | 水军
equalTo | 等于 | HOVER | 两栖
full | 满 | OVER_CLIFF | 跨悬崖
empty | 空 | OVER_CLIFF_WATER | 跨悬崖和水
withinRange | 范围内
withTag | 需标签
incompleteBuildings | 包含未完成的
factoryQueue | 包含队列中的
withinSeconds | 指定时间内
laterThanSeconds | 指定时间后
AI不同难度资金比例： | 路径点类型 | Action类型 | 关系
最简单 | 0.4 | move | 移动 | none | 无(绿色) | 己方 | own
简单 | 0.7 | attackMove | 移动攻击 | rally | 集结(白色R) | 中立 | neutral
中等 | 1 | guard | 防守 | upgrade | 升级(蓝色U) | 盟友 | ally
困难 | 1.4 | loadInto | 进入载具 | queueUnit | 单位队列(绿色) | 敌人 | enemy
很困难 | 1.8 | loadUp | 主动装载 | building | 建筑(绿色) | 所有 | any
不可能 | 3.7 | attack | 攻击 | action | 行为(蓝色) | 除自己外盟友 | allyNotOwn
reclaim | 回收 | infoOnly | 仅信息(灰色)
repair | 维修 | infoOnlyNoBox | 无框信息
touchTarget | 靠近目标
build | 建造
follow | 跟随
setPassiveTarget | 被动
地图位置产生指定单位 | 触发条件
emptyResourcePools_asNeutral | 产生于空资源池，且为中立所属 | created | 创建
emptyOrOccupiedResourcePools_asNeutral | 空的或已经占用资源池，且为中立所属 | completeAndActive | 完成和激活
mapCenter_asNeutral | 地图中心，且为中立所属 | destroyed | 销毁
mapCenter_eachActiveTeam | 地图中心，且给与每个玩家 | killedAnyUnit | 杀死任何单位
spawnPoint_eachActiveTeam | 玩家初始位置，给与每个玩家 | queuedUnitFinished | 队列中单位完成
queueItemAdded | 队列添加项目
queueItemCancelled | 队列项目取消
teleported | 传送
touchTargetSuccess | 接触目标成功
newWaypointGivenByPlayer | 玩家指定路径
teamChanged | 队伍变更
transportingNewUnit | 运输新单位
transportUnloadedOrRemovedUnit | 卸载或移除单位
tookDamage | 受到伤害
单位表 | 1.14 | 内置图像 | 内置音效
dex内部 | 外部 | 比如效果1对应res内文件effects.png以此类推。 | bug_attack | ·
airFactory | scout | 单帧 | bug_die
airShip | robotCrabWater | light_50 | 闪光贴图 | building_explode
amphibiousJet | robotCrab | shockwave | 冲击波 | cannon_firing
antiAirTurret | plasmaTank | shockwave_large | 大冲击波 | click
antiAirTurretT2 | outpostT2 | 多帧 | click_add
AntiNukeLaucher | outpostT1 | projectiles | 抛射体 | click_remove
artillery | nukeLauncherC | projectiles2 | 抛射体2 | firing3
attackSubmarine | nautilusSubmarineSurface | effects | 效果1 | firing4
battleShip | nautilusSubmarineLand | effects2 | 效果2 | gun_fire
editorOrBuilder | nautilusSubmarine | effects3 | 效果3 | interface_error
builder | modularSpider_smallgunturretT2 | flame | 开火图火焰 | large_gun_fire1
builderShip | modularSpider_smallgunturret | dust | 灰尘贴图 | large_gun_fire2
modularSpider_shieldGen | fire | 火焰图 | laser_deflect
commandCenter | modularSpider_nonEmpty | smoke_black | 黑烟 | laser_deflect2
crystal_mid | modularSpider_lightning | plasma_shot | 等离子 | lighting_burst
crystalResource | modularSpider_laserdefense | explode_bits | 碎片 | message
damagingBorder | modularSpider_gunturretT2 | lava_bubble | 岩浆泡 | missile_fire
dropship | modularSpider_gunturret | explode_big2 | 大爆炸 | missile_hit
experimentalGunship | modularSpider_fabricatorT2 | explode_bits_bug | 虫碎片 | move
experimentalGunshipLanded | modularSpider_fabricator | explode_big | 爆炸效果图 | nuke_explode
experimentalHoverTank | modularSpider_emptySlot | nuke_launch
experimentalLandFactory | modularSpider_artillery | plasma_fire
experimentalTank | modularSpider_antinuke | plasma_fire2
extractor | modularSpider_antiairT2 | tank_firing
fabricator | modularSpider_antiairFlak | unit_explode
fogRevealer | modularSpider_antiair | unit_explode_old
gunBoat | modularSpider | warning
gunShip | missing
heavyHoverTank | missileTank | 115的逻辑表,扒源码所得,不一定能用
heavyTank | missileAirship
helicopter | mechMissile | self.teamname
hovercraft | mechMinigun | self.playername
hoverTank | mechLightning
ladybug | mechLaser | mass
landFactory | mechHeavyMissile | maxenergy
laserDefence | mechGun | energy
laserTank | mechFlyingTakeoff | maxhp
mammothTank | mechFlyingLanded | hp
mech_gun | mechFlame | maxshield
mechFlyingLanded | mechFactoryT2 | shield
megaTank | mechFactory | shieldregen
missileShip | mechEngineer | armour
missing | mechBunkerDeployed | maxattackrange
NukeLaucher | mechBunker | shootdelaymultiplier
repairbay | mechArtillery | shootdamagemultiplier
seaFactory | lightSub | movespeed
lightGunship | maxturnspeed
spiderBot | laboratory
spreadingFire | heavySub
supplyDepot | heavyMissileShip | undefined
tank | heavyInterceptor | voidReturn
tankDestroyer | heavyBattleship | bool
test_tank | heavyArtillery | number
tree | flare_10s | unit
turret | fireBee | string
turret_artillery | fabricatorT3 | point
turret_flamethrower | fabricatorT2
turretT2 | fabricatorT1
turretT3 | extractorT3_reinforced | boolean
wall_v | extractorT3_overclocked | bool
zoneMarker | extractorT3 | unit
extractorT2 | number
extractorT1 | float
experimentalSpider | text
experimentalGunshipLanded | string
experimentalGunship
experimentalDropship
experiementalCarrier | game
example_faction_picker | parent
custom_tank | self
crystal_mid | this
creditsCrates | boolean
combatEngineer | bool
c_turret_t3_gun | unit
c_turret_t2_lightning | void
c_turret_t2_gun | null
c_turret_t2_flame | number
c_turret_t2_artillery | float
c_turret_t1_lightning
c_turret_t1_artillery
c_turret_t1 | attachment
c_tank | parent
c_mammothTank | transporting
c_laserTank | activeWaypointTarget
c_interceptor | attacking
c_helicopter | customTarget1
c_experimentalTank | customTarget2
c_artillery | lastDamagedBy
c_antiAirTurretT3 | nearestUnit
c_antiAirTurretT2 | globalSearchForFirstUnit
c_antiAirTurret | nullUnit
c_amphibiousJet_underwater | null
c_amphibiousJet_transition | getOffsetAbsolute
c_amphibiousJet | getOffsetRelative
bugWasp | getAsMarker
bugTurret | thisActionTarget
bugSpore | eventSource
bugRangedT2 | self.
bugRanged | subject.
bugPickup
bugNest
bugMeleeT31
bugMeleeSmall
bugMeleeLarge
bugMelee
bugGeneratorT2
bugGeneratorNT2
bugGeneratorN
bugGenerator
bugFly
bugExtractorT2
bugExtractor
bugBee
bomber
antiNukeLauncherC
antiAirTurretFlak
aaBeamGunship_afterburn
aaBeamGunship
~~~~

## 附录 B：相关知识与示例（原表）

~~~~text
大概写点,以后可能补充更多
语言编码{LANG}是什么?要填什么?
ISO 3166-1 | 联合国统计局统计用国家地区代码
ISO 639-1 | 国际标准化组织语言编码标准
路径使用斜杠/\
/作为路径是通用的,比如网址、路径
\似乎只在win资源管理作为路径使用,许多时候作为转义使用，
这意味着\\相当于\,如\n则被解析为换行，处理几次\就没了，而/不存在这种问题。
语言文件写法示例
units.单位名称.name=写单位显示的名称
units.单位名称.description= [[填单位显示的描述]]
Debug模式
AI debug模式
开启按键：Shift+f3
Debug模式
开启按键：Ctrl+shift+d
放置规则示例
[placementRule_需要靠近主要建筑]
#anyRuleInGroup: needmainbuild
searchTags: BUIYS
minCount:1
checkEachTile:true
blocksPlacement:true
cannotPlaceMessage:距离太远,需要靠近主要建筑物
searchDistance:180
excludeIncompleteBuildings:true
excludeNonBuildings:true
~~~~

## 附录 C：备注和说明（原表）

~~~~text
铁锈不断更新，luke也不断更新原始代码表，因此不保证本代码表于英文版同步，有些疏漏难免。 / 有些代码是扒内部数据所得，不保证铁锈更新后依旧有效。
本代码表和地图代码表最优先更新地址： | http://hxyy.ys168.com
群：166891314 | https://jq.qq.com/?_wv=1027&k=V2Kp9jMu
hx制作
1.0 | 20200515第一版
1.01 | 调整了目录文本跳转
内容补充完善
1.02 | 修正一些错误，补充1条代码
1.03 | 补充一些描述，补充动画部分遗漏条目。
1.04 | 补充1.14代码，修正部分问题，更改内部参数样式
1.05 | 测试了些代码,单位表改为1.14.
1.14正式 | 还是用有意义的版本号吧。补充了p8p9和正式版新增的代码。 / 以及补充了几个遗漏代码。 | 2020.11.22
1.15测试 | 初步增加115代码 | 2021.08.06
1.15测试 | 补充 | 2021.08.15-30
英文测试版代码表 | https://docs.google.com/spreadsheets/d/1aeP3pUic0IutZlgGix_cM8xR7LEH44gS4itAxETK954/
英文正式版代码表 | https://docs.google.com/spreadsheets/d/1vEku_j8QwgsTzB5oMS_IDUiHfhzZVESeSrkyrS4tndk/edit?usp=sharing
逻辑参数表，有许多不在代码表内，懒得挨个实验一遍。
underwater=true
self.underwater
self.isUnderwater
ground=true
self.gound
self.ground
self.isAtGroundHeight
self.height
flying=true
self.flying
self.isFlying
self.isMoving
self.hasActiveWaypoint
atTopSpeed=true
self.maxspeed
self.isAtTopSpeed
self.inwater
self.isInWater
self.overwater
self.isOverwater
self.isOverLiquid
self.isOverClift
self.isOverCliff
self.isOverPassableTile
type=\'LAND\'
self.isOverOpenLand
self.tags
self.hasTags
self.globalTeamTags
self.hasGlobalTeamTags
self.hasFlag
self.energy
self.energyIncludingQueued
full=true
self.isEnergyFull
empty=true
self.isEnergyEmpty
self.transportingCount
self.transportingUnitWithTags
self.isTransportUnloading
self.hp
self.shield
self.ammo
self.isAmmoEmpty
self.ammoIncludingQueued
self.resource
self.queueSize
self.numberOfConnections
self.numberOfAttachedUnits
self.hasParent
self.hasResources
self.isResourceLargerThan
self.kills
self.timeAlive
self.lastConverted
self.customTimer
self.hasTakenDamage
self.isAttacking
team=-1
self.isOnNeutralTeam
self.isControlledByAI
numberOfUnitsInTeam
self.numberOfUnitsInTeam
greaterThan=0, lessThan=-1
hasUnitInTeam
self.hasUnitInTeam
greaterThan=-1, lessThan=1
noUnitInTeam
self.noUnitInTeam
neutralTeam=true
numberOfUnitsInNeutralTeam
self.numberOfUnitsInNeutralTeam
ally=false
numberOfUnitsInEnemyTeam
self.numberOfUnitsInEnemyTeam
ally=true
numberOfUnitsInAllyTeam
self.numberOfUnitsInAllyTeam
numberOfUnitsInAllyNotOwnTeam
self.numberOfUnitsInAllyNotOwnTeam
nukesEnabled=true
game.nukesEnabled
true
false
self.
subject.
if
~~~~

