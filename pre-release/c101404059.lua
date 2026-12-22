--Ｌｉｖｅ☆Ｔｗｉｎ プレミアム
--Live☆Twin Premium
--scripted by pyrQ
local s,id=GetID()
function s.initial_effect(c)
	--When this card is activated: You lose 1000 LP, then you can Special Summon up to 2 "Live☆Twin" monsters from your hand
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,{id,0})
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	--You can discard 1 "Live☆Twin" or "Evil★Twin" card; add 1 "Live☆Twin" or "Evil★Twin" card of a different type (Monster, Spell, Trap) from your Deck or GY to your hand
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCost(Cost.Discard(function(c,e,tp)
		return c:IsSetCard({SET_LIVE_TWIN,SET_EVIL_TWIN}) and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil,c:GetMainCardType())
	end))
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
s.listed_series={SET_LIVE_TWIN,SET_EVIL_TWIN}
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
function s.spfilter(c,e,tp)
	return c:IsSetCard(SET_LIVE_TWIN) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	Duel.SetLP(tp,Duel.GetLP(tp)-1000)
	local mmz_count=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if mmz_count<=0 then return end
	mmz_count=math.min(mmz_count,2)
	if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then mmz_count=1 end
	if Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,mmz_count,nil,e,tp)
		if #g>0 then
			Duel.BreakEffect()
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
function s.thfilter(c,cost_card_type)
	return c:IsSetCard({SET_LIVE_TWIN,SET_EVIL_TWIN}) and not c:IsType(cost_card_type) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local chain_data=e:GetChainData()
	chain_data.cost_card_type=chain_data.cost_discarded_cards:GetFirst():GetMainCardType()
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local cost_card_type=e:GetChainData().cost_card_type
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local sc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,cost_card_type):GetFirst()
	if sc then
		if sc:IsLocation(LOCATION_GRAVE) then Duel.HintSelection(sc) end
		Duel.SendtoHand(sc,nil,REASON_EFFECT)
		if sc:IsPreviousLocation(LOCATION_DECK) then Duel.ConfirmCards(1-tp,sc) end
	end
end