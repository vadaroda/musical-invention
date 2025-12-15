-- sv_xp.lua
AddCSLuaFile()

local PLAYER = FindMetaTable("Player")

function PLAYER:GetLevel()
    return self:GetNWInt("Breach_Level", 1)
end

function PLAYER:GetXP()
    return self:GetNWInt("Breach_XP", 0)
end

function PLAYER:AddXP(amount)
    local xp = self:GetXP() + amount
    local lvl = self:GetLevel()

    local need = 400 * lvl
    if xp >= need then
        xp = xp - need
        lvl = lvl + 1
        self:SetNWInt("Breach_Level", lvl)
    end

    self:SetNWInt("Breach_XP", xp)
end

hook.Add("PlayerDeath", "Breach_XP_OnDeath", function(victim, _, attacker)
    if IsValid(attacker) and attacker:IsPlayer() then
        attacker:AddXP(50)
    end
end)
