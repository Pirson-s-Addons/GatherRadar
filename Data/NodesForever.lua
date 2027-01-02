local ADDON_NAME, ns = ...

-- Nodos nuevos de WoW Forever. Sin objeto conocido, el icono se aprende al
-- recogerlos. GatherMate2 no los tiene, de ahi los IDs 90000+.
ns.AddNodes("herb", {
    { 90401, "Nightmare Moss", nil, 125 }, { 90402, "Dreamroot", nil, 205 }, { 90403, "Moonroot", nil, 250 },
    { 90404, "Star Lotus", nil, 250 }, { 90405, "Doom Weed", nil, 1 }, { 90406, "Gloom Weed", nil, 1 },
    -- Monte Hyjal: dan ademas Salviargenta de montaña y Hojasueño
    { 90407, "Demonsage", 248821, 300 }, { 90408, "Marefoil", 248823, 300 },
    { 90409, "Hyjal Silphium", nil, 1 }, { 90410, "Tomb Weed", nil, 1 },
})

ns.AddNodes("ore", {
    { 90201, "Cold Iron Deposit", nil, 125 }, { 90202, "Fool's Gold Vein", nil, 175 },
    { 90203, "Starsilver Vein", nil, 245 }, { 90204, "Greater Moonstone Formation", nil, 245 },
    { 90205, "Heavy Thorium Vein", 248815, 300 }, { 90206, "Moonstone Formation", nil, 1 },
    { 90207, "Chunk of Amber", nil, 1 }, { 90208, "Large Chunk of Amber", nil, 1 },
    { 90209, "Poor Copper Vein", 2770, 1 }, { 90210, "Gem-Encrusted Thorium Vein", nil, 275 },
})

ns.AddNodes("treasure", { { 90501, "Dented Chest" } })

ns.AddNodes("fish", { { 90101, "School of Whimsyfin" } })
