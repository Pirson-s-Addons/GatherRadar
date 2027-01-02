-- Nodos descubiertos en el juego que no estan en los datos de Wowhead.
-- Se suman a GatherRadarImportData (no se pisa nada). Va despues de los demas.
local EXTRA = {
	herb = {
		[1440] = {
			[1151317400] = 100000,
		},
	},
	ore = {
		[1411] = {
			[4164264200] = 201,
			[4205262200] = 201,
			[4230264300] = 201,
			[5202091200] = 201,
		},
		[1413] = {
			[6460164200] = 201,
		},
		[1420] = {
			[3428557300] = 201,
			[5470441500] = 201,
			[7667312300] = 201,
			[7667327800] = 201,
		},
		[1434] = {
			[2437126300] = 203,
		},
		[2548] = {
			[2542581100] = 202,
			[2781436400] = 206,
			[2923463100] = 206,
			[3062427300] = 206,
			[3174557900] = 202,
			[3264534300] = 203,
			[3419396000] = 203,
			[3438475900] = 203,
			[4404477200] = 203,
			[4436462300] = 203,
			[4476541200] = 203,
			[4585486100] = 203,
			[4587549400] = 203,
			[4591551100] = 203,
			[4646515600] = 203,
			[4649516800] = 203,
			[4742764900] = 203,
			[4925491700] = 203,
			[5009601000] = 203,
			[5052470900] = 203,
			[5089722400] = 203,
			[5185513400] = 203,
			[5226414500] = 205,
			[5534376500] = 203,
			[5619417000] = 203,
			[5832474400] = 203,
			[5923433400] = 203,
			[5953409100] = 203,
			[5963410100] = 203,
			[6021305700] = 203,
			[6152344800] = 203,
			[6378398700] = 203,
			[6394252400] = 203,
			[6411487600] = 205,
			[6450378100] = 203,
			[6548127300] = 205,
			[7073414800] = 203,
			[7562297700] = 203,
			[7803272500] = 203,
		},
	},
}

GatherRadarImportData = GatherRadarImportData or {}
for kind, maps in pairs(EXTRA) do
    local data = GatherRadarImportData[kind] or {}
    GatherRadarImportData[kind] = data
    for map, nodes in pairs(maps) do
        local zone = data[map] or {}
        data[map] = zone
        for coord, id in pairs(nodes) do
            if zone[coord] == nil then zone[coord] = id end
        end
    end
end

-- Forever encuadra estos mapas de otra forma que Classic, y hasta la 1.10 parte
-- de los datos venia con el encuadre viejo. Del viejo al nuevo: x * [1] + [2], y * [3] + [4]
-- (UiMapAssignment de 1.15.9 y 1.60.1). Core/Import.lua quita con esto los desplazados.
GatherRadarImportData.moved = {
	[1412] = { 0.83490, 0.07004, 0.83496, 0.13164 }, -- Mulgore
	[1423] = { 0.89976, -0.01646, 0.90044, -0.03779 }, -- Tierras de la Peste del Este
	[1433] = { 1, -0.05067, 1, 0 }, -- Montañas Crestagrana
}
