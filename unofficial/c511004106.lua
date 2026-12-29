--エクシーズ・バトル・チェーン
--Xyz Battle Chain
--Scripted by urielkama
local s,id=GetID()
function s.initial_effect(c)
	--activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
function s.cfilter(c)
	return c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsXyzMonster()
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) or not re:IsHasType(EFFECT_TYPE_ACTIVATE) then return false end
	local player_xyz_ct=Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsXyzMonster),tp,LOCATION_MZONE,0,1,nil) 
	local opp_xyz_ct=Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsXyzMonster),tp,0,LOCATION_MZONE,1,nil)
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return tg and tg:IsExists(s.cfilter,1,nil) and Duel.IsChainNegatable(ev) and player_xyz_ct and opp_xyz_ct
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsFaceup() and chkc:IsXyzMonster() end
	if chk==0 then return Duel.IsExistingTarget(aux.FaceupFilter(Card.IsXyzMonster),tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	Duel.SelectTarget(tp,aux.FaceupFilter(Card.IsXyzMonster),tp,LOCATION_MZONE,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	Duel.NegateActivation(ev)
	if re:GetHandler():IsRelateToEffect(re) and Duel.Destroy(eg,REASON_EFFECT)>0 and tc and tc:IsRelateToEffect(e) and Duel.IsTurnPlayer(1-tp)
		and Duel.GetActivityCount(1-tp,ACTIVITY_BATTLE_PHASE)==0 and not Duel.IsBattlePhase() then
		local g=Duel.GetMatchingGroup(aux.FaceupFilter(aux.AND(Card.IsXyzMonster,Card.CanAttack)),tp,0,LOCATION_MZONE,nil)
		if #g==0 then return end
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_APPLYTO)
		local sc=g:Select(1-tp,1,1,nil):GetFirst()
		Duel.HintSelection(sc)
		if Duel.IsAbleToEnterBP() then
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_MUST_ATTACK)
			e1:SetLabelObject(tc)
			e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE)
			sc:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_MUST_ATTACK_MONSTER)
			e2:SetValue(function(e,c) return c==e:GetLabelObject() end)
			sc:RegisterEffect(e2)
		else
			Duel.ForceAttack(sc,tc)
		end
	end
end
