local ADDON_NAME, ns = ...

-- Nodos de The Burning Crusade (tambien los lleva Mists). La habilidad es la de
-- Lock.db2 del cliente 2.5.6; los objetos, los que dan.
ns.AddNodes("herb", {
    { 432, "Felweed", 22785, 300 }, { 433, "Dreaming Glory", 22786, 315 }, { 434, "Terocone", 22789, 325 },
    { 435, "Ancient Lichen", 22790, 340 }, { 436, "Bloodthistle", 22710, 1 }, { 437, "Mana Thistle", 22793, 375 },
    { 438, "Netherbloom", 22791, 350 }, { 439, "Nightmare Vine", 22792, 365 }, { 440, "Ragveil", 22787, 325 },
    { 441, "Flame Cap", 22788, 335 }, { 442, "Netherdust Bush", 32468, 350 },
})

ns.AddNodes("ore", {
    { 221, "Fel Iron Deposit", 23424, 300 }, { 222, "Adamantite Deposit", 23425, 325 },
    { 223, "Rich Adamantite Deposit", 23425, 350 }, { 224, "Khorium Vein", 23426, 375 },
    { 227, "Nethercite Deposit", 32464, 350 },
})

ns.AddNodes("treasure", {
    { 520, "Burial Chest" }, { 521, "Fel Iron Chest" }, { 522, "Heavy Fel Iron Chest" },
    { 523, "Adamantite Bound Chest" }, { 524, "Felsteel Chest" }, { 525, "Glowcap" }, { 526, "Wicker Chest" },
    { 527, "Primitive Chest" }, { 528, "Solid Fel Iron Chest" }, { 529, "Bound Fel Iron Chest" },
    { 530, "Bound Adamantite Chest" }, { 531, "Netherwing Egg" },
})

ns.AddNodes("fish", {
    { 112, "Highland Mixed School", 27439 }, { 114, "Bluefish School", 27437 },
    { 115, "Brackish Mixed School", 27425 }, { 116, "Mudfish School", 27435 }, { 117, "School of Darter", 27438 },
    { 118, "Sporefish School", 27429 }, { 119, "Steam Pump Flotsam" },
})
