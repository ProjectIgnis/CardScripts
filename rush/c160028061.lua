--心の灯り
--Ever Partner
--scripted by YoshiDuels
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Ritual.CreateProc(c,RITPROC_GREATER,s.ritualfil,nil,nil,s.extrafil,s.extraop,s.forcedgroup,s.stage2)
	e1:SetCondition(s.condition)
	c:RegisterEffect(e1)
end
function s.ntfilter(c)
	return c:IsType(TYPE_FIELD) and c:IsSpell()
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.ntfilter,e:GetHandlerPlayer(),LOCATION_GRAVE|LOCATION_FZONE,0,1,nil)
end
function s.ritualfil(c)
	return c:IsAttribute(ATTRIBUTE_EARTH) and c:IsRace(RACE_GALAXY)
end
function s.mfilter(c,e)
	return c:GetLevel()>0 and not c:IsImmuneToEffect(e) and c:IsAbleToDeck()
end
function s.extrafil(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetMatchingGroup(s.mfilter,tp,0,LOCATION_GRAVE,nil,e)
end
function s.extraop(mat,e,tp,eg,ep,ev,re,r,rp,tc)
	local rg=mat:Filter(Card.IsFacedown,nil)
	local hg=mat:Filter(Card.IsLocation,nil,LOCATION_GRAVE|LOCATION_REMOVED)
	if #rg>0 then Duel.ConfirmCards(1-tp,rg) end
	if #hg>0 then Duel.HintSelection(hg) end
	local tg=mat:AddMaximumCheck()
	Duel.SendtoDeck(tg,nil,2,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)
	mat:Clear()
end
function s.forcedgroup(c,e,tp)
	return c:IsLocation(LOCATION_GRAVE) and c:IsControler(1-tp)
end
function s.stage2(mg,e,tp,eg,ep,ev,re,r,rp,tc)
	--Prevent non-EARTH Galaxy from attacking
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ATTACK)
	e1:SetProperty(EFFECT_FLAG_OATH)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.ftarget)
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.ftarget(e,c)
	return not c:IsRace(RACE_GALAXY) or not c:IsAttribute(ATTRIBUTE_EARTH)
end