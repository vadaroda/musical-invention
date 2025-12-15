net.Receive("Breach_XPProgress", function()
    LocalPlayer().XP = net.ReadInt(32)
    LocalPlayer().XPNeed = net.ReadInt(32)
    LocalPlayer().Level = net.ReadInt(16)
    LocalPlayer().ShowXP = CurTime() + 5
end)
