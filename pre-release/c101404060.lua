--太陽神解合
--Sun God Deunification
--Scripted by The Razgriz
local s,id=GetID()
function s.initial_effect(c)
	--Activate 1 of these effects;
	--● Tribute 1 "The Winged Dragon of Ra" monster; gain LP equal to the ATK it had on the field, then you can Special Summon 1 "The Winged Dragon of Ra" from your GY, ignoring its Summoning conditions, and if you do, its ATK/DEF become 4000.
	--● Fusion Summon 1 "Sun God" Fusion Monster from your Extra Deck, by shuffling its materials from your GY into the Deck, but send it to the GY during the End Phase.
	--You can only activate 1 "Sun God Deunification" per turn.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(s.effcost)
	e1:SetTarget(s.efftg)
	e1:SetOperation(s.effop)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetHintTiming(0,TIMING_STANDBY_PHASE|TIMING_MAIN_END|TIMINGS_CHECK_MONSTER_E)
	c:RegisterEffect(e1)
end
s.listed_names={CARD_RA}
s.listed_series={SET_THE_WINGED_DRAGON_OF_RA,SET_SUN_GOD}
function s.tribfilter(c)
	return c:IsSetCard(SET_THE_WINGED_DRAGON_OF_RA) and c:GetAttack()>0
end
local fusion_params={
	fusfilter=function(c)
		return c:IsSetCard(SET_SUN_GOD)
	end,
	matfilter=aux.FALSE,
	extrafil=function(e,tp,mg)
		return Duel.GetMatchingGroup(aux.NecroValleyFilter(Fusion.IsMonsterFilter(Card.IsAbleToDeck)),tp,LOCATION_GRAVE,0,nil)
	end,
	extratg=function(e,tp,eg,ep,ev,re,r,rp,chk)
		if chk==0 then return true end
		Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE)
	end,
	extraop=Fusion.ShuffleMaterial,
	stage2=function(e,fc,tp,sg,chk)
		if chk==1 then
			aux.DelayedOperation(fc,PHASE_END,id,e,tp,function(ag) Duel.SendtoGrave(ag,REASON_EFFECT) end,nil,0,0,aux.Stringid(id,4))
		end
	end
}
function s.effcost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(-100)
	--● Tribute 1 "The Winged Dragon of Ra" monster; gain LP equal to the ATK it had on the field, then you can Special Summon 1 "The Winged Dragon of Ra" from your GY, ignoring its Summoning conditions, and if you do, its ATK/DEF become 4000.
	local option_1=Duel.CheckReleaseGroupCost(tp,s.tribfilter,1,false,nil,nil)
	--● Fusion Summon 1 "Sun God" Fusion Monster from your Extra Deck, by shuffling its materials from your GY into the Deck, but send it to the GY during the End Phase.
	local option_2=Fusion.SummonEffTG(fusion_params)(e,tp,eg,ep,ev,re,r,rp,0)
	if chk==0 then return option_1 or option_2 end
	local chain_data=e:GetChainData()
	local choice=Duel.SelectEffect(tp,
		{option_1,aux.Stringid(id,1)},
		{option_2,aux.Stringid(id,2)})
	chain_data.choice=choice
	if choice==1 then
		--● Tribute 1 "The Winged Dragon of Ra" monster; gain LP equal to the ATK it had on the field, then you can Special Summon 1 "The Winged Dragon of Ra" from your GY, ignoring its Summoning conditions, and if you do, its ATK/DEF become 4000.
		local sc=Duel.SelectReleaseGroupCost(tp,s.tribfilter,1,1,false,nil,nil):GetFirst()
		chain_data.atk=sc:GetAttack()
		Duel.Release(sc,REASON_COST)
	end
end
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local cost_chk=e:GetLabel()==-100
	--● Tribute 1 "The Winged Dragon of Ra" monster; gain LP equal to the ATK it had on the field, then you can Special Summon 1 "The Winged Dragon of Ra" from your GY, ignoring its Summoning conditions, and if you do, its ATK/DEF become 4000.
	local option_1=cost_chk and Duel.CheckReleaseGroupCost(tp,s.tribfilter,1,false,nil,nil)
	--● Fusion Summon 1 "Sun God" Fusion Monster from your Extra Deck, by shuffling its materials from your GY into the Deck, but send it to the GY during the End Phase.
	local option_2=Fusion.SummonEffTG(fusion_params)(e,tp,eg,ep,ev,re,r,rp,0)
	if chk==0 then
		e:SetLabel(0)
		return option_1 or option_2
	end
	local chain_data=e:GetChainData()
	local choice=chain_data.choice
		or Duel.SelectEffect(tp,
			{option_1,aux.Stringid(id,1)},
			{option_2,aux.Stringid(id,2)})
	chain_data.choice=choice
	if choice==1 then
		--● Tribute 1 "The Winged Dragon of Ra" monster; gain LP equal to the ATK it had on the field, then you can Special Summon 1 "The Winged Dragon of Ra" from your GY, ignoring its Summoning conditions, and if you do, its ATK/DEF become 4000.
		e:SetCategory(CATEGORY_RECOVER+CATEGORY_SPECIAL_SUMMON+CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
		Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,chain_data.atk)
		Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
	elseif choice==2 then
		--● Fusion Summon 1 "Sun God" Fusion Monster from your Extra Deck, by shuffling its materials from your GY into the Deck, but send it to the GY during the End Phase.
		e:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_TODECK+CATEGORY_TOGRAVE)
		Fusion.SummonEffTG(fusion_params)(e,tp,eg,ep,ev,re,r,rp,1)
	end
end
function s.raspfilter(c,e,tp)
	return c:IsCode(CARD_RA) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
function s.effop(e,tp,eg,ep,ev,re,r,rp)
	local chain_data=e:GetChainData()
	local choice=chain_data.choice
	if choice==1 then
		--● Tribute 1 "The Winged Dragon of Ra" monster; gain LP equal to the ATK it had on the field, then you can Special Summon 1 "The Winged Dragon of Ra" from your GY, ignoring its Summoning conditions, and if you do, its ATK/DEF become 4000.
		local atk=chain_data.atk
		if Duel.Recover(tp,atk,REASON_EFFECT)>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.raspfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
			and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local sc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.raspfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
			if not sc then return end
			Duel.BreakEffect()
			if Duel.SpecialSummonStep(sc,0,tp,tp,true,false,POS_FACEUP) then
				--Special Summon 1 "The Winged Dragon of Ra" from your GY, ignoring its Summoning conditions, and if you do, its ATK/DEF become 4000
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_SET_ATTACK_FINAL)
				e1:SetValue(4000)
				e1:SetReset(RESET_EVENT|RESETS_STANDARD)
				sc:RegisterEffect(e1)
				local e2=e1:Clone()
				e2:SetCode(EFFECT_SET_DEFENSE_FINAL)
				sc:RegisterEffect(e2)
			end
			Duel.SpecialSummonComplete()
		end
	elseif choice==2 then
		--● Fusion Summon 1 "Sun God" Fusion Monster from your Extra Deck, by shuffling its materials from your GY into the Deck, but send it to the GY during the End Phase.
		Fusion.SummonEffOP(fusion_params)(e,tp,eg,ep,ev,re,r,rp)
	end
end