Merfin.GetMyRole = function()
  return Merfin.myRole or "UNKNOWN"
end

local function OnRoleChange()
  local myRole = Merfin.libGT:GetUnitRole("player") or UNKNOWNOBJECT

  Merfin.myRole = myRole
  WeakAuras.ScanEvents("WA_MERFIN_BACKEND", "ROLE_CHANGE", myRole)
end

Merfin.libGT = LibStub("LibGroupTalents-1.0", true)

if Merfin.libGT then
  function Merfin:LibGroupTalents_RoleChange(_, guid)
    if guid == UnitGUID("player") then
      WeakAuras.timer:ScheduleTimer(OnRoleChange, 0.5)
    end
  end

  Merfin.libGT.RegisterCallback(Merfin, "LibGroupTalents_RoleChange")
else
  DEFAULT_CHAT_FRAME:AddMessage(
    "[Merfin Core]: Couldn't find LibGroupTalents-1.0. Download the lib to display talent required cooldowns."
  )
end
