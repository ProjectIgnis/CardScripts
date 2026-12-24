--ハッピィニャ！パパパレード！！
--Happiña! Papaparade!!
--Scripted by Hatter
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	Pendulum.AddProcedure(c,false)
	--Synchro Summon procedure: 1 Tuner + 1+ non-Tuners
	Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(nil),1,99)
	--Gains these effects based on the number of "Happiña Tokens" on the field.
	--● 3+: "Piña" Effect Monsters you control are unaffected by your opponent's activated effects, unless they target them.
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCondition(function(e,c)
		return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,TOKEN_HAPPINA),0,LOCATION_ONFIELD,LOCATION_ONFIELD,3,nil)
	end)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(function(e,c)
		return c:IsSetCard(SET_PINA) and c:IsEffectMonster()
	end)
	e1:SetValue(function(e,re,c)
		if not re:IsActivated() or e:GetOwnerPlayer()==re:GetOwnerPlayer() then return false end
		if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return true end
		local tg=Chain.GetTargetCards()
		return not (tg and tg:IsContains(c))
	end)
	c:RegisterEffect(e1)
	--● 5+: Once per turn: You can target up to 2 cards on the field; destroy them.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(function(e,tp,eg,ep,ev,re,r,rp)
		return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,TOKEN_HAPPINA),0,LOCATION_ONFIELD,LOCATION_ONFIELD,5,nil)
	end)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
	--If this card is Synchro Summoned: You can target 1 other "Piña" card you control; add 1 "Piña" card with a different name from your Deck to your hand
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetCountLimit(1,{id,0})
	e3:SetCondition(function(e,tp,eg,ep,ev,re,r,rp)
		return e:GetHandler():IsSynchroSummoned()
	end)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
	--When your opponent would Special Summon a monster(s) from the Extra Deck (Quick Effect): You can Tribute 1 Token; negate the Summon, and if you do, destroy that monster(s), then you can place this card in your Pendulum Zone
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_DISABLE_SUMMON+CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_SPSUMMON)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,{id,1})
	e4:SetCondition(s.negspcon)
	e4:SetCost(s.negspcost)
	e4:SetTarget(s.negsptg)
	e4:SetOperation(s.negspop)
	c:RegisterEffect(e4)
end
s.listed_names={TOKEN_HAPPINA}
s.listed_series={SET_PINA}
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	if chk==0 then return Duel.IsExistingTarget(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectTarget(tp,nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,2,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,tp,0)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local tg=Duel.GetTargetCards(e)
	if #tg>0 then
		Duel.Destroy(tg,REASON_EFFECT)
	end
end
function s.pinacodefilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(SET_PINA)
		and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,c:GetCode())
end
function s.thfilter(c,code)
	return c:IsSetCard(SET_PINA) and c:IsAbleToHand() and not c:IsCode(code)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return c~=chkc and chkc:IsOnField() and s.pinacodefilter(chkc,tp) end
	if chk==0 then return Duel.IsExistingTarget(s.pinacodefilter,tp,LOCATION_ONFIELD,0,1,c,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.pinacodefilter,tp,LOCATION_ONFIELD,0,1,1,c,tp)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,tc:GetCode())
		if #g>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
function s.negspcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp and Chain.GetCurrentLink()==0 and eg:IsExists(Card.IsSummonLocation,1,nil,LOCATION_EXTRA)
end
function s.negspcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.CheckReleaseGroupCost(tp,Card.IsType,1,false,nil,nil,TYPE_TOKEN) end
	local g=Duel.SelectReleaseGroupCost(tp,Card.IsType,1,1,false,nil,nil,TYPE_TOKEN)
	Duel.Release(g,REASON_COST)
end
function s.negsptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local g=eg:Filter(Card.IsSummonLocation,nil,LOCATION_EXTRA)
	for sc in g:Iter() do
		sc:CreateEffectRelation(e)
	end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE_SUMMON,g,#g,tp,0)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,tp,0)
end
function s.negspop(e,tp,eg,ep,ev,re,r,rp)
	local g=eg:Filter(Card.IsSummonLocation,nil,LOCATION_EXTRA):Match(Card.IsRelateToEffect,nil,e)
	if #g==0 then return end
	local c=e:GetHandler()
	Duel.NegateSummon(g)
	if Duel.Destroy(g,REASON_EFFECT)>0 and c:IsRelateToEffect(e) and Duel.CheckPendulumZones(tp)
		and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
		Duel.BreakEffect()
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end