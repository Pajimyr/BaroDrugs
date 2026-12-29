------------------------------------------------------------
-- CONFIG: the list of dealers. Add new dealers and items here.
-- npcSet = set in NPC/dealer.xml    chance = 1 means always
-- icon   = white picture            items  = only this dealer buys them
-- color  = tint of the icon and its arrow
-- items: base identifiers, their variants are included
------------------------------------------------------------
return {
    merchantdealer = {
        npcSet = "drugs_npcs",
        chance = 0.4,
        icon = "/NPC/public/dealer_icon.png",
        color = Color(150, 112, 168),
        items = { marihuana = true, marihuana_seed = true },
    },
}
