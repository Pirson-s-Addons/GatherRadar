local ADDON_NAME, ns = ...

-- Nodos de Northrend, Cataclysm y Pandaria, para Mists. La habilidad es la de
-- Lock.db2 del cliente 5.5.4: lo de Pandaria se recoge desde 1.
ns.AddNodes("herb", {
    { 443, "Adder's Tongue", 36903, 400 }, { 446, "Goldclover", 36901, 350 }, { 447, "Icethorn", 36906, 435 },
    { 448, "Lichbloom", 36905, 425 }, { 449, "Talandra's Rose", 36907, 385 }, { 450, "Tiger Lily", 36904, 375 },
    { 451, "Firethorn", 39970, 360 }, { 452, "Frozen Herb", 36901, 400 }, { 453, "Frost Lotus", 36908, 450 },
    { 456, "Azshara's Veil", 52985, 425 }, { 457, "Cinderbloom", 52983, 425 }, { 458, "Stormvine", 52984, 425 },
    { 459, "Heartblossom", 52986, 475 }, { 460, "Twilight Jasmine", 52987, 525 }, { 461, "Whiptail", 52988, 500 },
    { 462, "Golden Lotus", 72238, 1 }, { 463, "Fool's Cap", 79011, 1 }, { 464, "Snow Lily", 79010, 1 },
    { 465, "Silkweed", 72235, 1 }, { 466, "Green Tea Leaf", 72234, 1 }, { 467, "Rain Poppy", 72237, 1 },
    { 468, "Sha-Touched Herb", 89639, 1 },
})

ns.AddNodes("ore", {
    { 228, "Cobalt Deposit", 36909, 350 }, { 229, "Rich Cobalt Deposit", 36909, 375 },
    { 230, "Titanium Vein", 36910, 450 }, { 231, "Saronite Deposit", 36912, 400 },
    { 232, "Rich Saronite Deposit", 36912, 425 }, { 233, "Obsidium Deposit", 53038, 425 },
    { 235, "Pure Saronite Deposit", 36912, 450 }, { 236, "Elementium Vein", 52185, 475 },
    { 237, "Rich Elementium Vein", 52185, 500 }, { 238, "Pyrite Deposit", 52183, 525 },
    { 239, "Rich Obsidium Deposit", 53038, 450 }, { 240, "Rich Pyrite Deposit", 52183, 525 },
    { 241, "Ghost Iron Deposit", 72092, 1 }, { 242, "Rich Ghost Iron Deposit", 72092, 1 },
    { 245, "Kyparite Deposit", 72093, 1 }, { 246, "Rich Kyparite Deposit", 72093, 1 },
    { 247, "Trillium Vein", 72103, 1 }, { 248, "Rich Trillium Vein", 72103, 1 },
})

ns.AddNodes("treasure", {
    { 532, "Everfrost Chip" }, { 534, "Silken Treasure Chest" }, { 535, "Sturdy Treasure Chest" },
    { 536, "Runestone Treasure Chest" }, { 537, "Silverbound Treasure Chest" }, { 539, "Dark Iron Treasure Chest" },
    { 540, "Maplewood Treasure Chest" }, { 541, "Takk's Nest" }, { 542, "Dart's Nest" },
    { 544, "Ravasaur Matriarch's Nest" }, { 545, "Dark Soil" }, { 546, "Onyx Egg" },
    { 547, "Trove of the Thunder King" },
})

ns.AddNodes("fish", {
    { 121, "Borean Man O' War School", 41805 }, { 122, "Deep Sea Monsterbelly School", 41800 },
    { 123, "Dragonfin Angelfish School", 41807 }, { 124, "Fangtooth Herring School", 41810 },
    { 126, "Glacial Salmon School", 41809 }, { 127, "Glassfin Minnow School", 41814 },
    { 128, "Imperial Manta Ray School", 41802 }, { 129, "Moonglow Cuttlefish School", 41801 },
    { 130, "Musselback Sculpin School", 41806 }, { 131, "Nettlefish School", 41813 }, { 133, "Schooner Wreckage" },
    { 136, "Mixed Ocean School" }, { 137, "Lesser Oily Blackmouth School", 6358 },
    { 138, "Sparse Oily Blackmouth School", 6358 }, { 139, "Abundant Oily Blackmouth School", 6358 },
    { 140, "Teeming Oily Blackmouth School", 6358 }, { 142, "Sparse Firefin Snapper School", 6359 },
    { 143, "Abundant Firefin Snapper School", 6359 }, { 144, "Teeming Firefin Snapper School", 6359 },
    { 149, "Albino Cavefish School", 53065 }, { 150, "Algaefin Rockfish School", 53071 },
    { 151, "Blackbelly Mudfish School", 53066 }, { 152, "Fathom Eel Swarm", 53070 },
    { 153, "Highland Guppy School", 53064 }, { 154, "Mountain Trout School", 53063 },
    { 155, "Pool of Fire", 52325 }, { 156, "Shipwreck Debris" }, { 157, "Deepsea Sagefish School", 53072 },
    { 158, "Emperor Salmon School", 74859 }, { 159, "Giant Mantis Shrimp Swarm", 74857 },
    { 161, "Jade Lungfish School", 74856 }, { 162, "Krasarang Paddlefish School", 74865 },
    { 163, "Redbelly Mandarin School", 74860 }, { 164, "Reef Octopus Swarm", 74864 },
    { 166, "Jewel Danio School", 74863 }, { 167, "Spinefish School", 83064 }, { 168, "Tiger Gourami School", 74861 },
})

-- Lo clasico que en este cliente pide otra habilidad
for id, skill in pairs({
    [202] = 50, [203] = 100, [204] = 65, [205] = 115, [206] = 150, [207] = 150, [208] = 165, [209] = 65,
    [210] = 115, [211] = 165, [212] = 215, [213] = 200, [214] = 200, [215] = 215, [217] = 175, [218] = 65,
    [219] = 50, [221] = 275, [227] = 275, [408] = 85, [410] = 105, [413] = 150, [414] = 150, [415] = 160,
    [429] = 270,
}) do ns.NODES[id].skill = skill end
