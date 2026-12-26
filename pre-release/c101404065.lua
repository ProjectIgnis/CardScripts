--異解△聖戦
--Trirealm Rift Crusade
--scripted by Naim
local s,id=GetID()
function s.initial_effect(c)
	--When this card is activated: Banish (face-down) 8 cards from the top of your Deck
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	--During your Main Phase: You can activate this effect; your opponent declares 1 Attribute (LIGHT, DARK, EARTH, WATER, FIRE, or WIND), and if they do, you can shuffle any number of your face-down banished "Trirealm Rift" monsters with that Attribute into the Deck, then draw that many cards. If you do not shuffle any card, all monsters you currently control gain 500 ATK/DEF, except those with the declared Attribute
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW+CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.declaretg)
	e2:SetOperation(s.declareop)
	c:RegisterEffect(e2)
end
s.listed_series={SET_TRIREALM_RIFT}
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetDecktopGroup(tp,8):FilterCount(Card.IsAbleToRemove,nil,nil,POS_FACEDOWN)==8 end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,8,tp,LOCATION_DECK)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetDecktopGroup(tp,8)
	if #g>0 then
		Duel.DisableShuffleCheck()
		Duel.Remove(g,POS_FACEDOWN,REASON_EFFECT)
	end
end
function s.declaretg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetPossibleOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_REMOVED)
	Duel.SetPossibleOperationInfo(0,CATEGORY_DRAW,nil,1,tp,0)
	Duel.SetPossibleOperationInfo(0,CATEGORY_ATKCHANGE,nil,1,tp,LOCATION_MZONE)
	Duel.SetPossibleOperationInfo(0,CATEGORY_DEFCHANGE,nil,1,tp,LOCATION_MZONE)
end
function s.todeckfilter(c,declared_attr)
	return c:IsSetCard(SET_TRIREALM_RIFT) and c:IsFacedown() and c:IsAttribute(declared_attr) and c:IsAbleToDeck()
end
function s.atkdeffilter(c,declared_attr)
	return c:IsFaceup() and not c:IsAttribute(declared_attr)
end
function s.declareop(e,tp,eg,ep,ev,re,r,rp)
	local attributes=ATTRIBUTE_LIGHT|ATTRIBUTE_DARK|ATTRIBUTE_EARTH|ATTRIBUTE_WATER|ATTRIBUTE_FIRE|ATTRIBUTE_WIND
	local declared_attr=Duel.AnnounceAttribute(1-tp,1,attributes)
	local g=Duel.GetMatchingGroup(s.todeckfilter,tp,LOCATION_REMOVED,0,nil,declared_attr)
	local didnotshuffle=true
	if #g>0 and Duel.IsPlayerCanDraw(tp) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local todeck_g=g:Select(tp,1,#g,nil)
		if #todeck_g==0 then return end
		Duel.ConfirmCards(1-tp,todeck_g)
		if Duel.SendtoDeck(todeck_g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 and todeck_g:IsExists(Card.IsLocation,1,nil,LOCATION_DECK|LOCATION_EXTRA) then
			didnotshuffle=false
			if todeck_g:IsExists(Card.IsLocation,1,nil,LOCATION_DECK) then Duel.ShuffleDeck(tp) end
			Duel.BreakEffect()
			Duel.Draw(tp,#todeck_g,REASON_EFFECT)
		end
	end
	--If you do not shuffle any card, all monsters you currently control gain 500 ATK/DEF, except those with the declared Attribute
	if didnotshuffle and Duel.IsExistingMatchingCard(s.atkdeffilter,tp,LOCATION_MZONE,0,1,nil,declared_attr) then
		local c=e:GetHandler()
		local atkdef_g=Duel.GetMatchingGroup(s.atkdeffilter,tp,LOCATION_MZONE,0,nil,declared_attr)
		for tc in atkdef_g:Iter() do
			tc:UpdateAttack(500,nil,c)
			tc:UpdateDefense(500,nil,c)
		end
	end
end