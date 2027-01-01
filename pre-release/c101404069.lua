--滅びのバーンストリーム
--Burn Stream of Destruction
--scripted by pyrQ
local s,id=GetID()
function s.initial_effect(c)
	--Show any number of Monster Cards in your hand and/or face-up field, then destroy that many cards your opponent controls, or if you showed 1 Dragon Monster Card you control with 3000 or more ATK and 2500 or less DEF (and no other cards), you can destroy all monsters your opponent controls instead. You can only activate 1 "Burn Stream of Destruction" per turn
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	c:RegisterEffect(e1)
end
s.listed_names={17655904} --"Burst Stream of Destruction"
function s.showfilter(c)
	return c:IsMonsterCard() and (c:IsFaceup() or not c:IsOnField())
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.showfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,nil)
		and Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0 end
	local g=Duel.GetFieldGroup(tp,0,LOCATION_ONFIELD)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,tp,0)
end
function s.dragonfilter(c)
	return c:IsRace(RACE_DRAGON) and c:IsOnField() and c:IsAttackAbove(3000) and c:IsDefenseBelow(2500)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local max_show_count=Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)
	if max_show_count==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local g=Duel.SelectMatchingCard(tp,s.showfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,max_show_count,nil)
	if #g==0 then return end
	local field_g,hand_g=g:Split(Card.IsOnField,nil)
	if #field_g>0 then Duel.HintSelection(field_g) end
	if #hand_g>0 then Duel.ConfirmCards(1-tp,hand_g) Duel.ShuffleHand(tp) end
	local destroy_count=#g
	if destroy_count==1 and s.dragonfilter(g:GetFirst()) and Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0
		and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
		local desg=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
		Duel.BreakEffect()
		Duel.Destroy(desg,REASON_EFFECT)
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local desg=Duel.SelectMatchingCard(tp,nil,tp,0,LOCATION_ONFIELD,destroy_count,destroy_count,nil)
		if #desg==destroy_count then
			Duel.BreakEffect()
			Duel.HintSelection(desg)
			Duel.Destroy(desg,REASON_EFFECT)
		end
	end
end