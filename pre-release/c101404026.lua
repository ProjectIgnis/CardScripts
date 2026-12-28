--ヒル・ドラ
--Hydra-Headed Behemoth
--scripted by Naim
local s,id=GetID()
function s.initial_effect(c)
	--If this card is in your hand: You can Special Summon this card to your Main Monster Zone whose adjacent ones are both occupied, but its ATK/DEF become 0
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop(0))
	e1:SetCountLimit(1,{id,0},EFFECT_COUNT_CODE_DUEL)
	c:RegisterEffect(e1)
	--If this card is in your GY: You can Special Summon this card to your Main Monster Zone whose adjacent ones are both occupied, and if you do, its ATK/DEF become 3000
	local e2=e1:Clone(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetRange(LOCATION_GRAVE)
	e2:SetOperation(s.spop(3000))
	e2:SetCountLimit(1,{id,1},EFFECT_COUNT_CODE_DUEL)
	c:RegisterEffect(e2)
end
local function get_mmz_with_neighbours(tp)
	local g=Duel.GetFieldGroup(tp,LOCATION_MMZONE,0)
	if #g<2 then
		return 0
	end
	local occupied_zones=0
	for tc in g:Iter() do
		occupied_zones = occupied_zones|(1<<tc:GetSequence())
	end
	--Apparently, the second return value of GetLocationCount is the zones that are **not** available
	local _,unavailable_zones=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local free_mmzones=ZONES_MMZ&~unavailable_zones --so we will extract that from ZONES_MMZ
	local possible_zones=(occupied_zones<<1)&(occupied_zones>>1) --bitshiftting left and right will give us the zones to the right and left of what is already occupied
	return (possible_zones)&(free_mmzones) --then we just want the intersection of what is available with what is possible
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		local zones=get_mmz_with_neighbours(tp)
		return zones~=0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zones)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,0)
end
function s.spop(value)
	return function (e,tp,eg,ep,ev,re,r,rp)
		local c=e:GetHandler()
		if not c:IsRelateToEffect(e) then return end
		local zones=get_mmz_with_neighbours(tp)
		if zones~=0 and Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP,zones) then
			--Its ATK/DEF become 0 or 3000
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_SET_ATTACK_FINAL)
			e1:SetValue(value)
			e1:SetReset(RESET_EVENT|RESETS_STANDARD_DISABLE)
			c:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_SET_DEFENSE_FINAL)
			c:RegisterEffect(e2)
		end
		Duel.SpecialSummonComplete()
	end
end