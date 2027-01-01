local _G = GLOBAL

local MAX_CYCLES = GetModConfigData("max_cycles")
if MAX_CYCLES == nil then
    MAX_CYCLES = 0 -- 0 = 原版原生无限循环 (cycles_left = nil)
end

local AUTO_FERTILIZE = GetModConfigData("auto_fertilize")
if AUTO_FERTILIZE == nil then
    AUTO_FERTILIZE = true
end

-- "all" | "transplanted" | "off"
local NO_WITHER_MODE = GetModConfigData("no_wither")
if NO_WITHER_MODE == nil then
    NO_WITHER_MODE = "all"
end

local PREVENT_BERRY_SLOWDOWN = GetModConfigData("prevent_berry_slowdown")
if PREVENT_BERRY_SLOWDOWN == nil then
    PREVENT_BERRY_SLOWDOWN = true
end

local TARGET_PLANTS = {
    "grass",
    "berrybush",
    "berrybush2",
    "berrybush_juicy",
    "bananabush",
    "monkeytail",
    "rock_avocado_bush",
}

local BERRY_BUSH_VANILLA_CYCLES = {
    berrybush = function() return _G.TUNING.BERRYBUSH_CYCLES or 3 end,
    berrybush2 = function() return _G.TUNING.BERRYBUSH_CYCLES or 3 end,
    berrybush_juicy = function() return _G.TUNING.BERRYBUSH_JUICY_CYCLES or 3 end,
}

-- 同步透传当前移植玩家：DST 服务端 Lua 单线程串行执行，配 prev 压栈/弹栈避免重入串台
local active_deployer = nil

local function SafeMakeEmpty(inst)
    local pickable = inst.components.pickable
    if pickable == nil then
        return
    end
    if _G.POPULATING then
        -- bananabush / rock_avocado_bush 的 makeemptyfn 在 POPULATING=true 时会跳过 StartGrowing()
        inst:DoTaskInTime(0, function(ent)
            if ent:IsValid() and ent.components.pickable ~= nil and not ent.components.pickable:CanBePicked() then
                ent.components.pickable:MakeEmpty()
            end
        end)
    else
        pickable:MakeEmpty()
    end
end

local function DisableWitherable(inst)
    local witherable = inst.components.witherable
    if witherable == nil or witherable._replant_cycles_disabled then
        return
    end
    witherable._replant_cycles_disabled = true

    if witherable:IsWithered() then
        witherable:ForceRejuvenate()
    end
    witherable:Enable(false)

    -- 实例级覆写：不移除 witherable 组件（避免 bananabush/rock_avocado_bush OnLoad 崩服），
    -- 保留 "witherable" 标签（不破坏灭火器紧急模式），不挂多余的 "wildfireprotected" 标签，
    -- 阻止读档/施肥重启枯萎，且令 CanWither=false 彻底避免灭火器白喷雪球耗油
    witherable.Enable = function() end
    witherable.ForceWither = function() end
    witherable.CanWither = function() return false end

    local old_onload = witherable.OnLoad
    witherable.OnLoad = function(self, data, ...)
        if old_onload ~= nil then
            old_onload(self, data, ...)
        end
        if self:IsWithered() then
            inst:DoTaskInTime(0, function(ent)
                if ent:IsValid() and ent.components.witherable ~= nil and ent.components.witherable:IsWithered() then
                    ent.components.witherable:ForceRejuvenate()
                end
            end)
        end
    end
end

local function ApplyCycles(inst, is_fresh_transplant)
    local pickable = inst.components.pickable
    if pickable == nil or not pickable.transplanted then
        return
    end

    local was_barren = pickable:IsBarren()

    if MAX_CYCLES == 0 then
        -- 仅将 cycles_left 置 nil（绝对保留 max_cycles 为原版数字，防止 berrybush 算术报错）
        if is_fresh_transplant then
            if AUTO_FERTILIZE then
                pickable.cycles_left = nil
                if was_barren then
                    SafeMakeEmpty(inst)
                end
            end
        elseif was_barren then
            if AUTO_FERTILIZE then
                pickable.cycles_left = nil
                SafeMakeEmpty(inst)
            end
        else
            -- Lua 存档表不保存 nil，读档时 cycles_left 会回退为构造期初始值，此处恢复无限循环
            pickable.cycles_left = nil
        end
    else
        local needs_upgrade = pickable.max_cycles ~= MAX_CYCLES
        if needs_upgrade or is_fresh_transplant then
            pickable.max_cycles = MAX_CYCLES
            if is_fresh_transplant then
                if AUTO_FERTILIZE then
                    pickable.cycles_left = MAX_CYCLES
                    if was_barren then
                        SafeMakeEmpty(inst)
                    end
                end
            elseif was_barren then
                if AUTO_FERTILIZE then
                    pickable.cycles_left = MAX_CYCLES
                    SafeMakeEmpty(inst)
                end
            else
                -- 仅当 max_cycles 发生变化（如旧档迁移）时同步上限，不覆盖同配置下已消耗的进度
                pickable.cycles_left = MAX_CYCLES
            end
        end
    end

    if NO_WITHER_MODE == "transplanted" then
        DisableWitherable(inst)
    end
