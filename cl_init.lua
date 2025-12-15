-- gamemode/cl_init.lua
include("shared.lua")
include("holohud2/add-ons/breach_elements.lua")
hook.Add("HUDShouldDraw", "Breach_HideHealthForSpectators", function(name)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if ply:Team() == TEAM_SPECTATOR then
        if name == "CHudHealth" or name == "CHudBattery" then
            return false
        end
    end
end)