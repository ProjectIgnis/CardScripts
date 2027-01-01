--地縛巨神 Ｃｃａｐａｃ Ａｐｕ
--Earthbound Titan Ccapac Apu
--scripted by pyrQ
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	--Synchro Summon procedure: 1 DARK Tuner + 1+ non-Tuners
	Synchro.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsAttribute,ATTRIBUTE_DARK),1,1,Synchro.NonTuner(nil),1,99)
	--While a card is in the Field Zone, this card can attack directly, also your opponent's monsters cannot target it for attacks
	local e1a=Effect.CreateEffect(c)
	e1a:SetType(EFFECT_TYPE_SINGLE)
	e1a:SetCode(EFFECT_DIRECT_ATTACK)
	e1a:SetCondition(function(e)
		return Duel.GetFieldGroupCount(0,LOCATION_FZONE,LOCATION_FZONE)>0
	end)
	c:RegisterEffect(e1a)
	local e1b=e1a:Clone()
	e1b:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1b:SetCode(EFFECT_CANNOT_BE_BATTLE_TARGET)
	e1b:SetRange(LOCATION_MZONE)
	e1b:SetValue(function(e,c)
		return c:IsControler(1-e:GetHandlerPlayer()) and not c:IsImmuneToEffect(e)
	end)
	c:RegisterEffect(e1b)
	--Unaffected by activated Spell/Trap effects while you have no cards in your hand
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_IMMUNE_EFFECT)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(function(e,c)
		return Duel.GetFieldGroupCount(e:GetHandlerPlayer(),LOCATION_HAND,0)==0
	end)
	e2:SetValue(function(e,te)
		return te:IsActivated() and te:IsSpellTrapEffect()
	end)
	c:RegisterEffect(e2)
	--Once per turn (Quick Effect): You can target 1 face-up card on the field; destroy it, and if it was a monster, this card gains ATK equal to that monster's original ATK until the end of this turn
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	e3:SetHintTiming(0,TIMING_STANDBY_PHASE|TIMING_MAIN_END|TIMINGS_CHECK_MONSTER_E)
	c:RegisterEffect(e3)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsFaceup() end
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,tp,0)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)>0 and tc:IsPreviousTypeOnField(TYPE_MONSTER)
		and c:IsRelateToEffect(e) and c:IsFaceup() then
		local atk=math.max(tc:GetTextAttack(),0)
		--Destroy it, and if it was a monster, this card gains ATK equal to that monster's original ATK until the end of this turn
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atk)
		e1:SetReset(RESETS_STANDARD_DISABLE_PHASE_END)
		c:RegisterEffect(e1)
	end
end