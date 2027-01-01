local L = locale ~= "zh" and locale ~= "zhr" and locale ~= "zht"
name = L and "Replant Cycles 999" or "作物循环 999 次"
author = "ShadniW"
version = "1.0.2"
description = L and "version: "..version.."\n"..
[[
For self use, Set replant crops cycles to 999

affect on grass,  berry bush, banana bush and monkeytail
]] or "当前版本： "..version.."\n"..
[[
自用，修改移植作物的循环次数

对草，浆果丛，香蕉丛和猴尾草有影响
]]

api_version = 10 
client_only_mod = false
server_only_mod = true
all_clients_require_mod = false
dont_starve_compatible = false
dst_compatible = true
server_filter_tags = {"replant crops cycles"}
icon_atlas = "modicon.xml"
icon = "modicon.tex"
tags = {
    "Gameplay",
    "tweak",
    "item",
	"fun",
	"balance"
}
--[[
configuration_options = {
    {
        name = "tier_1_loot",
        label = "1st reward",
        hover = "(vanilla = 1 cutgrass, 1 twigs)",
        options = {
            { description = "default", data = "default" },
            { description = "more", data = "more" },
            { description = "tons", data = "tons" },
            { description = "vanilla", data = "vanilla" },
        },
        default = "default",
    },
    {
        name = "tier_2_loot",
        label = "2th reward",
        hover = "(vanilla = 1 rope, 1 cutstone)",
        options = {
            { description = "default", data = "default" },
            { description = "more", data = "more" },
            { description = "tons", data = "tons" },
            { description = "vanilla", data = "vanilla" },
        },
        default = "default",
    },
    {
        name = "tier_3_loot",
        label = "3th reward",
        hover = "(vanilla = 2 cave_banana)",
        options = {
            { description = "default", data = "default" },
            { description = "more", data = "more" },
            { description = "tons", data = "tons" },
            { description = "vanilla", data = "vanilla" },
        },
        default = "default",
    },
    {
        name = "tier_4_loot",
        label = "4th reward",
        hover = "(vanilla = 2 bananapop)",
        options = {
            { description = "default", data = "default" },
            { description = "more", data = "more" },
            { description = "tons", data = "tons" },
            { description = "vanilla", data = "vanilla" },
        },
        default = "default",
    },
    {
        name = "tier_5_loot",
        label = "5th reward",
        hover = "(vanilla = 2 goldnugget)",
        options = {
            { description = "default", data = "default" },
            { description = "more", data = "more" },
            { description = "tons", data = "tons" },
            { description = "vanilla", data = "vanilla" },
        },
        default = "default",
    },
    {
        name = "tier_6_loot",
        label = "6th Reward",
        hover = "(vanilla = 8 goldnugget)",
        options = {
            { description = "default", data = "default" },
            { description = "more", data = "more" },
            { description = "tons", data = "tons" },
            { description = "vanilla", data = "vanilla" },
        },
        default = "default",
    },
    {
        name = "tier_7_loot",
        label = "7th Reward",
        hover = "(vanilla = 1 redgem, 1 bluegem, 1 purplegem, 12 goldnugget)",
        options = {
            {
                description = "default",
                data = "default"
            },
            {
                description = "more",
                data = "more"
            },
            {
                description = "tons!",
                data = "tons"
            },
            { description = "vanilla", data = "vanilla" },
        },
        default = "default",
    },
    {
        name = "bdisable_rec",
        label = "disable spawning records",
        hover = "disables records from spawning when you win big",
        options = {
            {
                description = "Spawn",
                data = true,
            },
            {
                description = "Don't Spawn",
                data = false,
            },
        },
        default = true,
    },
}
]]
