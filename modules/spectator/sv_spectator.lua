-- sv_spectator.lua
-- FINAL Breach-style spectator system (noclip, no interaction)

if not SERVER then return end

-- =========================
-- HELPERS
-- =========================

local function IsSpectator(ply)
    return IsValid(ply) and ply:Team() == TEAM_SPECTATOR
end

local function ApplySpectatorState(ply)
    if not IsValid(ply) then return end

    ply:SetTeam(TEAM_SPECTATOR)

    -- полностью выключаем игрока
    ply:StripWeapons()
    ply:GodEnable()

    -- нет модели
    ply:SetNoDraw(true)
    ply:DrawShadow(false)

    -- noclip (свободный полёт)
    ply:SetMoveType(MOVETYPE_NOCLIP)

    -- никакой физики
    ply:SetSolid(SOLID_NONE)
    ply:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)

    -- фиктивное здоровье
    ply:SetHealth(1)
    ply:SetMaxHealth(1)
end

local function ApplyAliveState(ply)
    if not IsValid(ply) then return end

    ply:GodDisable()
    ply:SetNoDraw(false)
    ply:DrawShadow(true)

    ply:SetMoveType(MOVETYPE_WALK)
    ply:SetSolid(SOLID_BBOX)
    ply:SetCollisionGroup(COLLISION_GROUP_PLAYER)
end

-- =========================
-- INITIAL SPAWN
-- =========================
-- Любой вход → наблюдатель
-- Роли выдаются ТОЛЬКО логикой раунда

hook.Add("PlayerInitialSpawn", "Breach_Spec_Initial", function(ply)
    timer.Simple(0, function()
        if not IsValid(ply) then return end
        ply:SetTeam(TEAM_SPECTATOR)
        ply:Spawn()
    end)
end)

-- =========================
-- DEATH → SPECTATOR
-- =========================

hook.Add("PlayerDeath", "Breach_Spec_Death", function(ply)
    timer.Simple(0, function()
        if IsValid(ply) then
            ply:SetTeam(TEAM_SPECTATOR)
            ply:Spawn()
        end
    end)
end)

-- =========================
-- SPAWN (КЛЮЧЕВО)
-- =========================

hook.Add("PlayerSpawn", "Breach_Spec_Apply", function(ply)
    if IsSpectator(ply) then
        ApplySpectatorState(ply)
    else
        ApplyAliveState(ply)
    end
end)

-- =========================
-- FORCE NOCLIP (ANTI-WALK FIX)
-- =========================
-- Движок иногда возвращает WALK — мы это жёстко ломаем

hook.Add("SetupMove", "Breach_Spec_ForceNoclip", function(ply, mv, cmd)
    if not IsSpectator(ply) then return end

    if ply:GetMoveType() ~= MOVETYPE_NOCLIP then
        ply:SetMoveType(MOVETYPE_NOCLIP)
    end
end)

-- =========================
-- BLOCK INTERACTION
-- =========================

hook.Add("PlayerUse", "Breach_Spec_NoUse", function(ply)
    if IsSpectator(ply) then return false end
end)

hook.Add("KeyPress", "Breach_Spec_BlockUse", function(ply, key)
    if IsSpectator(ply) and key == IN_USE then
        return false
    end
end)

hook.Add("PlayerCanPickupWeapon", "Breach_Spec_NoPickup", function(ply)
    if IsSpectator(ply) then return false end
end)

hook.Add("CanPlayerSuicide", "Breach_Spec_NoSuicide", function(ply)
    if IsSpectator(ply) then return false end
end)

hook.Add("EntityTakeDamage", "Breach_Spec_NoDamage", function(ent)
    if ent:IsPlayer() and IsSpectator(ent) then
        return true
    end
end)

-- =========================
-- VOICE CHAT
-- =========================

hook.Add("PlayerCanHearPlayersVoice", "Breach_Spec_Voice", function(listener, talker)
    if IsSpectator(listener) then
        return true, true -- наблюдатели слышат всех
    end

    if IsSpectator(talker) then
        return false, false -- живые не слышат наблюдателей
    end
end)

-- =========================
-- TEXT CHAT
-- =========================

hook.Add("PlayerSay", "Breach_Spec_Chat", function(ply, text)
    if not IsSpectator(ply) then return end

    for _, v in ipairs(player.GetAll()) do
        if IsSpectator(v) then
            v:ChatPrint("[SPECTATOR] " .. ply:Nick() .. ": " .. text)
        end
    end

    return ""
end)

-- =========================
-- NEXT ROUND RESPAWN
-- =========================

