AddCSLuaFile("shared.lua")
AddCSLuaFile("cl_init.lua")

-- чтобы include("holohud2/add-ons/breach_elements.lua") на клиенте точно существовал
AddCSLuaFile("holohud2/add-ons/breach_elements.lua")
AddCSLuaFile("cl_xp.lua")

include("shared.lua")

include("modules/round/sv_round_core.lua")
include("modules/round/sv_round_anim.lua")
include("modules/round/sv_role_assign.lua")
include("modules/round/sv_support_respawn.lua")

include("modules/spectator/sv_spectator.lua")
include("sv_xp.lua")
include("sv_level.lua")
