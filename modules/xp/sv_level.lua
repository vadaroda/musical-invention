util.AddNetworkString("Breach_LevelSync")

hook.Add("PlayerInitialSpawn", "Breach_InitLevel", function(ply)
    ply:SetNWInt("Breach_Level", 1)
end)

function Breach_AddXP(ply, amount)
    local level = ply:GetNWInt("Breach_Level", 1)
    local xp = ply:GetNWInt("Breach_XP", 0)

    xp = xp + amount
    local need = 400 * level

    while xp >= need do
        xp = xp - need
        level = level + 1
        need = 400 * level
    end

    ply:SetNWInt("Breach_Level", level)
    ply:SetNWInt("Breach_XP", xp)
end
