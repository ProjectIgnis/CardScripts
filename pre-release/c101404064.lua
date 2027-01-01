--レイズ・ムーンの瞬き
--The Twinkling Lights of Raise Moon
--Scripted by The Razgriz
local s,id=GetID()
function s.initial_effect(c)
	--If your opponent has activated a monster effect during this turn: Activate 1 of these effects (but you can only use each of these effects of "The Twinkling Lights of Raise Moon" once per turn);
	--● Draw 2 cards.
	--● Target 1 card your opponent controls; place it on the bottom of the Deck, and if you do, draw 1 card. Your opponent cannot activate that card or its effects in response to this card's activation.
	--You cannot add cards from the Main Deck to the hand during the Duel you activate this card, except by drawing them.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(function(e,tp,eg,ep,ev,re,r,rp)
		return Duel.GetCustomActivityCount(id,1-tp,ACTIVITY_CHAIN)>0
	end)
	e1:SetCost(s.effcost)
	e1:SetTarget(s.efftg)
	e1:SetOperation(s.effop)
	c:RegisterEffect(e1)
	--Check for monster effect activation
	Duel.AddCustomActivityCounter(id,ACTIVITY_CHAIN,function(re,tp,cid) return not re:IsMonsterEffect() end)
	--Keep track of cards being added to a player's hand, except by drawing them
	aux.GlobalCheck(s,function()
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_TO_HAND)
		ge1:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
			for ec in eg:Iter() do
				if ec:IsPreviousLocation(LOCATION_DECK) and not ec:IsReason(REASON_DRAW) then
					Duel.RegisterFlagEffect(ec:GetReasonPlayer(),id,0,0,0)
				end
			end
		end)
		Duel.RegisterEffect(ge1,0)
	end)
end
function s.effcost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(-100)
	--● Draw 2 cards
	local option_1=not Duel.HasFlagEffect(tp,id+100)
		and Duel.IsPlayerCanDraw(tp,2)
	--● Target 1 card your opponent controls; place it on the bottom of the Deck, and if you do, draw 1 card. Your opponent cannot activate that card or its effects in response to this card's activation
	local option_2=not Duel.HasFlagEffect(tp,id+200)
		and Duel.IsExistingTarget(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,nil)
		and Duel.IsPlayerCanDraw(tp,1)
	if chk==0 then return not Duel.HasFlagEffect(tp,id) and (option_1 or option_2) end
	--You cannot add cards from the Main Deck to the hand during the Duel you activate this card, except by drawing them
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH+EFFECT_FLAG_CLIENT_HINT)
	e1:SetCode(EFFECT_CANNOT_TO_HAND)
	e1:SetTargetRange(1,0)
	e1:SetTarget(function(e,c,tp,re)
		return c:IsLocation(LOCATION_DECK)
	end)
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local cost_skip=e:GetLabel()~=-100
	--● Draw 2 cards
	local option_1=(cost_skip or not Duel.HasFlagEffect(tp,id+100))
		and Duel.IsPlayerCanDraw(tp,2)
	--● Target 1 card your opponent controls; place it on the bottom of the Deck, and if you do, draw 1 card. Your opponent cannot activate that card or its effects in response to this card's activation
	local option_2=(cost_skip or not Duel.HasFlagEffect(tp,id+200))
		and Duel.IsExistingTarget(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,nil)
		and Duel.IsPlayerCanDraw(tp,1)
	if chk==0 then e:SetLabel(0) return option_1 or option_2 end
	local choice=Duel.SelectEffect(tp,
		{option_1,aux.Stringid(id,2)},
		{option_2,aux.Stringid(id,3)})
	e:GetChainData().choice=choice
	if choice==1 then
		--● Draw 2 cards
		e:SetCategory(CATEGORY_DRAW)
		e:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		Duel.SetTargetPlayer(tp)
		Duel.SetTargetParam(2)
		if not cost_skip then Duel.RegisterFlagEffect(tp,id+100,RESET_PHASE|PHASE_END,0,1) end
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
	elseif choice==2 then
		--● Target 1 card your opponent controls; place it on the bottom of the Deck, and if you do, draw 1 card. Your opponent cannot activate that card or its effects in response to this card's activation
		e:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
		e:SetProperty(EFFECT_FLAG_CARD_TARGET)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local tc=Duel.SelectTarget(tp,Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,1,nil):GetFirst()
		Duel.SetTargetPlayer(tp)
		Duel.SetTargetParam(1)
		if not cost_skip then Duel.RegisterFlagEffect(tp,id+200,RESET_PHASE|PHASE_END,0,1) end
		Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,tp,0)
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
		if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
			Duel.SetChainLimit(function(e,ep,tp)
				return e:GetHandler()~=tc
			end)
		end
	end	
end
function s.effop(e,tp,eg,ep,ev,re,r,rp)
	local choice=e:GetChainData().choice
	if choice==1 then
		--● Draw 2 cards
		local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
		Duel.Draw(p,d,REASON_EFFECT)
	elseif choice==2 then
		--● Target 1 card your opponent controls; place it on the bottom of the Deck, and if you do, draw 1 card. Your opponent cannot activate that card or its effects in response to this card's activation
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToEffect(e) and Duel.SendtoDeck(tc,nil,SEQ_DECKBOTTOM,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_DECK|LOCATION_EXTRA) then
			local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
			Duel.Draw(p,d,REASON_EFFECT)
		end
	end
end