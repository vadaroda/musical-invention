GM.Name = "Breach_Rework"
GM.Author = "You"

-- Round states (сохраняем то, что читает HUD)
ROUND_WAITING = 0
ROUND_PREPARE = 1
ROUND_ACTIVE  = 2
ROUND_POST    = 3

-- Teams
TEAM_SPECTATOR = 1
TEAM_CLASSD    = 2
TEAM_SCIENTIST = 3
TEAM_GUARD     = 4
TEAM_SCP       = 5
TEAM_MTF       = 6
TEAM_CHAOS     = 7

function GM:CreateTeams()
  team.SetUp(TEAM_SPECTATOR, "Spectator", Color(120,120,120), true)
  team.SetUp(TEAM_CLASSD,    "Class-D",    Color(220,160,60),  true)
  team.SetUp(TEAM_SCIENTIST, "Scientist",  Color(220,220,220), true)
  team.SetUp(TEAM_GUARD,     "Guard",      Color(80,120,220),  true)
  team.SetUp(TEAM_SCP,       "SCP",        Color(200,60,60),   true)
  team.SetUp(TEAM_MTF,       "MTF",        Color(60,200,255),  true)
  team.SetUp(TEAM_CHAOS,     "Chaos",      Color(60,220,120),  true)
end

-- shared helpers
if SERVER then
  AddCSLuaFile("sh_round.lua")
  AddCSLuaFile("sh_roles.lua")
else
  -- client side nothing special here
end

include("sh_round.lua")
include("sh_roles.lua")
