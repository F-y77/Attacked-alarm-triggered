GLOBAL.setmetatable(env, { __index = function(t, k) return GLOBAL.rawget(GLOBAL, k) end })

local COOLDOWN_KEY = "_attacked_alarm_last_time"

local function OnPlayerAttacked(player, data)
    if player == nil or not player:HasTag("player") then
        return
    end

    if not TheNet or not TheNet:GetIsServer() then
        return
    end

    local cooldown = GetModConfigData and GetModConfigData("cooldown") or 10
    local repeat_times = GetModConfigData and GetModConfigData("repeat_times") or 2
    local now = GetTime()

    if player[COOLDOWN_KEY] and (now - player[COOLDOWN_KEY]) < cooldown then
        return
    end
    player[COOLDOWN_KEY] = now

    -- 攻击者信息（可能为 nil，比如环境伤害）
    local attacker = data and data.attacker or nil

    local victim_name = player.name or (player.GetDisplayName and player:GetDisplayName()) or "某位玩家"
    local attacker_name = "未知来源"

    if attacker ~= nil then
        if attacker.name ~= nil and attacker.name ~= "" then
            attacker_name = attacker.name
        elseif attacker.prefab ~= nil then
            attacker_name = attacker.prefab
        end
    end

    local msg = string.format("%s 正在被 %s 攻击！需要支援！", victim_name, attacker_name)

    -- 按配置次数发送，每次间隔约 0.6 秒避免刷屏合并
    for i = 1, repeat_times do
        if i == 1 then
            TheNet:Announce(msg)
        else
            TheWorld:DoTaskInTime((i - 1) * 0.6, function()
                if TheNet then
                    TheNet:Announce(msg)
                end
            end)
        end
    end
end

local function HookPlayer(inst)
    if inst == nil or not inst:HasTag("player") then
        return
    end

    -- 避免重复监听
    if inst._attacked_alarm_hooked then
        return
    end
    inst._attacked_alarm_hooked = true

    inst:ListenForEvent("attacked", OnPlayerAttacked)
end

local function OnPlayerSpawned(world, player)
    HookPlayer(player)
end

AddPrefabPostInit("world", function(world) 
    if not TheWorld.ismastersim then
        return world
    end

    -- 给之后加入的玩家挂钩子
    world:ListenForEvent("ms_playerspawn", OnPlayerSpawned)

    -- 给已经在场上的玩家也挂上
    if AllPlayers ~= nil then
        for _, p in ipairs(AllPlayers) do
            HookPlayer(p)
        end
    end

    return world
end)