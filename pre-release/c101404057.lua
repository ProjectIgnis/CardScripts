--ピィニャ・サークル
--Piña Circle
--scripted by pyrQ
local s,id=GetID()
function s.initial_effect(c)
	--Target 1 monster on the field; Special Summon 1 "Happiña Token" (Illusion/LIGHT/Level 1/ATK 0/DEF 0) to its controller's field in Defense Position
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,{id,0})
	e1:SetTarget(s.tokensptg)
	e1:SetOperation(s.tokenspop)
	e1:SetHintTiming(0,TIMING_STANDBY_PHASE|TIMING_MAIN_END|TIMINGS_CHECK_MONSTER_E)
	c:RegisterEffect(e1)
	--During your Main Phase: You can banish this card from your GY; Fusion Summon 1 Illusion Fusion Monster from your Extra Deck, using monsters you control, including a Token, and/or Tokens your opponent controls
	local fusion_params={
		fusfilter=function(c)
			return c:IsRace(RACE_ILLUSION)
		end,
		matfilter=Fusion.OnFieldMat,
		extrafil=function(e,tp,mg)
			local g=Duel.GetMatchingGroup(Card.IsType,tp,0,LOCATION_MZONE,nil,TYPE_TOKEN)
			return g,function(tp,sg,fc)
				return sg:IsExists(Card.IsType,1,nil,TYPE_TOKEN)
			end
		end
	}
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCost(Cost.SelfBanish)
	e2:SetTarget(Fusion.SummonEffTG(fusion_params))
	e2:SetOperation(Fusion.SummonEffOP(fusion_params))
	c:RegisterEffect(e2)
end
s.listed_names={TOKEN_HAPPINA}
function s.tgfilter(c,tp)
	local target_player=c:GetControler()
	return Duel.GetLocationCount(target_player,LOCATION_MZONE)>0
		and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_HAPPINA,SET_PINA,TYPES_TOKEN,0,0,1,RACE_ILLUSION,ATTRIBUTE_LIGHT,POS_FACEUP_DEFENSE,target_player)
end
function s.tokensptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.tgfilter(c,tp) end
	if chk==0 then return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,tp)
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,tp,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
end
function s.tokenspop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local target_player=tc:GetControler()
	if Duel.GetLocationCount(target_player,LOCATION_MZONE)>0
		and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_HAPPINA,SET_PINA,TYPES_TOKEN,0,0,1,RACE_ILLUSION,ATTRIBUTE_LIGHT,POS_FACEUP_DEFENSE,target_player) then
		local token=Duel.CreateToken(tp,TOKEN_HAPPINA)
		Duel.SpecialSummon(token,0,tp,target_player,false,false,POS_FACEUP_DEFENSE)
	end
end