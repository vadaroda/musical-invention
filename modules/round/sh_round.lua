function GetRoundState()
    return GetGlobalInt("Breach_RoundState", ROUND_WAITING)
end

function GetRoundTimeLeft()
    local endtime = GetGlobalFloat("Breach_RoundEnd", 0)
    return math.max(0, endtime - CurTime())
end

function GetPrepareTimeLeft()
    local start = GetGlobalFloat("Breach_RoundStart", 0)
    return math.max(0, start - CurTime())
end
