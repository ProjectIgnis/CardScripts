--神解光器 タウセネト・アジャト
--Tau-Zenet Adjat the Unleashed Divine Light Gear
--scripted by Naim
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	--Fusion Materials: 1 "Zenet" monster + 1 Normal Monster Card
	Fusion.AddProcMix(c,true,true,aux.FilterBoolFunctionEx(Card.IsSetCard,SET_ZENET),aux.FilterBoolFunctionEx(Card.IsOriginalType,TYPE_NORMAL))
	--Must first be Special Summoned (from your Extra Deck) by sending the above cards you control to the GY
	Fusion.AddContactProc({
		handler=c,
		materialFilter=s.contactfil,
		materialOperation=function(g,tp)
			Duel.SendtoGrave(g,REASON_COST|REASON_MATERIAL)
		end,
		sumcon=function(e,se,sp,st)
			return not e:GetHandler():IsLocation(LOCATION_EXTRA)
		end,
		desc=aux.Stringid(id,0)
	})
	--You can target 1 of your banished "Zenet" cards; add it to your hand
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,{id,0})
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	--When your opponent activates a monster effect on the field (Quick Effect): You can Special Summon 1 non-Effect Fusion Monster from your Extra Deck with the same Attribute as that monster (it is treated as a Normal Monster Card), and if you do, return that opponent's monster to the hand
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(function(e,tp,eg,ep,ev,re,r,rp)
		return rp==1-tp and re:IsMonsterEffect() and Chain.IsTriggeringLocation(ev,LOCATION_MZONE)
	end)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	--Prevent the non-Effect Fusion Monster Special Summoned as a Normal Monster Card from being returned to the hand or Main Deck as cost
	aux.GlobalCheck(s,function()
		Card.IsAbleToHandAsCost=(function()
			local oldfunc=Card.IsAbleToHandAsCost
			return function(c,...)
				if c:HasFlagEffect(id) then
					return false
				end
				return oldfunc(c,...)
			end
		end)()
		Card.IsAbleToDeckAsCost=(function()
			local oldfunc=Card.IsAbleToDeckAsCost
			return function(c,...)
				if c:HasFlagEffect(id) then
					return false
				end
				return oldfunc(c,...)
			end
		end)()
	end)
end
s.listed_series={SET_ZENET}
s.material_setcode={SET_ZENET}
function s.matfilter(c)
	return c:IsAbleToGraveAsCost() and (c:IsMonster() or c:IsOriginalType(TYPE_NORMAL))
end
function s.contactfil(tp)
	return Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_ONFIELD,0,nil)
end
function s.thfilter(c)
	return c:IsSetCard(SET_ZENET) and c:IsFaceup() and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_REMOVED) and s.thfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.thfilter,tp,LOCATION_REMOVED,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectTarget(tp,s.thfilter,tp,LOCATION_REMOVED,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,tp,0)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
function s.spfilter(c,e,tp,attr)
	return c:IsNonEffectMonster() and c:IsFusionMonster() and c:IsAttribute(attr) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local rc=re:GetHandler()
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,rc:GetAttribute())
		and rc:IsRelateToEffect(re) and rc:IsFaceup() and rc:IsAbleToHand() end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,rc,1,tp,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local rc=re:GetHandler()
	if not (rc:IsRelateToEffect(re) and rc:IsFaceup()) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,rc:GetAttribute()):GetFirst()
	if sc and Duel.SpecialSummonStep(sc,0,tp,tp,false,false,POS_FACEUP) then
		local c=e:GetHandler()
		local original_type=sc:GetType()
		sc:Type((original_type&~TYPE_FUSION)|TYPE_NORMAL)
		sc:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,original_type,aux.Stringid(id,3))
		--Reset its type back to the original when it stops being face-up in the Monster Zone
		local e0a=Effect.CreateEffect(c)
		e0a:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e0a:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e0a:SetCode(EVENT_ADJUST)
		e0a:SetCondition(function()
			return not sc:HasFlagEffect(id)
		end)
		e0a:SetOperation(function()
			sc:Type(original_type)
			e0a:Reset()
		end)
		Duel.RegisterEffect(e0a,tp)
		local e0b=Effect.CreateEffect(c)
		e0b:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e0b:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e0b:SetCode(EFFECT_SEND_REPLACE)
		e0b:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
			local g=eg:Filter(Card.HasFlagEffect,nil,id)
			if chk==0 then return #g>0 end
			for tc in g:Iter() do
				tc:Type(tc:GetFlagEffectLabel(id))
			end
			e0b:Reset()
			return true
		end)
		e0b:SetValue(aux.FALSE)
		Duel.RegisterEffect(e0b,tp)
		--And if you do, return that opponent's monster to the hand
		if Duel.SpecialSummonComplete()>0 and rc:IsControler(1-tp) then
			Duel.SendtoHand(rc,nil,REASON_EFFECT)
		end
	end
end