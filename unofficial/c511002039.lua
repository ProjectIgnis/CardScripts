--バラに棲む悪霊 (manga)
--Rosaria, the Stately Fallen Angel (manga)
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	--Fusion Material: "Fallen Angel of Roses" + "Queen Angel of Roses"
	Fusion.AddProcMix(c,true,true,96470883,49674183)
	--Once per turn, you can negate the effects of all other cards on the field until the End Phase.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(81146288,0))
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(s.distg)
	e1:SetOperation(s.disop)
	c:RegisterEffect(e1)
	--Double Snare check
	aux.DoubleSnareValidity(c,LOCATION_MZONE)
end
s.listed_names={96470883,49674183} --"Fallen Angel of Roses", "Queen Angel of Roses"
s.material_setcode=0x154a --"Angel" archetype
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(CardIsNegatable,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,c)
	if chk==0 then return #g>0 end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,#g,tp,LOCATION_ONFIELD)
end
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(CardIsNegatable,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,c)
	if #g==0 then return end
	for tc in g:Iter() do
		tc:NegateEffects(c,RESETS_STANDARD_PHASE_END)
	end
end
