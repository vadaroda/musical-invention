-- modules/round/sv_round_core.lua
AddCSLuaFile()

local MIN_PLAYERS   = 2
local PREPARE_TIME  = 45
local ROUND_TIME    = 1200
local POST_TIME     = 12

local function SetState(st) SetGlobalInt("Breach_RoundState", st) end

local function StartPrepare()
  SetState(ROUND_PREPARE)

  local t = CurTime() + PREPARE_TIME
  -- HUD/клиентский код у тебя читает Breach_RoundStart
  SetGlobalFloat("Breach_RoundStart", t)
  -- оставим и это, если где-то ещё используешь
  SetGlobalFloat("Breach_PrepareEnd", t)

  SetGlobalString("Breach_Winner", "")
  hook.Run("Breach_PrepareStart")
end

local function StartRound()
  SetState(ROUND_ACTIVE)
  SetGlobalFloat("Breach_RoundEnd", CurTime() + ROUND_TIME)

  hook.Run("Breach_RoundStart")
  hook.Run("Breach_AssignRoles")
end

local function EndRound(winner)
  if GetGlobalInt("Breach_RoundState", ROUND_WAITING) ~= ROUND_ACTIVE then return end

  SetState(ROUND_POST)
  SetGlobalString("Breach_Winner", winner or "")
  SetGlobalFloat("Breach_PostEnd", CurTime() + POST_TIME)

  hook.Run("Breach_RoundEnd", winner)
end

local function ResetRound()
  SetState(ROUND_WAITING)
  SetGlobalFloat("Breach_RoundStart", 0)
  SetGlobalFloat("Breach_RoundEnd", 0)
  SetGlobalFloat("Breach_PostEnd", 0)
  SetGlobalString("Breach_Winner", "")
  hook.Run("Breach_RoundReset")
end

local function CountAlive()
  local humans, scps = 0, 0
  for _, ply in ipairs(player.GetAll()) do
    if ply:Alive() and ply:Team() ~= TEAM_SPECTATOR then
      if ply:Team() == TEAM_SCP then scps = scps + 1 else humans = humans + 1 end
    end
  end
  return humans, scps
end

hook.Add("Think", "Breach_RoundThink", function()
  local state = GetGlobalInt("Breach_RoundState", ROUND_WAITING)

  if state == ROUND_WAITING then
    if #player.GetAll() >= MIN_PLAYERS then
      StartPrepare()
    end
    return
  end

  if state == ROUND_PREPARE then
    if CurTime() >= GetGlobalFloat("Breach_RoundStart", 0) then
      StartRound()
    end
    return
  end

  if state == ROUND_ACTIVE then
    if CurTime() >= GetGlobalFloat("Breach_RoundEnd", 0) then
      EndRound("time")
      return
    end

    local humans, scps = CountAlive()
    if scps <= 0 then EndRound("humans") return end
    if humans <= 0 then EndRound("scp") return end
    return
  end

  if state == ROUND_POST then
    if CurTime() >= GetGlobalFloat("Breach_PostEnd", 0) then
      ResetRound()
    end
  end
end)
