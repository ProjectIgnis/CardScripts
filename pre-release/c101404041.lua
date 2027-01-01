--レイズ・ムーンの天 シエロ－ショーダウン
--Cielo, the Night Sky of Raise Moon - Showdown!
--Scripted by The Razgriz
local s,id=GetID()
function s.initial_effect(c)
	Duel.EnableGlobalFlag(GLOBALFLAG_DETACH_EVENT)
	c:EnableReviveLimit()
	--Xyz Summon procedure: 2+ Level 7 monsters
	Xyz.AddProcedure(c,nil,7,2,nil,nil,Xyz.InfiniteMats)
	--At the start of the Battle Phase: You can attach 2 cards from your hand and/or the top of your Deck to this card, then you can detach the following materials from this card, then apply the appropriate effect.
	--● 2 Level 7 monsters: Double this card's ATK until the end of this turn.
	--● 3 cards with the same name: Your opponent loses 3000 LP.
	--● 5 "Raise Moon" cards with different names: This turn, this card's ATK becomes 5000, also it can make up to 5 attacks during each Battle Phase.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_PHASE|PHASE_BATTLE_START)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(s.attachefftg)
	e1:SetOperation(s.attacheffop)
	c:RegisterEffect(e1)
end
s.listed_series={SET_RAISE_MOON}
function s.attachefftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		local hand_group=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
		local deck_group=Duel.GetDecktopGroup(tp,2)
		return c:IsXyzMonster() and (hand_group+deck_group):IsExists(Card.IsCanBeXyzMaterial,2,nil,c,tp,REASON_EFFECT)
	end
	Duel.SetPossibleOperationInfo(0,CATEGORY_ATKCHANGE,c,1,tp,0)
end
function s.rescon(sg,e,tp,mg)
	if #sg~=3 then return false end
	local name_count=sg:GetClassCount(Card.GetCode)
	return name_count==1,name_count>1
end
function s.attacheffop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local deck_group=Duel.GetDecktopGroup(tp,2)
	local deck_count=deck_group:FilterCount(Card.IsCanBeXyzMaterial,nil,c,tp,REASON_EFFECT)
	local hand_count=Duel.GetMatchingGroupCount(Card.IsCanBeXyzMaterial,tp,LOCATION_HAND,0,nil,c,tp,REASON_EFFECT)
	if deck_count+hand_count<2 then return end
	local attach_group=Group.CreateGroup()
	if deck_count<2 or (hand_count>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1))) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
		attach_group=Duel.SelectMatchingCard(tp,Card.IsCanBeXyzMaterial,tp,LOCATION_HAND,0,math.max(2-deck_count,1),2,nil,c,tp,REASON_EFFECT)
		Duel.HintSelection(attach_group)
	end
	if #attach_group<2 then
		attach_group=attach_group+Duel.GetDecktopGroup(tp,2-#attach_group)
	end
	Duel.DisableShuffleCheck()
	Duel.Overlay(c,attach_group)
	local overlay_group=c:GetOverlayGroup()
	--● 2 Level 7 monsters: Double this card's ATK until the end of this turn
	local option_1=c:CheckRemoveOverlayCard(tp,2,REASON_EFFECT) and c:IsFaceup()
		and overlay_group:IsExists(Card.IsLevel,2,nil,7)
	--● 3 cards with the same name: Your opponent loses 3000 LP
	local option_2=c:CheckRemoveOverlayCard(tp,3,REASON_EFFECT)
		and aux.SelectUnselectGroup(overlay_group,e,tp,3,3,s.rescon,0)
	--● 5 "Raise Moon" cards with different names: This turn, this card's ATK becomes 5000, also it can make up to 5 attacks during each Battle Phase
	local raise_overlay_group=overlay_group:Filter(Card.IsSetCard,nil,SET_RAISE_MOON)
	local option_3=c:CheckRemoveOverlayCard(tp,5,REASON_EFFECT)
		and raise_overlay_group:GetClassCount(Card.GetCode)>=5
	if not ((option_1 or option_2 or option_3) and Duel.SelectYesNo(tp,aux.Stringid(id,2))) then return end
	local choice=Duel.SelectEffect(tp,
		{option_1,aux.Stringid(id,3)},
		{option_2,aux.Stringid(id,4)},
		{option_3,aux.Stringid(id,5)})
	if choice==1 then
		--● 2 Level 7 monsters: Double this card's ATK until the end of this turn
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DEATTACHFROM)
		local detach_group=overlay_group:FilterSelect(tp,Card.IsLevel,2,2,nil,7)
		Duel.BreakEffect()
		Duel.SendtoGrave(detach_group,REASON_EFFECT)
		Duel.RaiseEvent(detach_group,EVENT_DETACH_MATERIAL,e,REASON_EFFECT,tp,tp,0)
		Duel.BreakEffect()
		--Double this card's ATK until the end of this turn
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(c:GetAttack()*2)
		e1:SetReset(RESETS_STANDARD_DISABLE_PHASE_END)
		c:RegisterEffect(e1)
	elseif choice==2 then
		--● 3 cards with the same name: Your opponent loses 3000 LP
		local detach_group=aux.SelectUnselectGroup(overlay_group,e,tp,3,3,s.rescon,1,tp,HINTMSG_DEATTACHFROM)
		Duel.BreakEffect()
		Duel.SendtoGrave(detach_group,REASON_EFFECT)
		Duel.RaiseEvent(detach_group,EVENT_DETACH_MATERIAL,e,REASON_EFFECT,tp,tp,0)
		Duel.BreakEffect()
		local opp=1-tp
		Duel.SetLP(opp,Duel.GetLP(opp)-3000)
	elseif choice==3 then
		--● 5 "Raise Moon" cards with different names: This turn, this card's ATK becomes 5000, also it can make up to 5 attacks during each Battle Phase
		local detach_group=aux.SelectUnselectGroup(raise_overlay_group,e,tp,5,5,aux.dncheck,1,tp,HINTMSG_DEATTACHFROM)
		Duel.BreakEffect()
		Duel.SendtoGrave(detach_group,REASON_EFFECT)
		Duel.RaiseEvent(detach_group,EVENT_DETACH_MATERIAL,e,REASON_EFFECT,tp,tp,0)
		Duel.BreakEffect()
		if c:IsFaceup() then
			--This turn, this card's ATK becomes 5000
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_SET_ATTACK_FINAL)
			e1:SetValue(5000)
			e1:SetReset(RESETS_STANDARD_DISABLE_PHASE_END)
			c:RegisterEffect(e1)
		end
		--Also it can make up to 5 attacks during each Battle Phase
		local e2=Effect.CreateEffect(c)
		e2:SetDescription(aux.Stringid(id,6))
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetProperty(EFFECT_FLAG_CLIENT_HINT)
		e2:SetCode(EFFECT_EXTRA_ATTACK)
		e2:SetValue(4)
		e2:SetReset(RESETS_STANDARD_PHASE_END)
		c:RegisterEffect(e2)
	end
end