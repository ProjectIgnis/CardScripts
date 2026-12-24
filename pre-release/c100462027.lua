--賢者の書簡
--Epistle Magistus
--scripted by pyrQ
local s,id=GetID()
function s.initial_effect(c)
	--Activate 1 of these effects;
	--● Add 1 "Magistus", "Endymion", or "Witchcrafter" Spell/Trap from your Deck to your hand, except "Epistle Magistus".
	--● If there are 4 or more face-up Spells on the field: Special Summon 1 Spellcaster monster from your Deck.
	--You can only activate 1 "Epistle Magistus" per turn. You cannot Special Summon from the hand, Deck, or GY the turn you activate this card, except Spellcaster monsters.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(s.effcost)
	e1:SetTarget(s.efftg)
	e1:SetOperation(s.effop)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	c:RegisterEffect(e1)
	--You cannot Special Summon from the hand, Deck, or GY the turn you activate this card, except Spellcaster monsters
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,function(c)
		return not (c:IsSummonLocation(LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE) and c:IsRaceExcept(RACE_SPELLCASTER))
	end)
end
s.listed_names={id}
s.listed_series={SET_MAGISTUS,SET_ENDYMION,SET_WITCHCRAFTER}
function s.effcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
	--You cannot Special Summon from the hand, Deck, or GY the turn you activate this card, except Spellcaster monsters
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH+EFFECT_FLAG_CLIENT_HINT)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(function(e,c)
		return c:IsLocation(LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE) and c:IsRaceExcept(RACE_SPELLCASTER)
	end)
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.thfilter(c)
	return c:IsSetCard({SET_MAGISTUS,SET_ENDYMION,SET_WITCHCRAFTER}) and c:IsSpellTrap() and not c:IsCode(id) and c:IsAbleToHand()
end
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_SPELLCASTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	--● Add 1 "Magistus", "Endymion", or "Witchcrafter" Spell/Trap from your Deck to your hand, except "Epistle Magistus".
	local option_1=Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil)
	--● If there are 4 or more face-up Spells on the field: Special Summon 1 Spellcaster monster from your Deck.
	local option_2=Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsSpell),tp,LOCATION_ONFIELD,LOCATION_ONFIELD,4,e:GetHandler())
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
	if chk==0 then return option_1 or option_2 end
	local choice=Duel.SelectEffect(tp,
		{option_1,aux.Stringid(id,2)},
		{option_2,aux.Stringid(id,3)})
	e:GetChainData().choice=choice
	if choice==1 then
		--● Add 1 "Magistus", "Endymion", or "Witchcrafter" Spell/Trap from your Deck to your hand, except "Epistle Magistus".
		e:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	elseif choice==2 then
		--● If there are 4 or more face-up Spells on the field: Special Summon 1 Spellcaster monster from your Deck.
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
	end
end
function s.effop(e,tp,eg,ep,ev,re,r,rp)
	local choice=e:GetChainData().choice
	if choice==1 then
		--● Add 1 "Magistus", "Endymion", or "Witchcrafter" Spell/Trap from your Deck to your hand, except "Epistle Magistus".
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	elseif choice==2 then
		--● If there are 4 or more face-up Spells on the field: Special Summon 1 Spellcaster monster from your Deck.
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
		if #g>0 then
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
