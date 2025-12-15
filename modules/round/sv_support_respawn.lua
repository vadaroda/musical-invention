-- modules/round/sv_support_respawn.lua
AddCSLuaFile()
ROLE_SUPPORT = ROLE_SUPPORT or "mtf"
local SUPPORT_INTERVAL = 120 -- раз в 2 минуты

timer.Create("Breach_SupportRespawn", SUPPORT_INTERVAL, 0, function()
    if GetGlobalInt("Breach_RoundState") ~= ROUND_ACTIVE then return end
    table.Shuffle(specs)
    local specs = {}
    for _, ply in ipairs(player.GetAll()) do
        if ply:Team() == TEAM_SPECTATOR then
            table.insert(specs, ply)
        end
    end

    if #specs < 1 then return end

    local count = math.min(3, #specs)
    for i = 1, count do
        local ply = specs[i]
        local role = BREACH.Roles[ROLE_SUPPORT]

        ply:SetTeam(role.team)
        ply:SetModel(role.model)
        ply:Spawn()

        ply:SetHealth(role.health)
        ply:SetArmor(role.armor)

        for _, wep in ipairs(role.weapons) do
            ply:Give(wep)
        end
    end
end)
