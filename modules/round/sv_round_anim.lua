util.AddNetworkString("Breach_RoundFade")

local function FadeAll(mode)
    net.Start("Breach_RoundFade")
        net.WriteUInt(mode, 2)
    net.Broadcast()
end

hook.Add("Breach_PrepareStart", "Breach_FadeOut", function()
    FadeAll(0) -- fade out
end)

hook.Add("Breach_RoundStart", "Breach_FadeIn", function()
    FadeAll(1) -- fade in
end)
