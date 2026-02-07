GLOBAL.setmetatable(env, { __index = function(t, k) return GLOBAL.rawget(GLOBAL, k) end })
-- goat
local COOLDOWN_KEY = "_attacked_alarm_last_time" --冷却时间
local NEAR_TEAMMATE_RANGE_SQ = 30 * 30  -- 30 格距离的平方，用于快速比较 队友附近的那个

-- 根据预设生成求援消息 --你随便diy 记得modinfo.lua里也改一下
local MESSAGE_TEMPLATES = {
    default     = "%s 正在被 %s 攻击！需要支援！",
    short       = "%s 被攻击！",
    english     = "%s is under attack by %s! Help!",
    funny       = "救！有人打我了！",
    need_backup = "我需要支援！",           -- CS 梗
    save_me     = "救救救！",
    stop_hitting = "别打了别打了！",
    cant_hold   = "顶不住了！",
    ganked      = "有人 Gank 我！",
}

local function GetAnnounceMessage(victim_name, attacker_name)
    local preset = (GetModConfigData and GetModConfigData("message_preset")) or "default"
    local tpl = MESSAGE_TEMPLATES[preset] or MESSAGE_TEMPLATES.default
    return string.format(tpl, victim_name, attacker_name)
end

-- 检查附近是否有其他玩家（队友）
local function HasTeammateNearby(player)
    if not player or not player:IsValid() then
        return false
    end
    local x, y, z = player.Transform and player.Transform:GetWorldPosition()
    if not x then
        return false
    end
    for _, other in ipairs(AllPlayers or {}) do
        if other ~= player and other:IsValid() and other:HasTag("player") then
            local ox, oy, oz = other.Transform and other.Transform:GetWorldPosition()
            if ox then
                local dx, dy, dz = x - ox, y - oy, z - oz
                if (dx * dx + dy * dy + dz * dz) <= NEAR_TEAMMATE_RANGE_SQ then
                    return true
                end
            end
        end
    end
    return false
end

-- 头顶显示预警文字
local function ShowHeadWarning(player, msg)
    if not player or not player:IsValid() then
        return
    end
    local talker = player.components and player.components.talker
    if talker then
        talker:Say(msg, 3, true)
    end
end

local function OnPlayerAttacked(player, data)
    if player == nil or not player:HasTag("player") then
        return
    end

    if not TheNet or not TheNet:GetIsServer() then
        return
    end

    local near_teammates_only = GetModConfigData and GetModConfigData("near_teammates_only")
    if near_teammates_only then
        if not HasTeammateNearby(player) then
            return
        end
    end

    local cooldown = GetModConfigData and GetModConfigData("cooldown") or 10
    local repeat_times = GetModConfigData and GetModConfigData("repeat_times") or 2
    local head_warning = GetModConfigData and GetModConfigData("head_warning")
    local now = GetTime()

    if player[COOLDOWN_KEY] and (now - player[COOLDOWN_KEY]) < cooldown then
        return
    end
    player[COOLDOWN_KEY] = now

    -- 攻击者信息（可能为 nil，比如环境伤害） 上帝模式不会触发提示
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

    local msg = GetAnnounceMessage(victim_name, attacker_name)

    if head_warning then
        ShowHeadWarning(player, msg)
    end

    -- 按配置次数发送，每次间隔约 0.6 秒避免刷屏合并 你随便改秒数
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

    -- 给已经在场上的玩家也挂上 先有鸡再有蛋了属于是...
    if AllPlayers ~= nil then
        for _, p in ipairs(AllPlayers) do
            HookPlayer(p)
        end
    end

    return world
end)