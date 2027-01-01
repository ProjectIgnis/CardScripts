--最後の賭け
--Last Time Magic
--Scripted by The Razgriz
local s,id=GetID()
function s.initial_effect(c)
	--Fusion Summon 1 Fusion Monster that mentions "Dark Time Wizard" from your Extra Deck, using monsters from your hand or field. If this card was activated during your opponent's Battle Phase, you can also use 1 face-up monster your opponent controls, treating its name as "Red-Eyes Black Dragon"
	local fusion_params={
		handler=c,
		fusfilter=function(c)
			return c:ListsCode(CARD_DARK_TIME_WIZARD)
		end,
		extrafil=function(e,tp,mg)
			if not Duel.IsBattlePhase(1-tp) then return nil end
			local extrag=Duel.GetMatchingGroup(Fusion.IsMonsterFilter(Card.IsFaceup,Card.IsAbleToGrave),tp,0,LOCATION_MZONE,nil)
			if extrag and #extrag>0 then
				return extrag,function(tp,sg,fc)
					return sg:FilterCount(Card.IsControler,nil,1-tp)<=1
				end
			end
		end
	}
	local fusion_target_function=Fusion.SummonEffTG(fusion_params)
	local fusion_operation_function=Fusion.SummonEffOP(fusion_params)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
		if chk==0 then
			if Duel.IsBattlePhase(1-tp) then
				local g=Duel.GetMatchingGroup(aux.FaceupFilter(aux.NOT(Card.IsImmuneToEffect),e),tp,0,LOCATION_MZONE,nil)
				for c in g:Iter() do
					c:AssumeProperty(ASSUME_CODE,CARD_REDEYES_B_DRAGON)
				end
			end
			return fusion_target_function(e,tp,eg,ep,ev,re,r,rp,chk)
		end
		fusion_target_function(e,tp,eg,ep,ev,re,r,rp,chk)
	end)
	e1:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
		if Duel.IsBattlePhase(1-tp) then
			local g=Duel.GetMatchingGroup(aux.FaceupFilter(aux.NOT(Card.IsImmuneToEffect),e),tp,0,LOCATION_MZONE,nil)
			for c in g:Iter() do
				c:AssumeProperty(ASSUME_CODE,CARD_REDEYES_B_DRAGON)
			end
		end
		fusion_operation_function(e,tp,eg,ep,ev,re,r,rp)
	end)
	e1:SetHintTiming(0,TIMING_STANDBY_PHASE|TIMING_MAIN_END|TIMING_BATTLE_START|TIMING_BATTLE_END|TIMINGS_CHECK_MONSTER_E)
	c:RegisterEffect(e1)
	--During your Main Phase: You can banish this card from your GY; roll a six-sided die twice, and if the total was 6 or higher, add 1 monster that mentions "Dark Time Wizard" or 1 "Red-Eyes" monster from your Deck to your hand
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DICE+CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCost(Cost.SelfBanish)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
s.roll_dice=true
s.listed_names={CARD_DARK_TIME_WIZARD,CARD_REDEYES_B_DRAGON}
s.listed_series={SET_RED_EYES}
function s.thfilter(c)
	return c:IsMonster() and (c:ListsCode(CARD_DARK_TIME_WIZARD) or c:IsSetCard(SET_RED_EYES)) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_DICE,nil,0,tp,2)
	Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local d1,d2=Duel.TossDice(tp,2)
	if d1+d2>=6 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	end
end