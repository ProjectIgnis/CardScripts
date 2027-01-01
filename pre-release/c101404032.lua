--ハーピィズペット竜・ＬＳ
--Loyal Servant Harpie's Pet Dragon
--scripted by pyrQ
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	--Fusion Materials: 1 "Harpie Lady" monster + 1 Dragon or WIND monster
	Fusion.AddProcMix(c,true,true,aux.FilterBoolFunctionEx(Card.IsSetCard,SET_HARPIE_LADY),s.matfilter)
	--For each "Harpie Lady" in your field and GY, this card gains 300 ATK, also it can make up to that many attacks on monsters during each Battle Phase
	local e1a=Effect.CreateEffect(c)
	e1a:SetType(EFFECT_TYPE_SINGLE)
	e1a:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1a:SetCode(EFFECT_UPDATE_ATTACK)
	e1a:SetRange(LOCATION_MZONE)
	e1a:SetValue(function(e,c)
		return 300*Duel.GetMatchingGroupCount(aux.FaceupFilter(Card.IsCode,CARD_HARPIE_LADY),e:GetHandlerPlayer(),LOCATION_ONFIELD|LOCATION_GRAVE,0,nil)
	end)
	c:RegisterEffect(e1a)
	local e1b=e1a:Clone()
	e1b:SetCode(EFFECT_EXTRA_ATTACK_MONSTER)
	e1b:SetValue(function(e,c)
		return Duel.GetMatchingGroupCount(aux.FaceupFilter(Card.IsCode,CARD_HARPIE_LADY),e:GetHandlerPlayer(),LOCATION_ONFIELD|LOCATION_GRAVE,0,nil)-1
	end)
	c:RegisterEffect(e1b)
	--Other WIND and EARTH monsters you control cannot be destroyed by card effects
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(function(e,c)
		return c~=e:GetHandler() and c:IsAttribute(ATTRIBUTE_WIND|ATTRIBUTE_EARTH)
	end)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	--If this face-up Fusion Summoned card in its owner's control leaves the field by an opponent's card: You can Special Summon 1 "Harpie Lady" from your GY. You can only use this effect of "Loyal Servant Harpie's Pet Dragon" once per turn
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
s.listed_names={CARD_HARPIE_LADY}
s.listed_series={SET_HARPIE_LADY}
s.material_setcode={SET_HARPIE_LADY}
function s.matfilter(c,fc,sumtype,tp)
	return c:IsRace(RACE_DRAGON,fc,sumtype,tp) or c:IsAttribute(ATTRIBUTE_WIND,fc,sumtype,tp)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousPosition(POS_FACEUP) and c:IsFusionSummoned() and c:IsPreviousControler(tp)
		and c:IsPreviousLocation(LOCATION_MZONE) and rp==1-tp
end
function s.spfilter(c,e,tp)
	return c:IsCode(CARD_HARPIE_LADY) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end