GLOBAL.setmetatable(env, {__index = function(t, k) return GLOBAL.rawget(GLOBAL, k) end})

local last_deployer = {}

local function DebugPrint(sth)
    print("[DEBUG][ReplantCyclesModify] "..sth)
end

local function GrowthOptimization(inst)

    if not TheNet or not TheNet:GetIsServer() then return end

    inst:DoTaskInTime(0,function()
        if inst.components.pickable then
            if inst.components.pickable.transplanted and inst.components.pickable.max_cycles ~= nil and inst.components.pickable.max_cycles ~= 999 then
                local x, y, z = inst.Transform:GetWorldPosition()
                local doer = last_deployer[x..", "..y..", "..z]
                -- DebugPrint"Set Max Cycles to 999"
                inst.components.pickable.max_cycles = 999
                if inst.components.pickable:IsBarren() then
                    -- DebugPrint"Fertilizer it"
                    inst.components.pickable.cycles_left = inst.components.pickable.max_cycles
                    inst.components.pickable:MakeEmpty()
                    if doer ~= nil then
                        TheWorld:DoTaskInTime(0, function() TheWorld:PushEvent("CHEVO_fertilized", {target = inst, doer = doer}) end)
                    end
                else
                    inst.components.pickable.cycles_left = inst.components.pickable.max_cycles
                end
            end
        end
    end)

    if inst.components.witherable then
        inst.components.witherable:Enable(false)
    end
    inst:AddTag("wildfireprotected")
end

--[[
TUNING.BERRY_REGROW_INCREASE = 0
TUNING.BERRY_REGROW_VARIANCE = 0

TUNING.BERRY_JUICY_REGROW_INCREASE = 0
TUNING.BERRY_JUICY_REGROW_VARIANCE = 0
]]

AddPrefabPostInit("grass", GrowthOptimization)
AddPrefabPostInit("berrybush", GrowthOptimization)
AddPrefabPostInit("berrybush2", GrowthOptimization)
AddPrefabPostInit("berrybush_juicy", GrowthOptimization)
AddPrefabPostInit("bananabush", GrowthOptimization)
AddPrefabPostInit("monkeytail", GrowthOptimization)
AddPrefabPostInit("rock_avocado_bush", GrowthOptimization)

AddSimPostInit(function()
    if TheWorld then
        TheWorld:ListenForEvent("itemplanted", function(world, data)
            local doer = data.doer
            local x, y, z = data.pos:Get()
            last_deployer[x..", "..y..", "..z] = doer
            TheWorld:DoTaskInTime(1, function()
                last_deployer[x..", "..y..", "..z] = nil
            end)
        end)
    end
end)
