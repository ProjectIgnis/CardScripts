--深淵の獣アルベル
--The Bystial Aluber
--scripted by Naim
local s,id=GetID()
function s.initial_effect(c)
	--This card's name becomes "Fallen of Albaz" on the field or in the GY
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_CHANGE_CODE)
	e1:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
	e1:SetValue(CARD_ALBAZ)
	c:RegisterEffect(e1)
	--Take control of or Special Summon from the GY 1 of your opponent's Dragon monsters
	local e2a=Effect.CreateEffect(c)
	e2a:SetDescription(aux.Stringid(id,0))
	e2a:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2a:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2a:SetCode(EVENT_SUMMON_SUCCESS)
	e2a:SetCountLimit(1,id)
	e2a:SetCost(Cost.Discard())
	e2a:SetTarget(s.target)
	e2a:SetOperation(s.operation)
	c:RegisterEffect(e2a)
	local e2b=e2a:Clone()
	e2b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2b)
end
s.listed_names={CARD_ALBAZ}
function s.tgfilter(c,e,tp,sc)
	if c:IsLocation(LOCATION_MZONE) then
		return s.ctrlfilter(c,tp,sc)
	else
		return s.spfilter(c,e,tp,sc)
	end
end
function s.ctrlfilter(c,tp,sc)
	return c:IsRace(RACE_DRAGON) and c:IsFaceup() and Duel.GetMZoneCount(tp,sc,tp,LOCATION_REASON_CONTROL)>0 and c:IsAbleToChangeControler()
end
function s.spfilter(c,e,tp,sc)
	return c:IsRace(RACE_DRAGON) and c:IsFaceup() and Duel.GetMZoneCount(tp,sc)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	local label=e:GetLabel()
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE|LOCATION_GRAVE) and ((label==1 and s.ctrlfilter(chkc,tp,c)) or (label==2 and s.spfilter(chkc,e,tp,c))) end
	if chk==0 then return c:IsAbleToGrave() and Duel.IsExistingTarget(s.tgfilter,tp,0,LOCATION_MZONE|LOCATION_GRAVE,1,nil,e,tp,c) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local tc=Duel.SelectTarget(tp,s.tgfilter,tp,0,LOCATION_MZONE|LOCATION_GRAVE,1,1,nil,e,tp,c):GetFirst()
	if tc:IsLocation(LOCATION_MZONE) then
		e:SetLabel(1)
		e:SetCategory(CATEGORY_TOGRAVE|CATEGORY_CONTROL)
		Duel.SetOperationInfo(0,CATEGORY_CONTROL,tc,1,0,0)
	else
		e:SetLabel(2)
		e:SetCategory(CATEGORY_TOGRAVE|CATEGORY_SPECIAL_SUMMON)
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,tc,1,tp,LOCATION_GRAVE)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,c,1,tp,0)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.SendtoGrave(c,REASON_EFFECT)>0 and c:IsLocation(LOCATION_GRAVE) then
		local tc=Duel.GetFirstTarget()
		if not tc:IsRelateToEffect(e) then return end
		local label=e:GetLabel()
		if label==1 then
			Duel.GetControl(tc,tp,PHASE_END,1)
		elseif label==2 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
