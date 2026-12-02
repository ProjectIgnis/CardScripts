--灯火の見習い魔導士
--Apprentice Magician of the Lamp
--scripted by pyrQ
local s,id=GetID()
function s.initial_effect(c)
	--If you have a banished Spellcaster monster or Fusion Monster, you can Special Summon this card (from your hand). You can only Special Summon "Apprentice Magician of the Lamp" once per turn this way
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,{id,0},EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.spcon)
	c:RegisterEffect(e1)
	--If another Spellcaster monster(s) or Fusion Monster(s) you control would be destroyed by battle or card effect, you can send 1 Spell from your hand or face-up field to the GY instead. You can only use this effect of "Apprentice Magician of the Lamp" once per turn
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,{id,1})
	e2:SetTarget(s.reptg)
	e2:SetValue(function(e,c)
		return s.repfilter(c,e:GetHandlerPlayer()) and c~=e:GetHandler()
	end)
	c:RegisterEffect(e2)
end
s.listed_series={SET_MAGISTUS}
function s.spconfilter(c)
	return (c:IsRace(RACE_SPELLCASTER) or c:IsFusionMonster()) and c:IsFaceup()
end
function s.spcon(e,c)
	if c==nil then return true end
	local tp=e:GetHandlerPlayer()
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spconfilter,tp,LOCATION_REMOVED,0,1,nil)
end
function s.repfilter(c,tp)
	return (c:IsRace(RACE_SPELLCASTER) or c:IsFusionMonster()) and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
		and c:IsFaceup() and c:IsReason(REASON_BATTLE|REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
function s.tgfilter(c)
	return c:IsSpell() and (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsAbleToGrave() and not c:IsStatus(STATUS_DESTROY_CONFIRMED)
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return eg:IsExists(s.repfilter,1,c,tp)
		and Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,nil) end
	if Duel.SelectEffectYesNo(tp,c,96) then
		Duel.Hint(HINT_CARD,0,id)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,1,nil)
		Duel.HintSelection(g)
		Duel.SendtoGrave(g,REASON_EFFECT|REASON_REPLACE)
		return true
	end
	return false 
end