-- sv_round.lua
-- Core round logic for Breach-like gamemode
-- FIXED: fade logic only on join and real round start

util.AddNetworkString("Breach_RoundFade")

-- =========================
-- CONFIG
-- =========================
local MIN_PLAYERS     = 10
local PREPARE_TIME    = 165 -- 2:45
local ROUND_TIME      = 1200 -- 20 min

-- =========================
-- ROUND STATES
-- =========================
ROUND_WAITING  = 0
ROUND_PREPARE  = 1
ROUND_ACTIVE   = 2
ROUND_ENDING   = 3

SetGlobalInt("Breach_RoundState", ROUND_WAITING)

-- =========================
-- HELPERS
-- =========================
local function AlivePlayers()
    local c = 0
    for _, ply in ipairs(player.GetAll()) do
        if ply:Alive() and ply:Team() ~= TEAM_SPECTATOR then
            c = c + 1
        end
    end
    return c
end

local function AllPlayers()
    return #player.GetAll()
end

-- =========================
-- PLAYER JOIN FADE
-- =========================
hook.Add("PlayerInitialSpawn", "Breach_PlayerFadeIn", function(ply)
    timer.Simple(0, function()
        if not IsValid(ply) then return end
        ply:ScreenFade(SCREENFADE.IN, color_black, 1, 0)
        ply:SetTeam(TEAM_SPECTATOR)
        ply:Spawn()
    end)
end)

-- =========================
-- ROUND FLOW
-- =========================
local function StartPrepare()
    SetGlobalInt("Breach_RoundState", ROUND_PREPARE)
    SetGlobalFloat("Breach_RoundStart", CurTime() + PREPARE_TIME)

    print("[Breach] Prepare phase started")
end

local function StartRound()
    SetGlobalInt("Breach_RoundState", ROUND_ACTIVE)
    SetGlobalFloat("Breach_RoundEnd", CurTime() + ROUND_TIME)

    print("[Breach] ROUND START")

    -- FADE ONLY HERE
    for _, ply in ipairs(player.GetAll()) do
        ply:ScreenFade(SCREENFADE.OUT, color_black, 1, 0)
    end

    timer.Simple(1, function()
        for _, ply in ipairs(player.GetAll()) do
            if not IsValid(ply) then return end
            ply:ScreenFade(SCREENFADE.IN, color_black, 1, 0)
        end
    end)

    -- TODO: spawn roles here
end

local function EndRound()
    SetGlobalInt("Breach_RoundState", ROUND_ENDING)
    print("[Breach] ROUND END")

    timer.Simple(5, function()
        SetGlobalInt("Breach_RoundState", ROUND_WAITING)
        print("[Breach] Back to waiting")
    end)
end

-- =========================
-- THINK LOOP
-- =========================
hook.Add("Think", "Breach_RoundThink", function()
    local state = GetGlobalInt("Breach_RoundState", ROUND_WAITING)

    -- WAITING → PREPARE
    if state == ROUND_WAITING then
        if AllPlayers() >= MIN_PLAYERS then
            StartPrepare()
        end
        return
    end

    -- PREPARE → ACTIVE
    if state == ROUND_PREPARE then
        if CurTime() >= GetGlobalFloat("Breach_RoundStart", 0) then
            StartRound()
        end
        return
    end

    -- ACTIVE → ENDING
    if state == ROUND_ACTIVE then
        if CurTime() >= GetGlobalFloat("Breach_RoundEnd", 0) then
            EndRound()
        end
        return
    end
end)

print("[Breach] sv_round.lua loaded (fixed fade logic)")
