--翼の元に
--Take Flight
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(function(_,tp) return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,7093411),tp,LOCATION_ONFIELD,0,1,nil) end)
	e1:SetTarget(s.returntohandtg)
	e1:SetOperation(s.returntohandop)
	c:RegisterEffect(e1)
end
s.listed_names={7093411} --"Crystal Beast Sapphire Pegasus"
function s.returntohandfilter(c)
	return c:IsSetCard(SET_CRYSTAL_BEAST) and c:IsAbleToHand() and not c:IsCode(7093411)
end
function s.returntohandtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local sg=Duel.GetMatchingGroup(s.returntohandfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if chk==0 then return #sg>0 end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,sg,#sg,tp,LOCATION_ONFIELD)
end
function s.returntohandop(e,tp,eg,ep,ev,re,r,rp)
	local sg=Duel.GetMatchingGroup(s.returntohandfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if #sg==0 then return end
	Duel.SendtoHand(sg,nil,REASON_EFFECT)
end
