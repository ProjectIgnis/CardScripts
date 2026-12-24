--混沌奥義－カオス・アルテマ
--Chaos Ultima
--scripted by Naim
local s,id=GetID()
function s.initial_effect(c)
	--Activate 1 of these effects;
	--● If you control a Level 8 monster that mentions "Light and Darkness Ritual": Banish (face-down) 1 card your opponent controls.
	--● Add 1 monster that mentions "Light and Darkness Ritual" from your Deck to your hand.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.efftg)
	e1:SetOperation(s.effop)
	e1:SetHintTiming(0,TIMING_STANDBY_PHASE|TIMING_MAIN_END|TIMINGS_CHECK_MONSTER_E)
	c:RegisterEffect(e1)
	--If this card is discarded, or if this card in its owner's possession is destroyed by an opponent's card: You can add 1 monster that mentions "Light and Darkness Ritual" from your Deck to your hand
	local e2a=Effect.CreateEffect(c)
	e2a:SetDescription(aux.Stringid(id,1))
	e2a:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2a:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2a:SetProperty(EFFECT_FLAG_DELAY)
	e2a:SetCode(EVENT_DISCARD)
	e2a:SetCountLimit(1,id)
	e2a:SetTarget(s.thtg)
	e2a:SetOperation(s.thop)
	c:RegisterEffect(e2a)
	local e2b=e2a:Clone()
	e2b:SetCode(EVENT_DESTROYED)
	e2b:SetCondition(function(e,tp,eg,ep,ev,re,r,rp)
		return rp==1-tp and e:GetHandler():IsPreviousControler(tp)
	end)
	c:RegisterEffect(e2b)
end
s.listed_names={CARD_LIGHT_AND_DARKNESS_RITUAL}
function s.rmconfilter(c)
	return c:IsLevel(8) and c:ListsCode(CARD_LIGHT_AND_DARKNESS_RITUAL) and c:IsFaceup()
end
function s.thfilter(c)
	return c:IsMonster() and c:ListsCode(CARD_LIGHT_AND_DARKNESS_RITUAL) and c:IsAbleToHand()
end
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	--● If you control a Level 8 monster that mentions "Light and Darkness Ritual": Banish (face-down) 1 card your opponent controls
	local option_1=Duel.IsExistingMatchingCard(s.rmconfilter,tp,LOCATION_MZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,nil,nil,POS_FACEDOWN)
	--● Add 1 monster that mentions "Light and Darkness Ritual" from your Deck to your hand
	local option_2=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
	if chk==0 then return option_1 or option_2 end
	local choice=Duel.SelectEffect(tp,
		{option_1,aux.Stringid(id,2)},
		{option_2,aux.Stringid(id,3)})
	e:GetChainData().choice=choice
	if choice==1 then
		--● If you control a Level 8 monster that mentions "Light and Darkness Ritual": Banish (face-down) 1 card your opponent controls
		e:SetCategory(CATEGORY_REMOVE)
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_ONFIELD)
	elseif choice==2 then
		--● Add 1 monster that mentions "Light and Darkness Ritual" from your Deck to your hand
		e:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	end
end
function s.effop(e,tp,eg,ep,ev,re,r,rp)
	local choice=e:GetChainData().choice
	if choice==1 then
		--● If you control a Level 8 monster that mentions "Light and Darkness Ritual": Banish (face-down) 1 card your opponent controls
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local g=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,1,nil,nil,POS_FACEDOWN)
		if #g>0 then
			Duel.HintSelection(g)
			Duel.Remove(g,POS_FACEDOWN,REASON_EFFECT)
		end
	elseif choice==2 then
		--● Add 1 monster that mentions "Light and Darkness Ritual" from your Deck to your hand
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end