local L = locale ~= "zh" and locale ~= "zhr" and locale ~= "zht"

name = L and "Replant Cycles 999" or "移植作物循环 999 次"
author = "ShadniW (Contributed by: Jiminai)"
version = "1.1.0"

description = L and ("version: " .. version .. "\n" .. [[
Customize harvest cycles, auto-fertilization, and summer withering for transplanted plants.

Supported plants:
- Grass, Berry Bush, Juicy Berry Bush, Banana Bush, Monkeytail, Stone Fruit Bush

Highlights:
- Unlimited cycles (vanilla cycles_left = nil) or custom cycle count (999 / 100 / 50 / 20)
- Optional auto-fertilization on transplant (still fires CHEVO_fertilized for Wickerbottom, etc.)
- Optional summer anti-wither without extra wildfireprotected tag conflicts or Flingomatic fuel waste
- Prevents berry bush regrowth slowdown under high cycle counts
]]) or ("当前版本：" .. version .. "\n" .. [[
自定义移植作物的可采摘循环次数、移植自动免施肥与夏季防枯萎。

生效植物（共 7 种）：
- 草、普通浆果丛、多汁浆果丛、香蕉丛、猴尾草、石果灌木

主要特性：
- 支持原生无限循环（cycles_left = nil）或自定义有限次数（999 / 100 / 50 / 20）
- 支持移植自动免施肥（同步触发老奶奶等施肥事件）
- 支持防夏季枯萎（不额外挂 wildfireprotected 标签避免与第三方灭火器 Mod 冲突，且不会让灭火器白喷雪球）
- 有限高循环次数下自动平滑浆果丛再生时间，避免越采长得越慢
]])

api_version = 10
client_only_mod = false
server_only_mod = true
all_clients_require_mod = false
dont_starve_compatible = false
dst_compatible = true

server_filter_tags = { "replant crops cycles" }
icon_atlas = "modicon.xml"
icon = "modicon.tex"

tags = {
    "Gameplay",
    "tweak",
    "item",
    "fun",
    "balance",
}

configuration_options = {
    {
        name = "max_cycles",
        label = L and "Transplant Cycles" or "移植循环次数",
        hover = L and "Harvest cycles before transplanted plants become barren. Unlimited uses vanilla cycles_left = nil."
            or "移植作物变为贫瘠前的可采摘次数。无限循环采用原版原生 cycles_left = nil 机制。",
        options = {
            { description = L and "Unlimited" or "无限循环", data = 0 },
            { description = "999", data = 999 },
            { description = "100", data = 100 },
            { description = "50", data = 50 },
            { description = "20", data = 20 },
        },
        default = 0,
    },
    {
        name = "auto_fertilize",
        label = L and "Auto Fertilize on Transplant" or "移植自动免施肥",
        hover = L and "Transplanted plants start growing immediately without needing fertilizer."
            or "开启后移植落地自动免施肥直接进入生长，并正常触发施肥成就/事件。",
        options = {
            { description = L and "Enabled" or "开启", data = true },
            { description = L and "Disabled" or "关闭", data = false },
        },
        default = true,
    },
    {
        name = "no_wither",
        label = L and "Prevent Summer Withering" or "夏季防枯萎范围",
        hover = L and "Prevents target plants from withering in summer and stops Flingomatics from wasting fuel on them."
            or "阻止目标植物夏季枯萎，同时避免雪球发射器对着它们白喷雪球耗油（着火仍正常灭火）。",
        options = {
            { description = L and "All (incl. Wild)" or "全部（含野生）", data = "all" },
            { description = L and "Transplanted Only" or "仅移植植物", data = "transplanted" },
            { description = L and "Disabled (Vanilla)" or "关闭（原版）", data = "off" },
        },
        default = "all",
    },
    {
        name = "prevent_berry_slowdown",
        label = L and "Prevent Berry Slowdown" or "防止浆果越采越慢",
        hover = L and "Scales berry bush regrowth penalty to vanilla range under high finite cycles (automatic in Unlimited mode)."
            or "高有限循环次数下将浆果丛再生时间惩罚按比例缩放回原版上限（无限模式下天然按最快速度生长）。",
        options = {
            { description = L and "Enabled" or "开启", data = true },
            { description = L and "Disabled (Vanilla)" or "关闭（原版）", data = false },
        },
        default = true,
    },
}
