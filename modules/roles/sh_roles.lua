-- sh_roles.lua
if SERVER then AddCSLuaFile() end

BREACH = BREACH or {}
BREACH.Roles = {}

local function Role(id, data)
    data.id = id
    BREACH.Roles[id] = data
end

-- SCP
Role("scp_173", {
    team = TEAM_SCP,
    health = 3000,
    model = "models/scp173.mdl",
    weapons = {},
    max = 1,
    level = 0
})

-- Humans
Role("classd", {
    team = TEAM_CLASSD,
    health = 100,
    model = "models/player/group01/male_02.mdl",
    weapons = {"weapon_crowbar"},
    max = 10,
    level = 0
})

Role("mtf", {
    team = TEAM_MTF,
    health = 120,
    armor = 40,
    model = "models/player/swat.mdl",
    weapons = {"weapon_smg1"},
    max = 8,
    level = 3
})

Role("chaos", {
    team = TEAM_CHAOS,
    health = 120,
    armor = 30,
    model = "models/player/phoenix.mdl",
    weapons = {"weapon_ar2"},
    max = 6,
    level = 5
})
-- Humans
Role("scientist", {
  team = TEAM_SCIENTIST,
  health = 90,
  model = "models/player/kleiner.mdl",
  weapons = {"weapon_crowbar"}, -- или свой медкит
  max = 3,
  level = 0
})

Role("guard", {
  team = TEAM_GUARD,
  health = 120,
  armor = 25,
  model = "models/player/police.mdl",
  weapons = {"weapon_pistol", "weapon_stunstick"},
  max = 5,
  level = 0
})

-- Reinforcement roles already есть у тебя:
-- mtf, chaos

-- Кто спавнится “волнами поддержки”
ROLE_SUPPORT = "mtf"
