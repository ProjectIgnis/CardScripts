--アマゾネスの誇り
--Amazoness Pride
--scripted by pyrQ
local s,id=GetID()
function s.initial_effect(c)
	--Fusion Summon 1 EARTH or WIND Fusion Monster from your Extra Deck, by shuffling its materials from your hand or field into the Deck. If you have an "Amazoness" monster in your field or GY, you can also use monsters in your GY and/or banishment
	local e1=Fusion.CreateSummonEff({
		handler=c,
		fusfilter=function(c)
			return c:IsAttribute(ATTRIBUTE_EARTH|ATTRIBUTE_WIND)
		end,
		matfilter=Card.IsAbleToDeck,
		extrafil=function(e,tp,mg)
			if Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsSetCard,SET_AMAZONESS),tp,LOCATION_MZONE|LOCATION_GRAVE,0,1,nil) then
				return Duel.GetMatchingGroup(Fusion.IsMonsterFilter(Card.IsAbleToDeck),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,nil)
			end
			return nil
		end,
		extratg=function(e,tp,eg,ep,ev,re,r,rp,chk)
			if chk==0 then return true end
			Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,0,tp,LOCATION_HAND|LOCATION_MZONE)
			Duel.SetPossibleOperationInfo(0,CATEGORY_TODECK,nil,0,tp,LOCATION_GRAVE|LOCATION_REMOVED)
		end,
		extraop=Fusion.ShuffleMaterial
	})
	e1:SetCountLimit(1,{id,0})
	c:RegisterEffect(e1)
	--You can banish this card from your GY, then target 1 "Amazoness" monster you control; it gains 500 ATK for each "Harpie Lady" in your GY
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCost(Cost.SelfBanish)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
end
s.listed_series={SET_AMAZONESS}
s.listed_names={CARD_HARPIE_LADY}
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and chkc:IsSetCard(SET_AMAZONESS) and chkc:IsFaceup() end
	if chk==0 then return Duel.IsExistingTarget(aux.FaceupFilter(Card.IsSetCard,SET_AMAZONESS),tp,LOCATION_MZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_GRAVE,0,1,nil,CARD_HARPIE_LADY) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATKDEF)
	local g=Duel.SelectTarget(tp,aux.FaceupFilter(Card.IsSetCard,SET_AMAZONESS),tp,LOCATION_MZONE,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_ATKCHANGE,g,1,tp,500)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		local harpie_lady_count=Duel.GetMatchingGroupCount(Card.IsCode,tp,LOCATION_GRAVE,0,nil,CARD_HARPIE_LADY)
		--It gains 500 ATK for each "Harpie Lady" in your GY
		tc:UpdateAttack(500*harpie_lady_count,nil,e:GetHandler())
	end
end