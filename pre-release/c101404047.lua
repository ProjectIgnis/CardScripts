--解カレシ異解△ノ門
--Gate of the Unraveled Trirealm Rift
--scripted by Naim
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	--Link Summon procedure: 2+ monsters, including a "Trirealm Rift" monster
	Link.AddProcedure(c,nil,2,3,s.linkmatcheck)
	--Cannot be used as Link Material the turn it is Link Summoned
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
	e0:SetCondition(function(e)
		local c=e:GetHandler()
		return c:IsStatus(STATUS_SPSUMMON_TURN) and c:IsLinkSummoned()
	end)
	e0:SetValue(1)
	c:RegisterEffect(e0)
	--While you control another "Trirealm Rift" card, your opponent's monsters cannot target this card for attacks
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_CANNOT_BE_BATTLE_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(function(e)
		local c=e:GetHandler()
		return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsSetCard,SET_TRIREALM_RIFT),c:GetControler(),LOCATION_ONFIELD,0,1,c)
	end)
	e1:SetValue(function(e,c)
		return not c:IsImmuneToEffect(e) and c:IsControler(1-e:GetHandlerPlayer())
	end)
	c:RegisterEffect(e1)
	--During your Main Phase: You can Special Summon 1 of your face-down banished "Trirealm Rift" monsters
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	--While there are 40 or more face-down banished cards, "Trirealm Rift" monsters you control gain 3000 ATK
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_MZONE,0)
	e3:SetCondition(function(e)
		return Duel.GetMatchingGroupCount(Card.IsFacedown,0,LOCATION_REMOVED,LOCATION_REMOVED,nil)>=40
	end)
	e3:SetTarget(function(e,c)
		return c:IsSetCard(SET_TRIREALM_RIFT)
	end)
	e3:SetValue(3000)
	c:RegisterEffect(e3)
end
s.listed_series={SET_TRIREALM_RIFT}
function s.linkmatcheck(g,lc,sumtype,tp)
	return g:IsExists(Card.IsSetCard,1,nil,SET_TRIREALM_RIFT,lc,sumtype,tp)
end
function s.spfilter(c,e,tp)
	return c:IsFacedown() and c:IsSetCard(SET_TRIREALM_RIFT) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_REMOVED,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_REMOVED)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_REMOVED,0,1,1,nil,e,tp)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end