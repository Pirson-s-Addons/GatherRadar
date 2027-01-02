local ADDON_NAME, ns = ...

-- Nombres de los nodos de Data/NodesForever.lua en los idiomas del juego, de
-- Wowhead. Los que faltan, o no estan traducidos alli, se aprenden al recogerlos.
local NAMES = {
    deDE = {
        [90205] = "Schweres Thoriumvorkommen",
        [90207] = "Bernbrocken",
        [90208] = "Großer Bernbrocken",
        [90209] = "Mageres Kupfervorkommen",
        [90407] = "Dämonensalbei",
        [90408] = "Mahrblatt",
        [90501] = "Verbeulte Truhe",
    },
    esES = {
        [90207] = "Trozo de ámbar",
        [90208] = "Trozo de ámbar grande",
        [90209] = "Filón de cobre pobre",
        [90501] = "Cofre abollado",
    },
    esMX = {
        [90207] = "Trozo de ámbar",
        [90208] = "Trozo de ámbar grande",
        [90209] = "Filón de cobre escasa",
        [90501] = "Cofre abollado",
    },
    frFR = {
        [90205] = "Filon de thorium lourd",
        [90207] = "Morceau d’ambre",
        [90208] = "Gros morceau d’ambre",
        [90209] = "Filon de cuivre appauvri",
        [90407] = "Sauge démoniaque",
        [90408] = "Hantefeuille",
        [90501] = "Coffre abîmé",
    },
    koKR = {
        [90205] = "육중한 토륨 광맥",
        [90207] = "호박석 덩어리",
        [90208] = "커다란 호박석 덩어리",
        [90209] = "빈약한 구리 광맥",
        [90407] = "악마현자",
        [90408] = "악몽풀",
        -- 90501 se llama igual que 502
    },
    ptBR = {
        [90207] = "Pedaço de Âmbar",
        [90208] = "Pedaço de Âmbar Grande",
        [90209] = "Veio de Cobre Mirrado",
        [90501] = "Baú Cheio de Mossas",
    },
    ruRU = {
        [90205] = "Жила тяжелого тория",
        [90207] = "Кусок янтаря",
        [90208] = "Крупный кусок янтаря",
        [90209] = "Скудная медная жила",
        [90407] = "Демоническая полынь",
        [90408] = "Конелист",
        [90501] = "Проломленный ящик",
    },
    zhCN = {
        [90205] = "沉重的瑟银矿",
        [90207] = "琥珀块",
        [90208] = "大块琥珀",
        [90209] = "劣质铜矿",
        [90407] = "恶魔贤者",
        [90408] = "梦魇草",
        [90501] = "凹陷的箱子",
    },
    zhTW = {
        [90207] = "一塊琥珀",
        [90208] = "大塊琥珀",
        [90209] = "貧瘠的銅礦",
        [90501] = "凹陷的箱子",
    },
}

for id, name in pairs(NAMES[GetLocale()] or {}) do ns.NODE_NAMES[id] = name end
