--シャーク・レイアー
--Shark Lair
local s,id=GetID()
function s.initial_effect(c)
	--Activate by sending 1 Fish-Type monster from your hand to the Graveyard
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(s.cost)
	c:RegisterEffect(e1)
	--Your opponent's monsters with ATK less than or equal to the ATK of the monster sent to the Graveyard cannot declare an attack.
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_ATTACK)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetTarget(function(e,c,atk) return c:GetAttack()<=e:GetLabel() end)
	c:RegisterEffect(e2)
	e1:SetLabelObject(e2)
end
function s.costfilter(c)
	return c:IsRace(RACE_FISH) and c:IsAbleToGraveAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
	local atk=g:GetFirst():GetAttack()
	e:GetLabelObject():SetLabel(atk)
end
