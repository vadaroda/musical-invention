-- modules/round/sv_role_assign.lua
AddCSLuaFile()

local function StripAndGive(ply, role)
  if not IsValid(ply) then return end

  ply:SetHealth(role.health or 100)
  ply:SetMaxHealth(role.health or 100)
  ply:SetArmor(role.armor or 0)

  ply:StripWeapons()
  for _, w in ipairs(role.weapons or {}) do
    ply:Give(w)
  end
end

local function AssignRole(ply, roleId)
  local role = BREACH.Roles[roleId]
  if not role then return end

  ply.BreachRole = roleId
  ply:SetNWString("Breach_Role", roleId)

  ply:SetTeam(role.team)
  ply:SetModel(role.model or "models/player.mdl")
  ply:Spawn()

  -- безопаснее выдавать лоадаут после спавна (иногда базовые хуки перебивают)
  timer.Simple(0, function()
    StripAndGive(ply, role)
  end)
end

local function Shuffle(t)
  for i = #t, 2, -1 do
    local j = math.random(i)
    t[i], t[j] = t[j], t[i]
  end
end

hook.Add("Breach_PrepareStart", "Breach_ResetRolesOnPrepare", function()
  for _, ply in ipairs(player.GetAll()) do
    ply.BreachRole = nil
    ply:SetNWString("Breach_Role", "")
    ply:SetTeam(TEAM_SPECTATOR)
    ply:Spawn()
  end
end)

hook.Add("Breach_RoundReset", "Breach_ResetRolesOnReset", function()
  for _, ply in ipairs(player.GetAll()) do
    ply.BreachRole = nil
    ply:SetNWString("Breach_Role", "")
    ply:SetTeam(TEAM_SPECTATOR)
    ply:Spawn()
  end
end)

hook.Add("Breach_AssignRoles", "Breach_AssignBasicRoster", function()
  local players = {}
  for _, ply in ipairs(player.GetAll()) do
    if IsValid(ply) then
      ply.BreachRole = nil
      table.insert(players, ply)
    end
  end
  Shuffle(players)

  local n = #players
  if n <= 0 then return end

  -- базовый состав (как “Breach”): SCP + Guards + Scientists + Class-D
  local scpCount = 1
  local guardCount = math.Clamp(math.floor(n * 0.20), 1, (BREACH.Roles.guard and BREACH.Roles.guard.max) or 99)
  local sciCount   = math.Clamp(math.floor(n * 0.15), 1, (BREACH.Roles.scientist and BREACH.Roles.scientist.max) or 99)

  local idx = 1

  -- SCP
  if BREACH.Roles.scp_173 and scpCount > 0 then
    AssignRole(players[idx], "scp_173")
    idx = idx + 1
  end

  -- Scientists
  for i = 1, sciCount do
    if not players[idx] then break end
    if BREACH.Roles.scientist then
      AssignRole(players[idx], "scientist")
    else
      AssignRole(players[idx], "classd")
    end
    idx = idx + 1
  end

  -- Guards
  for i = 1, guardCount do
    if not players[idx] then break end
    if BREACH.Roles.guard then
      AssignRole(players[idx], "guard")
    else
      AssignRole(players[idx], "classd")
    end
    idx = idx + 1
  end

  -- Rest: Class-D
  while players[idx] do
    AssignRole(players[idx], "classd")
    idx = idx + 1
  end
end)
