--ピィニャ・ポッポム
--Piña Poppom
--scripted by pyrQ
local s,id=GetID()
function s.initial_effect(c)
	--You can target 1 non-WIND "Piña" monster on the field; Special Summon 1 "Piña" monster with a different Attribute from your Deck, also you cannot Special Summon for the rest of this turn, except Illusion monsters. You can only use this effect of "Piña Poppom" once per turn
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.decksptg)
	e1:SetOperation(s.deckspop)
	c:RegisterEffect(e1)
	--Once per Chain, when a card or effect is activated that targets this card on the field (Quick Effect): Special Summon 1 "Happiña Token" (Illusion/LIGHT/Level 1/ATK 0/DEF 0) to your opponent's field in Defense Position
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e2:SetType(EFFECT_TYPE_QUICK_F)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,0,EFFECT_COUNT_CODE_CHAIN)
	e2:SetCondition(function(e,tp,eg,ep,ev,re,r,rp)
		if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
		local tg=Chain.GetTargetCards(ev)
		return tg and tg:IsContains(e:GetHandler())
	end)
	e2:SetTarget(s.tokensptg)
	e2:SetOperation(s.tokenspop)
	c:RegisterEffect(e2)
end
s.listed_names={TOKEN_HAPPINA}
s.listed_series={SET_PINA}
function s.tgfilter(c,e,tp)
	return c:IsAttributeExcept(ATTRIBUTE_WIND) and c:IsSetCard(SET_PINA) and c:IsFaceup()
		and Duel.IsExistingMatchingCard(s.deckspfilter,tp,LOCATION_DECK,0,1,nil,e,tp,c:GetAttribute())
end
function s.deckspfilter(c,e,tp,attribute)
	return c:IsSetCard(SET_PINA) and c:IsAttributeExcept(attribute) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.decksptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.tgfilter(chkc,e,tp) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.deckspop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local g=Duel.SelectMatchingCard(tp,s.deckspfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp,tc:GetAttribute())
		if #g>0 then
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
	--Also you cannot Special Summon for the rest of this turn, except Illusion monsters
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(id,2))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(function(e,c)
		return c:IsRaceExcept(RACE_ILLUSION)
	end)
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.tokensptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,tp,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
end
function s.tokenspop(e,tp,eg,ep,ev,re,r,rp)
	local opp=1-tp
	if Duel.GetLocationCount(opp,LOCATION_MZONE)>0
		and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_HAPPINA,SET_PINA,TYPES_TOKEN,0,0,1,RACE_ILLUSION,ATTRIBUTE_LIGHT,POS_FACEUP_DEFENSE,opp) then
		local token=Duel.CreateToken(tp,TOKEN_HAPPINA)
		Duel.SpecialSummon(token,0,tp,opp,false,false,POS_FACEUP_DEFENSE)
	end
end