end

local function WrapBerryRegenTime(inst)
    -- 无限模式 (MAX_CYCLES == 0) 下 cycles_left=nil，原版 berrybush.lua 本就恒按最快速度生长，无需包装
    if not PREVENT_BERRY_SLOWDOWN or MAX_CYCLES == 0 then
        return
    end
    local pickable = inst.components.pickable
    local vanilla_cycles_fn = BERRY_BUSH_VANILLA_CYCLES[inst.prefab]
    if pickable == nil or vanilla_cycles_fn == nil then
        return
    end

    local is_juicy = inst.prefab == "berrybush_juicy"
    pickable.getregentimefn = function(ent)
        local p = ent.components.pickable
        local base = is_juicy and _G.TUNING.BERRY_JUICY_REGROW_TIME or _G.TUNING.BERRY_REGROW_TIME
        local inc = is_juicy and _G.TUNING.BERRY_JUICY_REGROW_INCREASE or _G.TUNING.BERRY_REGROW_INCREASE
        local var = is_juicy and _G.TUNING.BERRY_JUICY_REGROW_VARIANCE or _G.TUNING.BERRY_REGROW_VARIANCE
        if p == nil or p.max_cycles == nil or p.max_cycles <= 0 or p.cycles_left == nil then
            return base + var * math.random()
        end
        -- 按已消耗比例映射到原版循环区间，保留真实衰减手感同时杜绝高循环次数下再生时间爆炸
        local ratio = math.max(0, math.min(1, 1 - (p.cycles_left / p.max_cycles)))
        local scaled_passed = ratio * vanilla_cycles_fn()
        return base + inc * scaled_passed + var * math.random()
    end
end

local function OptimizePlant(inst)
    if not _G.TheWorld.ismastersim then
        return
    end

    local pickable = inst.components.pickable
    if pickable ~= nil then
        WrapBerryRegenTime(inst)

        local old_ontransplantfn = pickable.ontransplantfn
        pickable.ontransplantfn = function(ent, ...)
            if old_ontransplantfn ~= nil then
                old_ontransplantfn(ent, ...)
            end
            local doer = active_deployer
            ApplyCycles(ent, true)
            if AUTO_FERTILIZE and doer ~= nil and doer:IsValid() then
                _G.TheWorld:DoTaskInTime(0, function()
                    if ent:IsValid() and doer:IsValid() then
                        _G.TheWorld:PushEvent("CHEVO_fertilized", { target = ent, doer = doer })
                    end
                end)
            end
        end

        local old_onload = pickable.OnLoad
        pickable.OnLoad = function(self, data, ...)
            if old_onload ~= nil then
                old_onload(self, data, ...)
            end
            ApplyCycles(self.inst, false)
        end

        if MAX_CYCLES == 0 then
            -- 兼容「关闭自动免施肥 + 开启无限循环」：手动施肥后原版会把 cycles_left 设回 max_cycles，此处改回 nil
            local old_fertilize = pickable.Fertilize
            pickable.Fertilize = function(self, fertilizer, doer, ...)
                local ret = old_fertilize(self, fertilizer, doer, ...)
                if ret and self.transplanted then
                    self.cycles_left = nil
                end
                return ret
            end
        end
    end

    if NO_WITHER_MODE == "all" then
        DisableWitherable(inst)
    end
end

local function WrapPlantableDeploy(inst)
    if not _G.TheWorld.ismastersim then
        return
    end
    local deployable = inst.components.deployable
    if deployable == nil or deployable.ondeploy == nil then
        return
    end
    local old_ondeploy = deployable.ondeploy
    deployable.ondeploy = function(item, pt, deployer, rot, ...)
        local prev = active_deployer
        active_deployer = deployer
        local ok, r1, r2, r3 = _G.pcall(old_ondeploy, item, pt, deployer, rot, ...)
        active_deployer = prev
        if not ok then
            _G.error(r1, 0)
        end
        return r1, r2, r3
    end
end

for _, prefab in ipairs(TARGET_PLANTS) do
    AddPrefabPostInit(prefab, OptimizePlant)
    AddPrefabPostInit("dug_" .. prefab, WrapPlantableDeploy)
end
