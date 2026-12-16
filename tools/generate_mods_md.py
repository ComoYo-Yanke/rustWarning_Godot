#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Generate MODS.md from the Rusted Warfare code-table workbook.

Usage: python tools/generate_mods_md.py
Requires openpyxl.
"""

from pathlib import Path
import re

import openpyxl

ROOT = Path(__file__).resolve().parents[1]
EXCEL = ROOT / "代码表1.15超强版(兼容)0830.xlsx"
MODS_ROOT = ROOT / "mods"
OUT = ROOT / "MODS.md"

HEADER_SKIP = {"代码", "核心", "建造", "图像", "攻击", "炮塔", "抛射体", "运动", "AI",
               "腿脚胳膊", "附属", "效果", "动画", "行动/动作/触发", "全局资源",
               "局部资源", "模板", "注释"}


def md_cell(value) -> str:
    if value is None:
        return "—"
    text = str(value).replace("\r\n", "\n").replace("\r", "\n").strip()
    if not text:
        return "—"
    text = text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
    text = text.replace("|", "\\|")
    text = text.replace("\n", "<br>")
    return text


def md_code(value) -> str:
    if value is None:
        return "—"
    code = str(value).strip()
    if not code:
        return "—"
    code = code.replace("`", "\\`").replace("|", "\\|")
    return f"`{code}`"


def parse_ini(path: Path):
    sections = {}
    current = None
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or line.startswith(";"):
            continue
        if line.startswith("[") and line.endswith("]"):
            current = line[1:-1].strip()
            sections.setdefault(current, {})
            continue
        if current is None:
            continue

        colon = line.find(":")
        equals = line.find("=")
        if colon >= 0 and (equals < 0 or colon < equals):
            split_at = colon
        elif equals >= 0:
            split_at = equals
        else:
            continue
        if split_at <= 0:
            continue

        key = line[:split_at].strip()
        value = line[split_at + 1:].strip()
        if len(value) >= 2 and value[0] == '"' and value[-1] == '"':
            value = value[1:-1]
        sections[current][key] = value
    return sections


def load_mods():
    """Collect every unit and resource INI under mods/."""
    units = {}
    resources = {}
    if not MODS_ROOT.exists():
        return units, resources

    for path in sorted(MODS_ROOT.rglob("*.ini")):
        sections = parse_ini(path)
        if "global_resource" in sections or "resource" in sections:
            section = sections.get("global_resource", sections.get("resource", {}))
            resource_id = str(section.get("name", path.stem)).strip() or path.stem
            resources[resource_id] = (section, path)
            continue
        if "core" not in sections:
            continue
        core = sections["core"]
        unit_id = str(core.get("name", path.stem)).strip() or path.stem
        units[unit_id] = (sections, path)
    return units, resources


def raw_sheet(ws):
    rows = []
    for row in ws.iter_rows(values_only=True):
        values = []
        for value in row:
            if value is None:
                continue
            text = str(value).replace("\r\n", " / ").replace("\r", " / ").replace("\n", " / ").strip()
            if text:
                values.append(text)
        if values:
            rows.append(" | ".join(values))
    return rows


def fence_for(text: str) -> str:
    fence = "~~~~"
    while fence in text:
        fence += "~"
    return fence


def main() -> None:
    workbook = openpyxl.load_workbook(EXCEL, read_only=True, data_only=True)

    sections = []
    current = None

    for row in workbook["代码表HX"].iter_rows(values_only=True):
        cells = list(row) + [None] * 7
        code = str(cells[1]).strip() if cells[1] is not None else ""
        translation = cells[2]
        description = cells[3]
        example = cells[4]
        value_type = cells[5]
        section_text = str(description).strip() if description is not None else ""

        if re.fullmatch(r"\[.+\]", section_text):
            current = {
                "name": code or section_text,
                "tag": section_text,
                "notes": [],
                "rows": [],
            }
            sections.append(current)
            continue

        if current is None:
            continue

        if code.startswith("#===="):
            if section_text and section_text != "#====":
                current["notes"].append(section_text)
            continue

        if not code or code in HEADER_SKIP:
            continue

        current["rows"].append((code, translation, description, example, value_type))

    units, resources = load_mods()

    lines = []
    add = lines.append

    add("# MODS.md — 单位 / 建筑 INI 数据与代码表")
    add("")
    add("> 本文档由 `tools/generate_mods_md.py` 根据原始 Excel 代码表与 `mods/` 下的 INI 生成。")
    add("> 以后新增或修改单位时，先查本文档，再改对应的单位 INI。")
    add("")
    add("## 数据来源")
    add("")
    add(f"- 原始代码表：`{EXCEL.name}`")
    add("- 单位目录：`mods/**/units/*.ini`，每个单位/建筑一个独立 INI")
    add("- 资源目录：`mods/**/resources/*.ini`，每个资源一个独立 INI")
    add("- 数据加载器：[scripts/unit_database.gd](scripts/unit_database.gd)")
    add("- 单位逻辑：[scripts/unit.gd](scripts/unit.gd)")
    add("")
    add("所有单位/建筑共用唯一的通用 `Unit.tscn` 模板（根节点 + `unit.gd`）。`UnitDB` 扫描所有单位 INI，")
    add("运行时创建 `CharacterBody2D`，`unit.gd` 再按 INI 生成 Sprite、炮塔、炮口、")
    add("碰撞体、建造光束和抛射体。INI 同时描述基础属性、移动、图像、攻击、")
    add("炮塔、抛射体、生产与建造关系。")
    add("")
    add("修改 INI 后，重新运行 `python tools/generate_mods_md.py` 即可刷新本文档。")
    add("")
    add("## MOD 包结构")
    add("")
    add("- 一个 MOD 包可以是 `mods/<名称>/` 文件夹，也可以是 `mods/<名称>.zip` 压缩包。")
    add("- 包内可以任意嵌套单位/资源 INI 和素材；`UnitDB` 会递归扫描。")
    add("- 可选 `mod.ini` 提供显示信息：")
    add("")
    add("```ini")
    add("[mod]")
    add("name: 我的 MOD")
    add("author: 作者")
    add("description: 说明文字")
    add("default_enabled: true")
    add("```")
    add("")
    add("- `mods/core` 是必需的核心包，不能关闭；其他包在主菜单的 MOD 管理中开关。")
    add("- MOD 包放在**游戏安装目录的 `mods` 文件夹**（开发时为项目根目录的 `mods/`；导出后为可执行文件旁的 `mods/`），主菜单的 MOD 管理可直接打开该目录。")
    add("- `.zip` 包会解压到 `mods/.cache/<包名>/`，随后按普通文件夹扫描。")
    add("- 本文档会列出 `mods/` 下所有包的 INI（包括当前未启用的包）；实际运行时只加载已启用的包。")
    add("- `mods/未定计划1.0alpha` 是根目录参考 MOD 的示例包，默认关闭，可用于测试原版风格 INI 的兼容性。")
    add("- UNITDB 额外兼容：`[core] copyFrom`（文件继承）、`[turret_N]/[projectile_N] copyFrom`（节继承）、`overrideAndReplace`（覆盖已有单位/建筑 ID）、`dont_load`、`price` 资源列表（取 credits）、`generation_resources`、`[global_resource_NAME]`、`SHARED:` 素材前缀、`[canBuild_NAME]` 建造列表，以及原版 `moveSpeed` 等移动字段换算。")
    add("")

    add("## 本项目支持的 INI 字段")
    add("")
    add("> 格式与 mods 中的 INI 一致：`[section]` + `key: value`（也兼容 `key=value`）。")
    add("> 布尔值可写 `true/false` 或 `1/0`；颜色写 `#RRGGBB` 或 `#RRGGBBAA`；")
    add("> 字符串无需加引号，`#` 开头的整行是注释。")
    add("")
    add("### [core] 基础属性")
    add("")
    add("| 字段 | 类型 | 说明 |")
    add("|---|---|---|")
    add("| `name` | string | 单位 ID，也是文件名之外的唯一标识 |")
    add("| `displayName` / `displayText` | string | 界面显示名称 |")
    add("| `displayDescription` | string | 单位说明，显示在 HUD 属性面板 |")
    add("| `aliases` | string(s) | 别名列表，逗号分隔 |")
    add("| `price` | int / resources | 造价；也支持 `credits=500,population=5,materials=3` 多资源价格列表（裸数字默认为 credits） |")
    add("| `maxHp` | float | 最大生命值 |")
    add("| `mass` | float | 质量，用于单位推挤 |")
    add("| `armour` / `armourMinDamageToKeep` | float | 装甲减伤与最低伤害 |")
    add("| `maxShield` / `shieldRegen` | float | 护盾上限与每秒恢复 |")
    add("| `startShieldAtZero` | bool | 护盾是否从 0 开始 |")
    add("| `selfRegenRate` / `regenRate` | float | 每秒生命恢复 |")
    add("| `energyMax` / `energyRegen` | float | 单位能量上限与恢复（原版按帧，载入时换算为每秒） |")
    add("| `energyRegenWhenRecharging` | float | 能量耗尽后的恢复速度（按帧换算） |")
    add("| `energyStartingPercentage` | float | 初始能量比例，默认 1.0 |")
    add("| `energyNeedsToRechargeToFull` | bool | 能量耗尽后必须充满才能再次开火 |")
    add("| `energyDisplayName` | string | 能量在 UI 中的名称 |")
    add("| `showOnMinimap` | bool | 是否显示在小地图 |")
    add("| `isUnselectable` | bool | 是否不能被玩家选中 |")
    add("| `isLocked` | bool | 是否禁止建造/生产 |")
    add("| `isBuilding` | bool | 是否建筑；建筑不移动 |")
    add("| `isBuilder` | bool | 是否建造者 |")
    add("| `canAttack` | bool | 是否可攻击 |")
    add("| `canBuild` | string(s) | 可建造的建筑 ID，逗号分隔 |")
    add("| `overrideAndReplace` | string(s) | 用此单位覆盖一个或多个已有单位/建筑 ID（逗号分隔）；地图、生产与建造列表按原 ID 解析到新定义；`NONE` 表示不覆盖 |")
    add("| `builtBy` | string(s) | 允许建造此单位的单位 ID（数据说明用） |")
    add("| `buildRange` | float | 建造距离 |")
    add("| `buildRate` | float | 建造者每秒推进的建造进度 |")
    add("| `buildContactRange` | float | 建造者靠近建筑多少像素开始施工 |")
    add("| `repairRate` | float | 建造者每秒修复的建筑生命值 |")
    add("| `canProduction` | bool | 是否生产单位 |")
    add("| `producesUnit` | string(s) | 生产单位 ID，逗号分隔；一个建筑可提供多个生产按钮 |")
    add("| `productionCost` | int | 生产扣款 |")
    add("| `productionInterval` | float | 生产间隔，单位秒 |")
    add("| `canGenerateCredits` | bool | 是否产资金 |")
    add("| `generation_credits` | int | 每个周期的资金 |")
    add("| `generation_delay` | float | 周期，单位秒 |")
    add("| `generation_resources` | resources | `credits=3, materials=0.2` 形式的周期资源产出；裸数字默认为 credits；负数为消耗；没有 `generation_delay` 时按原版默认 40 帧（约 0.667 秒）结算 |")
    add("| `generation_active` | logic | 资源产出生效条件，例如 `if not self.hp(lessThan=100)` |")
    add("| `borrowResourcesWhileAlive` | resources | 单位存活期间向全局资源池借用：创建时扣除数值、销毁时归还；负数表示提供资源（如 `plant=-5` 提供 5 个飞机空位，`plant=1` 占用 1 个） |")
    add("| `borrowResourcesWhileBuilt` | resources | 建筑建成期间借用/占用全局资源，建筑未完工或销毁时归还 |")
    add("| `footprint` | int 或 4 个 int | **实际碰撞箱**（与单位碰撞、阻挡寻路），相对建筑锚点格的 `左,上,右,下` 格偏移；单个整数表示居中方形；右<左或下<上视为空（不阻挡单位） |")
    add("| `constructionFootprint` | 4 个 int | **占用空间**（影响其他建筑的放置与地形校验，单位可以通过）；缺省沿用 `footprint` |")
    add("| `displayFootprint` | 4 个 int | **显示框**（玩家看到的选择框/放置预览框）；缺省沿用 `constructionFootprint` |")
    add("| `buildingSelectionOffset` | float | 显示框额外外扩/收缩的像素值（负数为收缩） |")
    add("| `buildingToFootprintOffsetX/Y` | float | 建筑图像相对占地偏移（已解析保存，默认 10） |")
    add("| `radius` | float | 单位实际碰撞/可选择半径 |")
    add("| `displayRadius` | float | 选中单位时显示的圆圈半径（不影响实际碰撞） |")
    add("| `uiTargetRadius` | float | 被攻击/回收等作为目标时使用的半径，默认等于 `displayRadius` |")
    add("| `tags` | string(s) | 自定义标签组，逗号分隔，可多个 |")
    add("")
    add("### [graphics] 图像与视觉")
    add("")
    add("| 字段 | 类型 | 说明 |")
    add("|---|---|---|")
    add("| `image` | path | 主贴图，写 `res://...` 或相对 INI 的路径 |")
    add("| `imageScale` | float | 主贴图缩放 |")
    add("| `total_frames` | int | 横向帧数（移动动画/多帧贴图） |")
    add("| `frame` | int | 初始帧 |")
    add("| `animation_moving_start` / `_end` | int | 移动动画起止帧 |")
    add("| `animation_moving_speed` | float | 移动动画播放速度 |")
    add("| `image_top` / `topImageScale` | path / float | 建筑上层叠加图 |")
    add("| `image_turret` / `turretImageScale` | path / float | 炮塔贴图与缩放 |")
    add("| `turretOffsetX/Y` | float | 炮塔相对车体的偏移 |")
    add("| `muzzleOffsetX/Y` | float | 炮口相对炮塔的偏移 |")
    add("| `image_back` | path | 单位后方背景图层（不随单位旋转） |")
    add("| `image_wreak` | path | 残骸图像 |")
    add("| `image_shadow` / `shadowOffsetX/Y` | path/AUTO/NONE | 阴影图像与偏移（AUTO 使用主体图像压暗） |")
    add("| `scaleImagesTo` | float | 按目标宽度缩放主体单帧图像（同时兼容 imageScale 倍率） |")
    add("| `scaleTurretImagesTo` / `turretImageScale` | float | 按目标宽度缩放炮塔图像 / 额外倍率 |")
    add("| `image_drawOffsetX/Y`（炮塔节） | float | 炮塔图像绘制偏移 |")
    add("| `total_frames` / `default_frame` / `frame_width` | int | 横向帧数、默认帧与单帧宽度 |")
    add("| `animation_idle_start/end/speed/pingpong` | int/float/bool | 待机动画帧区间、速度与往返播放 |")
    add("| `animation_moving_start/end/speed` | int/float | 移动动画帧区间与速度 |")
    add("| `healthBarOffsetY` | float | 血条/进度条在单位下方的偏移 |")
    add("| `buildBeam` | path | 建造者光束贴图 |")
    add("| `buildBeamColor` | color | 建造光束颜色 |")
    add("| `buildBeamWidth` | float | 建造光束宽度 |")
    add("")
    add("### [movement] 移动")
    add("")
    add("| 字段 | 类型 | 说明 |")
    add("|---|---|---|")
    add("| `movementType` | string | `LAND` 陆地 / `WATER` 海军（可走水域）/ `AIR` 空军（可飞越地形） |")
    add("| `maxSpeed` | float | 最大移动速度 |")
    add("| `acceleration` | float | 加速度 |")
    add("| `deceleration` | float | 减速度 |")
    add("| `turnSpeed` | float | 转向速度 |")
    add("| `stopDistance` | float | 到达目标的停止距离 |")
    add("")
    add("### [attack] / [turret_1] / [projectile_1]")
    add("")
    add("| 字段 | 类型 | 说明 |")
    add("|---|---|---|")
    add("| `[attack] attackRange` / `maxAttackRange` | float | 攻击范围 |")
    add("| `[attack] attackCooldown` / `shootDelay` | float / 帧 | 攻击冷却；shootDelay 按 60 帧/秒换算 |")
    add("| `[attack] attackDamage` | float | 攻击力（没有炮塔配置时的回退值） |")
    add("| `[attack] canAttackLandUnits` | bool | 是否可以攻击地面单位 |")
    add("| `[attack] canAttackFlyingUnits` | bool | 是否可以攻击空中单位（按目标 tags 判定） |")
    add("| `[attack] canAttackUnderwaterUnits` | bool | 是否可以攻击水下单位（按目标 tags 判定） |")
    add("| `[turret_1] rotationSpeed` | float | 炮塔转速 |")
    add("| `[turret_1] fireInterval` | float | 射速/开火间隔（秒） |")
    add("| `[turret_1] attackRange` | float | 炮塔攻击范围 |")
    add("| `[turret_1] angleLimited` | bool | 是否限制炮塔角度 |")
    add("| `[turret_1] minAngle` / `maxAngle` | float | 限制角度范围（度） |")
    add("| `[turret_1] warmupTime` | float | 开火前摇（秒） |")
    add("| `[turret_1] recoilMaxDistance` | float | 后坐力最大偏移 |")
    add("| `[turret_1] recoilBackSpeed` / `recoilRecoverSpeed` | float | 后坐与复位速度 |")
    add("| `[turret_1] shootSound` | path | 开火音效（可选，缺省用内置音效） |")
    add("| `[turret_N]` | section | 支持多个炮塔（`turret_1`、`turret_2`…）；每个炮塔可独立设置 `x/y`、`projectile`、`image`、`delay`、`size`、`limitingRange/MinRange`、`turnSpeed`、`canAttack*`、`showRangeUIGuide` |")
    add("| `[turret_N] energyUsage` | float | 每次开火消耗的能量 |")
    add("| `[turret_N] resourceUsage` | resources | 每次开火消耗的资源（credits/energy/hp/shield 等） |")
    add("| `[turret_N] canShoot` / `invisible` / `slave` / `attachedTo` | bool/string | 是否开火、隐藏图像与从属炮塔 |")
    add("| `[turret_N] delay` / `warmup` | 帧 / 时间 | 开火间隔与预热（无 `s` 后缀按 60 帧/秒换算） |")
    add("| `[projectile_NAME] flightSpeed` / `speed` | float | 抛射体速度（`speed` 为每帧像素，换算为每秒） |")
    add("| `[projectile_NAME] damage` / `directDamage` | float | 直接伤害 |")
    add("| `[projectile_NAME] lifetime` / `life` | 秒 / 帧 | 存活时间 |")
    add("| `[projectile_NAME] explodeOnExpire` / `explodeOnEndOfLife` | bool | 生命结束时是否爆炸 |")
    add("| `[projectile_NAME] areaDamage` / `areaRadius` | float | 范围伤害与半径；支持 `areaDamageNoFalloff`、`areaRadiusFromEdge`、`areaIgnoreUnitsCloserThan` |")
    add("| `[projectile_NAME] homing` / `targetGround` / `instant` | bool | 追踪、攻击地面（不追踪、仅范围伤害）与瞬间命中 |")
    add("| `[projectile_NAME] targetSpeed` / `targetSpeedAcceleration` / `turnSpeed` | float | 加速飞行与转向限制 |")
    add("| `[projectile_NAME] color` / `lightColor` / `drawSize` / `invisible` | color/float/bool | 抛射体颜色、光色、绘制大小与隐藏 |")
    add("| `[projectile_NAME] image` / `imageScale` | path / float | 抛射体贴图与缩放（缺省 imageScale 时使用 `drawSize`） |")
    add("| `[projectile_NAME] trailEffect` / `trailEffectRate` / `trailFrequency` | bool/float | 尾焰与频率 |")
    add("| `[projectile_NAME] buildingDamageMultiplier` / `shieldDamageMultiplier` / `shieldDefectionMultiplier` / `hullDamageMultiplier` | float | 对建筑/护盾/护盾阻挡/本体的伤害倍率 |")
    add("| `[projectile_NAME] armourIgnoreAmount` / `friendlyFire` / `pushForce` / `pushVelocity` | — | 无视护甲、友伤与推动 |")
    add("| `[projectile_NAME] mutatorX_ifUnitWithTags` / `mutatorX_directDamageMultiplier` / `mutatorX_areaDamageMultiplier` | — | 按目标标签匹配的伤害修正 |")
    add("| 抛射体文件 | — | 所有抛射体共用唯一的 `Bullet.tscn`，由 `[projectile_NAME]` 数据在运行时生成视觉与行为 |")
    add("")
    add("### [action_NAME] 行为（升级 / 转换等）")
    add("")
    add("| 字段 | 类型 | 说明 |")
    add("|---|---|---|")
    add("| `convertTo` | unit ref | 转换/升级后的目标单位 ID；本项目会生成对应的右侧操作按钮并在执行后原地替换单位 |")
    add("| `text` / `text_zh` | string | 按钮显示文字，优先 `text_zh` |")
    add("| `description` / `description_zh` | string | 行为说明 |")
    add("| `displayType` | string | `upgrade` / `action` / `queueUnit` 等显示类型 |")
    add("| `price` | resources | 执行行为消耗的多资源价格 |")
    add("| `buildSpeed` | duration | 原版行为耗时（`10s` 等）；转换期间单位显示进度条与“升级中/转换中”状态，计时结束后才变为目标单位 |")
    add("| `isVisible` | bool / logic | 是否显示在操作栏；`false` 或条件不满足时从 UI 隐藏 |")
    add("| `isActive` | bool / logic | 是否可用；`false` 时按钮禁用并在悬停提示中显示原因 |")
    add("| `isLocked` / `isLockedAlt` / `isLockedAlt2` | bool / logic | 锁定条件；支持 `true/false` 及常见 `if self.resource(type=\"grade\") < 2`、`self.energy < 20`、`self.isAttacking()`、`self.transportingCount(lessThan=1)` 等条件求值 |")
    add("| `isLockedMessage` / `isLockedAltMessage` / `isLockedAlt2Message` | string | 锁定提示（支持 `_zh` 多语言字段） |")
    add("| `addResources` | resources | 执行完成后添加的资源，例如 `grade=3`、`shield=500`；`hp/shield/energy` 作用于单位自身，其余进入全局资源 |")
    add("| `addEnergy` | float | 执行完成后增加/减少单位能量 |")
    add("| `onlyOneUnitAtATime` | bool | 选中多个同类单位时只对首个单位执行 |")
    add("| `pos` | float | 操作栏排序，越小越靠前 |")
    add("| `spawnUnits` / `fireTurretXAtGround` / `setResourcesWithLogic` / `deleteSelf` | — | 已解析并在悬停提示中展示；当前版本会显示为禁用并说明暂未支持该效果 |")
    add("")
    add("> `[hiddenAction_NAME]` 是自动触发器，不会出现在操作栏；带 `autoTrigger` 的 action 同样不会出现在操作栏。")
    add("> 建造/生产选项来自 `[canBuild_NAME]` 时，支持 `pos` 排序、`isVisible`、`isLocked`、`isLockedMessage` 等条件；悬停操作按钮会显示所需资金、属性、描述与当前可用状态/原因。")
    add("")
    add("### 资源 INI")
    add("")
    add("| 字段 | 类型 | 说明 |")
    add("|---|---|---|")
    add("| `[global_resource] name` | string | 资源 ID |")
    add("| `displayName` | string | UI 显示名称 |")
    add("| `displayNameShort` | string | 小 UI 使用的短名称/符号 |")
    add("| `displayColor` | color | 局内显示颜色 |")
    add("| `hidden` | bool | 是否对玩家隐藏 |")
    add("| `displayWhenZero` | bool | 数值为 0 时是否显示 |")
    add("| `displayRoundedDown` | bool | 是否按整数显示 |")
    add("| `priority` | float | 同名资源定义冲突时优先级高者生效 |")
    add("| `[global_resource_NAME]` / `.template` | section | 也支持命名资源段；`UnitDB` 会扫描 `.ini` 与 `.template` 文件 |")
    add("")
    add("## 单位换算与限制")
    add("")
    add("- 原表：1 格 = 20px，1 秒 = 60 逻辑帧。")
    add("- 本项目：1 格 = 40px，时间统一用秒。")
    add("- 原表的 `moveSpeed` 等速度是“每帧像素”，复制到本项目不能直接照抄，需要按 40px 格子和 60 帧/秒换算。")
    add("- 本项目实现的是上面列出的字段子集；原表其他字段先作为参考，使用前需要在 `UnitDB.gd` / `unit.gd` 里增加支持。")
    add("- 建筑三种范围互不相同：`footprint` 是阻挡单位的碰撞箱/寻路障碍，`constructionFootprint` 是阻止其他建筑放置的占用空间（单位可通过），`displayFootprint` 是选择框与放置预览显示的框；三者都按相对建筑锚点格的 `左,上,右,下` 解析，支持非对称与取反（空白）。")
    add("- 所有单位/建筑共用唯一的通用 [Unit.tscn](Unit.tscn) 模板；`UnitDB.create_unit_node()` 实例化它，`unit.gd` 按 INI 生成全部子节点，不需要为每个单位建 `.tscn`。")
    add("- 素材路径必须来自 ASSETS.md；不要引用原项目的 `.tsx` / `.tmx` / 旧 `.tscn`。")
    add("- 尚未实现的原始字段：空中/水下移动、战争迷雾、运输、action/trigger 脚本、任意特效、自动建造、多炮塔。它们会作为数据保留参考，但当前运行时不会生效。")
    add("")
    add("## 常用字段速查")
    add("")
    add("| 章节 | 关键字段 | 用途 |")
    add("|---|---|---|")
    add("| 核心 [core] | `name` `displayName` `price` `mass` `maxHp` `isBuilding` `isBuilder` `footprint` `generation_credits` `generation_delay` `radius` `tags` | 单位基础属性、经济、建筑占地、标签 |")
    add("| 图像 [graphics] | `image` `imageScale` `total_frames` `image_turret` `image_top` `healthBarOffsetY` `buildBeam` | 车体、炮塔、建筑上层、血条偏移与建造光束 |")
    add("| 运动 [movement] | `maxSpeed` `acceleration` `deceleration` `turnSpeed` `stopDistance` | 速度、加速度、转向 |")
    add("| 攻击 [attack] | `attackRange` `attackCooldown` `attackDamage` | 攻击范围、冷却与伤害 |")
    add("| 炮塔 [turret_1] | `rotationSpeed` `fireInterval` `attackRange` `warmupTime` `recoil*` `projectile` | 炮塔转向、射速、前摇、后坐力 |")
    add("| 抛射体 [projectile_1] | `flightSpeed` `damage` `directDamage` `areaDamage` `areaRadius` `lifetime` `homing` `image` | 子弹/炮弹飞行、伤害与贴图 |")
    add("| 资源 [global_resource] | `displayName` `displayNameShort` `displayColor` `hidden` `displayWhenZero` | 资源名称、颜色与显示规则 |")
    add("")
    add("## 当前单位数据")
    add("")
    add("| ID | 显示名 | 价格 | 生命 | 质量 | 速度 | 建筑 | 攻击 | 生产 | 产钱 | 建造选项 |")
    add("|---|---|---:|---:|---:|---:|---|---|---|---|---|")
    for unit_id, (ini_sections, _path) in units.items():
        core = ini_sections.get("core", {})
        movement = ini_sections.get("movement", {})
        add("| `{}` | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} |".format(
            unit_id,
            md_cell(core.get("displayName", unit_id)),
            md_cell(core.get("price", "—")),
            md_cell(core.get("maxHp", "—")),
            md_cell(core.get("mass", "—")),
            md_cell(movement.get("maxSpeed", core.get("speed", "—"))),
            md_cell(core.get("isBuilding", "—")),
            md_cell(core.get("canAttack", "—")),
            md_cell(core.get("producesUnit", "—")),
            md_cell(core.get("generation_credits", "—")),
            md_cell(core.get("canBuild", "—")),
        ))
    add("")
    add("## 当前资源数据")
    add("")
    add("| ID | 显示名 | 短名 | 颜色 | 隐藏 | 零时显示 |")
    add("|---|---|---|---|---|---|")
    for resource_id, (section, _path) in resources.items():
        add("| `{}` | {} | {} | {} | {} | {} |".format(
            resource_id,
            md_cell(section.get("displayName", resource_id)),
            md_cell(section.get("displayNameShort", "—")),
            md_cell(section.get("displayColor", "—")),
            md_cell(section.get("hidden", "—")),
            md_cell(section.get("displayWhenZero", "—")),
        ))
    add("")
    add("### 单位 INI 原文")
    add("")
    for _unit_id, (_sections, path) in units.items():
        add(f"#### `{path.relative_to(ROOT).as_posix()}`")
        add("")
        ini_text = path.read_text(encoding="utf-8")
        fence = fence_for(ini_text)
        add(fence + "ini")
        add(ini_text.rstrip())
        add(fence)
        add("")
    add("### 资源 INI 原文")
    add("")
    for _resource_id, (_section, path) in resources.items():
        add(f"#### `{path.relative_to(ROOT).as_posix()}`")
        add("")
        ini_text = path.read_text(encoding="utf-8")
        fence = fence_for(ini_text)
        add(fence + "ini")
        add(ini_text.rstrip())
        add(fence)
        add("")

    add("## 新增 / 修改单位的流程")
    add("")
    add("1. 从 [ASSETS.md](ASSETS.md) 选一张允许的 `.png` 贴图，不能猜路径。")
    add("2. 在 `mods/core/units/` 新建或复制一个 `<id>.ini`，不需要新建 `.tscn`。")
    add("   - `[core]`：`name`、`displayName`、`price`、`maxHp`、`mass`、`isBuilding`、`isBuilder`、`tags`")
    add("   - `[graphics]`：`image`、`imageScale`；有炮塔时加 `image_turret`；建筑可加 `image_top`")
    add("   - `[movement]`：可移动单位的 `maxSpeed` / `acceleration` / `deceleration` / `turnSpeed`")
    add("   - `[attack]` / `[turret_1]` / `[projectile_1]`：攻击单位填写射程、冷却、炮塔与抛射体")
    add("   - 建造者：`isBuilder=true` + `canBuild=extractor,landFactory` + `buildRate` / `buildContactRange`")
    add("   - 建筑：`isBuilding=true` + `footprint`，需要生产时填 `canProduction` / `producesUnit` / `productionInterval`")
    add("3. 新增资源时，在 `mods/core/resources/` 新建 `<resource>.ini`，使用 `[global_resource]` 配置名称、颜色与可见性。")
    add("4. 在 [scripts/game_map.gd](scripts/game_map.gd) 的 `_spawn_economy()` 里引用初始单位，")
    add("   或把 ID 填入生产/建造列表。")
    add("5. HUD 会根据 `canBuild` / `canProduction` 自动显示操作按钮。")
    add("6. 生产建筑会自动加入 `production_buildings` 组，用于游戏结束判定。")
    add("7. 修改后运行 `python tools/generate_mods_md.py` 刷新本文档。")
    add("")
    add("## 当前素材映射")
    add("")
    add("| 用途 | 素材路径 |")
    add("|---|---|")
    add("| 基地 | `res://assets/units/outpost/outpost.png` |")
    add("| 资源收集器 | `res://assets/units/extractor/extractor.png` |")
    add("| 兵工厂 | `res://assets/units/mech_factory/mechFactoryBottom.png` + `mechFactoryTop.png` |")
    add("| 建造者 | `res://assets/units/mech_engineer/body.png` |")
    add("| 坦克车体 | `res://assets/units/tanks/tank.png` |")
    add("| 坦克炮塔 | `res://assets/units/tanks/tank_turret.png` |")
    add("| 矿点 / 资源图标 | `res://assets/units/resource_deposits/crystal.png` |")
    add("| 资金图标 | `res://assets/units/resource_deposits/creditsCrate.png` |")
    add("| 抛射体 | `res://assets/units/experimental_carrier/projectile.png` |")
    add("| 尾焰 | `res://assets/units/shared/glow_sharp.png` + `spark.png` |")
    add("")
    add("## 经济与规则")
    add("")
    add("- 玩家初始资金：500")
    add("- 基地：每秒 +1 资金；可生产建造者")
    add("- 资源收集器：每秒 +3 资金")
    add("- 兵工厂：可生产坦克")
    add("- 建造者：可建造资源收集器 / 兵工厂")
    add("- 预建造放置不扣资源；建造者抵达工地并真正开始施工时才扣除建筑的资源造价；资源不足时建造者在工地等待。生产单位加入生产队列时按单位逐个扣款")
    add("- 建造：建筑先进入“建造中”，建造者走到 `buildContactRange` 内发射光束，按 `buildRate` 推进进度；建筑贴图从透明逐渐变实，下方显示蓝色进度条")
    add("- 建造可以中断：移动建造者会停止施工，建筑保留进度；选中建造者后右键未完成建筑可继续建造")
    add("- 多选建造者：所有选中的建造者会共同建造 / 继续建造同一建筑，施工进度按建造者数量叠加")
    add("- 修理：选中建造者后右键受损的己方建筑，建造者靠近后发射光束，按 `repairRate` 恢复生命；多个建造者可以同时修理")
    add("- 生产队列：每次点击生产按钮，为每个选中的同类生产建筑追加一个单位；一次只生产一个，完成后自动开始队列中的下一个")
    add("- 多选生产建筑：可同时下达生产指令，例如选中两个基地各生产一个建造者，最终得到两个建造者")
    add("- 生产：建筑按 `productionInterval` 推进生产进度，下方显示橙色进度条；完成后单位从建筑下方出口出现并默认向下走出")
    add("- 集结点：选中已建成的生产建筑后右键地面设置集结点，之后生产的单位会自动前往该点；只显示集结点连线，不显示圆点，选中建筑时显示直线，取消选中后隐藏连线")
    add("- 建造预览：放置模式下建筑预览跟随鼠标；可放置时为绿色，地形不可建、超出建造范围、位置被占用或资金不足时为红色")
    add("- 预建造：放置模式下按住左键拖拽可连续安排多个建造位置；按住 Shift 放置后不会退出放置模式；右键或 Esc 结束。每次放置都会加入选中建造者的建造队列，建造者按顺序逐个建造")
    add("- 预建造建筑以较低透明度显示，轮到建造时随进度淡入")
    add("- 生产按钮：普通点击生产 1 个；按住 Shift 点击一次最多加入 5 个（受当前资金限制）；按钮右上角显示当前待生产数量（包含正在生产的那一个，数量为 1 时也显示）")
    add("- 抛射物：独立于碰撞图层飞行，途中不会命中或伤害其他单位；只有抵达目标点时才会结算直接伤害/范围伤害。追踪弹会持续更新目标点，目标提前死亡时飞向最后已知位置")
    add("- 地图：64×36 格，包含雪原、冰湖、岩浆盆地、悬崖、河流与桥梁等不同区域")
    add("- 岩浆边界：单位允许最多 10 像素压入与可行走地块相邻的岩浆边缘，避免在岩浆边卡死")
    add("- 双击己方单位：选中当前相机视口内所有同类型己方单位（不是整张地图）")
    add("- 建造 / 生产操作按钮位于右侧单位面板，88×88 正方形、一排两个，显示对应建筑 / 单位的预览图；资金不足时按钮灰化且不可点击")
    add("- 资金显示为 `$当前资金 (+每秒收入)`；每秒收入为所有已建成产钱建筑的 `generation_credits / generation_delay` 之和")
    add("- 资源收集器不属于生产建筑；基地和兵工厂属于")
    add("- 某阵营所有生产建筑被摧毁后，该阵营失败")
    add("- 敌方 AI：拥有独立资金池（默认 600 起）和独立收入；会自动生产建造者、修建资源收集器/兵工厂、生产坦克")
    add("- 敌方 AI 的生产建筑会自动设置集结点，新生产的单位先到集结点集合；兵力达到阈值（默认 5）后成波进攻玩家基地")
    add("- 敌方 AI 会优先回防靠近其基地的玩家单位，并尝试重建被摧毁的资源收集器/兵工厂")
    add("- 敌方 AI 的参数位于 `scripts/enemy_commander.gd`：`starting_credits`、`collector_target`、`arsenal_target`、`attack_threshold` 等（内部变量名，实际建筑 ID 为 `extractor` / `landFactory`）")
    add("")
    add("## 代码表（完整，按原表章节）")
    add("")
    total_rows = sum(len(section["rows"]) for section in sections)
    add(f"> 下面是 Excel `代码表HX` 的全部有效条目，共 {len(sections)} 个章节、{total_rows} 条代码。原表的 `#====` 分隔说明以引用形式保留。")
    add("")
    add("目录：")
    for idx, section in enumerate(sections, 1):
        add(f"{idx}. {section['name']} {section['tag']}")
    add("")

    for section in sections:
        add(f"### {section['name']} {section['tag']}")
        add("")
        for note in section["notes"]:
            add(f"> {md_cell(note)}")
            add("")
        add("| 代码 | 翻译 | 类型 | 说明 | 示例 |")
        add("|---|---|---|---|---|")
        for code, translation, description, example, value_type in section["rows"]:
            add("| {} | {} | {} | {} | {} |".format(
                md_code(code),
                md_cell(translation),
                md_cell(value_type),
                md_cell(description),
                md_cell(example),
            ))
        add("")

    add("## 附录 A：参数表（原表）")
    add("")
    add("> 原表是多列并排的参数集合，下面按“非空单元格用 ` | ` 连接”的方式保留原始内容。")
    add("")
    param_rows = raw_sheet(workbook["参数表"])
    param_text = "\n".join(param_rows)
    fence = fence_for(param_text)
    add(fence + "text")
    add(param_text)
    add(fence)
    add("")

    add("## 附录 B：相关知识与示例（原表）")
    add("")
    knowledge_rows = raw_sheet(workbook["相关知识与示例"])
    knowledge_text = "\n".join(knowledge_rows)
    fence = fence_for(knowledge_text)
    add(fence + "text")
    add(knowledge_text)
    add(fence)
    add("")

    add("## 附录 C：备注和说明（原表）")
    add("")
    notes_rows = raw_sheet(workbook["备注和说明"])
    notes_text = "\n".join(notes_rows)
    fence = fence_for(notes_text)
    add(fence + "text")
    add(notes_text)
    add(fence)
    add("")

    OUT.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"Wrote {OUT}")
    print(f"sections={len(sections)} code_rows={total_rows} size={OUT.stat().st_size} bytes")
    workbook.close()


if __name__ == "__main__":
    main()